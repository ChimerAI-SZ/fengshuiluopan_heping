import 'dart:math';
import '../map/models/lat_lng.dart';
import 'models/mountain.dart';
import 'models/trigram.dart';
import 'models/wu_xing.dart';

/// 风水核心算法引擎
/// 纯数学计算，不依赖 UI，不依赖地图 SDK
class FengShuiEngine {
  // WGS-84 椭球体参数
  static const double _a = 6378137.0;          // 长半轴 (米)
  static const double _b = 6356752.314245;     // 短半轴
  static const double _f = 1 / 298.257223563;  // 扁率

  /// 计算两点间方位角 (Vincenty 正解, 0-360度, 正北为0, 顺时针)
  /// [from] 起点 (原点/立极点), [to] 终点
  /// 返回值单位: 度
  static double calculateAzimuth(LuopanLatLng from, LuopanLatLng to) {
    final lat1 = from.latitude * pi / 180;
    final lat2 = to.latitude * pi / 180;
    final dLng = (to.longitude - from.longitude) * pi / 180;

    // 使用 Vincenty 公式的初始方位角计算
    final u1 = atan((1 - _f) * tan(lat1));
    final u2 = atan((1 - _f) * tan(lat2));
    final sinU1 = sin(u1), cosU1 = cos(u1);
    final sinU2 = sin(u2), cosU2 = cos(u2);

    double lambda = dLng;
    double lambdaPrev;
    double sinSigma, cosSigma, sigma;
    double sinAlpha, cos2Alpha, cos2SigmaM;

    int iterations = 0;
    do {
      final sinLambda = sin(lambda);
      final cosLambda = cos(lambda);
      sinSigma = sqrt(
        pow(cosU2 * sinLambda, 2) +
        pow(cosU1 * sinU2 - sinU1 * cosU2 * cosLambda, 2),
      );

      if (sinSigma == 0) return 0; // 两点重合

      cosSigma = sinU1 * sinU2 + cosU1 * cosU2 * cosLambda;
      sigma = atan2(sinSigma, cosSigma);
      sinAlpha = cosU1 * cosU2 * sinLambda / sinSigma;
      cos2Alpha = 1 - sinAlpha * sinAlpha;
      cos2SigmaM = cos2Alpha != 0
          ? cosSigma - 2 * sinU1 * sinU2 / cos2Alpha
          : 0;

      final c = _f / 16 * cos2Alpha * (4 + _f * (4 - 3 * cos2Alpha));
      lambdaPrev = lambda;
      lambda = dLng + (1 - c) * _f * sinAlpha * (
        sigma + c * sinSigma * (
          cos2SigmaM + c * cosSigma * (-1 + 2 * cos2SigmaM * cos2SigmaM)
        )
      );
      iterations++;
    } while ((lambda - lambdaPrev).abs() > 1e-12 && iterations < 200);

    // 计算正向方位角
    final fwdAz = atan2(
      cosU2 * sin(lambda),
      cosU1 * sinU2 - sinU1 * cosU2 * cos(lambda),
    );

    // 转换为 0-360 度
    final degrees = fwdAz * 180 / pi;
    return (degrees + 360) % 360;
  }

  /// 计算两点间大圆距离 (Vincenty 公式, 精确到毫米级)
  /// 返回值单位: 米
  static double calculateDistance(LuopanLatLng from, LuopanLatLng to) {
    final lat1 = from.latitude * pi / 180;
    final lat2 = to.latitude * pi / 180;
    final dLng = (to.longitude - from.longitude) * pi / 180;

    final u1 = atan((1 - _f) * tan(lat1));
    final u2 = atan((1 - _f) * tan(lat2));
    final sinU1 = sin(u1), cosU1 = cos(u1);
    final sinU2 = sin(u2), cosU2 = cos(u2);

    double lambda = dLng;
    double lambdaPrev;
    double sinSigma = 0, cosSigma = 0, sigma = 0;
    double cos2Alpha = 0, cos2SigmaM = 0;

    int iterations = 0;
    do {
      final sinLambda = sin(lambda);
      final cosLambda = cos(lambda);
      sinSigma = sqrt(
        pow(cosU2 * sinLambda, 2) +
        pow(cosU1 * sinU2 - sinU1 * cosU2 * cosLambda, 2),
      );
      if (sinSigma == 0) return 0; // 两点重合

      cosSigma = sinU1 * sinU2 + cosU1 * cosU2 * cosLambda;
      sigma = atan2(sinSigma, cosSigma);
      final sinAlpha = cosU1 * cosU2 * sinLambda / sinSigma;
      cos2Alpha = 1 - sinAlpha * sinAlpha;
      cos2SigmaM = cos2Alpha != 0
          ? cosSigma - 2 * sinU1 * sinU2 / cos2Alpha
          : 0;

      final c = _f / 16 * cos2Alpha * (4 + _f * (4 - 3 * cos2Alpha));
      lambdaPrev = lambda;
      lambda = dLng + (1 - c) * _f * sinAlpha * (
        sigma + c * sinSigma * (
          cos2SigmaM + c * cosSigma * (-1 + 2 * cos2SigmaM * cos2SigmaM)
        )
      );
      iterations++;
    } while ((lambda - lambdaPrev).abs() > 1e-12 && iterations < 200);

    final uSq = cos2Alpha * (_a * _a - _b * _b) / (_b * _b);
    final bigA = 1 + uSq / 16384 * (4096 + uSq * (-768 + uSq * (320 - 175 * uSq)));
    final bigB = uSq / 1024 * (256 + uSq * (-128 + uSq * (74 - 47 * uSq)));
    final deltaSigma = bigB * sinSigma * (
      cos2SigmaM + bigB / 4 * (
        cosSigma * (-1 + 2 * cos2SigmaM * cos2SigmaM) -
        bigB / 6 * cos2SigmaM * (-3 + 4 * sinSigma * sinSigma) *
        (-3 + 4 * cos2SigmaM * cos2SigmaM)
      )
    );

    return _b * bigA * (sigma - deltaSigma);
  }

  /// 根据方位角获取 24 山
  static Mountain get24Mountain(double degree) {
    final d = degree % 360;
    for (final m in mountains24) {
      if (m.contains(d)) return m;
    }
    return mountains24[0]; // fallback
  }

  /// 根据方位角获取八卦
  static Trigram getTrigram(double degree) {
    final d = degree % 360;
    for (final t in trigrams8) {
      if (t.contains(d)) return t;
    }
    return trigrams8[0]; // fallback
  }

  /// 根据方位角获取五行 (通过24山关联)
  static WuXing getWuXing(double degree) {
    final mountain = get24Mountain(degree);
    return WuXingConstants.fromName(mountain.wuXing);
  }

  /// 获取坐向描述 (如 "子山午向")
  /// [degree] 从原点到终点的方位角
  static String getSittingFacing(double degree) {
    final facing = get24Mountain(degree);          // 向 (终点方位)
    final sittingDeg = (degree + 180) % 360;       // 坐 (反方向)
    final sitting = get24Mountain(sittingDeg);
    return '${sitting.name}山${facing.name}向';
  }

  /// 格式化距离显示 (自适应 m/km)
  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.toStringAsFixed(1)} m';
    }
    return '${(meters / 1000).toStringAsFixed(2)} km';
  }

  /// 格式化方位角显示
  static String formatAzimuth(double degree) {
    return '${degree.toStringAsFixed(1)}°';
  }

  /// 给定起点、方位角和距离，计算终点坐标 (Vincenty 正解)
  /// 用于扇形多边形顶点生成
  static LuopanLatLng destinationPoint(
    LuopanLatLng from,
    double azimuthDeg,
    double distanceMeters,
  ) {
    final alpha1 = azimuthDeg * pi / 180;
    final sinAlpha1 = sin(alpha1);
    final cosAlpha1 = cos(alpha1);
    final tanU1 = (1 - _f) * tan(from.latitude * pi / 180);
    final cosU1 = 1 / sqrt(1 + tanU1 * tanU1);
    final sinU1 = tanU1 * cosU1;
    final sigma1 = atan2(tanU1, cosAlpha1);
    final sinAlpha = cosU1 * sinAlpha1;
    final cos2Alpha = 1 - sinAlpha * sinAlpha;
    final uSq = cos2Alpha * (_a * _a - _b * _b) / (_b * _b);
    final bigA = 1 + uSq / 16384 * (4096 + uSq * (-768 + uSq * (320 - 175 * uSq)));
    final bigB = uSq / 1024 * (256 + uSq * (-128 + uSq * (74 - 47 * uSq)));

    double sigma = distanceMeters / (_b * bigA);
    double sigmaPrev;
    double cos2SigmaM, sinSigma, cosSigma;

    int iterations = 0;
    do {
      cos2SigmaM = cos(2 * sigma1 + sigma);
      sinSigma = sin(sigma);
      cosSigma = cos(sigma);
      final deltaSigma = bigB * sinSigma * (
        cos2SigmaM + bigB / 4 * (
          cosSigma * (-1 + 2 * cos2SigmaM * cos2SigmaM) -
          bigB / 6 * cos2SigmaM * (-3 + 4 * sinSigma * sinSigma) *
          (-3 + 4 * cos2SigmaM * cos2SigmaM)
        )
      );
      sigmaPrev = sigma;
      sigma = distanceMeters / (_b * bigA) + deltaSigma;
      iterations++;
    } while ((sigma - sigmaPrev).abs() > 1e-12 && iterations < 200);

    sinSigma = sin(sigma);
    cosSigma = cos(sigma);
    cos2SigmaM = cos(2 * sigma1 + sigma);

    final tmp = sinU1 * sinSigma - cosU1 * cosSigma * cosAlpha1;
    final lat2 = atan2(
      sinU1 * cosSigma + cosU1 * sinSigma * cosAlpha1,
      (1 - _f) * sqrt(sinAlpha * sinAlpha + tmp * tmp),
    );
    final lambda = atan2(
      sinSigma * sinAlpha1,
      cosU1 * cosSigma - sinU1 * sinSigma * cosAlpha1,
    );
    final c = _f / 16 * cos2Alpha * (4 + _f * (4 - 3 * cos2Alpha));
    final l = lambda - (1 - c) * _f * sinAlpha * (
      sigma + c * sinSigma * (
        cos2SigmaM + c * cosSigma * (-1 + 2 * cos2SigmaM * cos2SigmaM)
      )
    );

    return LuopanLatLng(
      lat2 * 180 / pi,
      from.longitude + l * 180 / pi,
    );
  }

  /// 生成扇形多边形顶点集合
  /// [center] 扇形圆心, [azimuthDeg] 中心方位角,
  /// [radiusMeters] 半径, [spreadDeg] 扇形张角 (如 15° 或 45°)
  static List<LuopanLatLng> generateSectorPolygon(
    LuopanLatLng center,
    double azimuthDeg,
    double radiusMeters,
    double spreadDeg, {
    int segments = 36,
  }) {
    final points = <LuopanLatLng>[center];
    final startAngle = azimuthDeg - spreadDeg / 2;
    final step = spreadDeg / segments;

    for (int i = 0; i <= segments; i++) {
      final angle = startAngle + step * i;
      points.add(destinationPoint(center, angle, radiusMeters));
    }
    points.add(center); // 闭合
    return points;
  }

  /// 判断点是否在扇形区域内
  static bool isPointInSector(
    LuopanLatLng point,
    LuopanLatLng center,
    double azimuthDeg,
    double radiusMeters,
    double spreadDeg,
  ) {
    final distance = calculateDistance(center, point);
    if (distance > radiusMeters) return false;

    final bearing = calculateAzimuth(center, point);
    final halfSpread = spreadDeg / 2;
    final startAngle = (azimuthDeg - halfSpread + 360) % 360;
    final endAngle = (azimuthDeg + halfSpread) % 360;

    if (startAngle < endAngle) {
      return bearing >= startAngle && bearing <= endAngle;
    } else {
      // 跨越 0°
      return bearing >= startAngle || bearing <= endAngle;
    }
  }
}
