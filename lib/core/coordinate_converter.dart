import 'dart:math';
import '../map/models/lat_lng.dart';

/// WGS-84 ↔ GCJ-02 坐标系转换工具
/// 数据库统一存储 WGS-84，显示到高德地图前转 GCJ-02，
/// 从高德地图取点后转 WGS-84 再存入数据库。
class CoordinateConverter {
  static const double _a = 6378245.0; // 长半轴
  static const double _ee = 0.00669342162296594323; // 偏心率平方

  /// WGS-84 → GCJ-02
  static LuopanLatLng wgs84ToGcj02(LuopanLatLng wgs84) {
    if (_isOutOfChina(wgs84.latitude, wgs84.longitude)) {
      return wgs84; // 国外坐标不转换
    }
    double dLat = _transformLat(wgs84.longitude - 105.0, wgs84.latitude - 35.0);
    double dLng = _transformLng(wgs84.longitude - 105.0, wgs84.latitude - 35.0);
    final radLat = wgs84.latitude / 180.0 * pi;
    double magic = sin(radLat);
    magic = 1 - _ee * magic * magic;
    final sqrtMagic = sqrt(magic);
    dLat = (dLat * 180.0) / ((_a * (1 - _ee)) / (magic * sqrtMagic) * pi);
    dLng = (dLng * 180.0) / (_a / sqrtMagic * cos(radLat) * pi);
    return LuopanLatLng(wgs84.latitude + dLat, wgs84.longitude + dLng);
  }

  /// GCJ-02 → WGS-84 (迭代逼近法，精度 < 0.5m)
  static LuopanLatLng gcj02ToWgs84(LuopanLatLng gcj02) {
    if (_isOutOfChina(gcj02.latitude, gcj02.longitude)) {
      return gcj02;
    }
    var wgs = LuopanLatLng(gcj02.latitude, gcj02.longitude);
    for (int i = 0; i < 5; i++) {
      final gcjTest = wgs84ToGcj02(wgs);
      wgs = LuopanLatLng(
        wgs.latitude + (gcj02.latitude - gcjTest.latitude),
        wgs.longitude + (gcj02.longitude - gcjTest.longitude),
      );
    }
    return wgs;
  }

  static bool _isOutOfChina(double lat, double lng) {
    return lng < 72.004 || lng > 137.8347 || lat < 0.8293 || lat > 55.8271;
  }

  static double _transformLat(double x, double y) {
    double ret = -100.0 + 2.0 * x + 3.0 * y + 0.2 * y * y +
        0.1 * x * y + 0.2 * sqrt(x.abs());
    ret += (20.0 * sin(6.0 * x * pi) + 20.0 * sin(2.0 * x * pi)) * 2.0 / 3.0;
    ret += (20.0 * sin(y * pi) + 40.0 * sin(y / 3.0 * pi)) * 2.0 / 3.0;
    ret += (160.0 * sin(y / 12.0 * pi) + 320.0 * sin(y * pi / 30.0)) * 2.0 / 3.0;
    return ret;
  }

  static double _transformLng(double x, double y) {
    double ret = 300.0 + x + 2.0 * y + 0.1 * x * x +
        0.1 * x * y + 0.1 * sqrt(x.abs());
    ret += (20.0 * sin(6.0 * x * pi) + 20.0 * sin(2.0 * x * pi)) * 2.0 / 3.0;
    ret += (20.0 * sin(x * pi) + 40.0 * sin(x / 3.0 * pi)) * 2.0 / 3.0;
    ret += (150.0 * sin(x / 12.0 * pi) + 300.0 * sin(x / 30.0 * pi)) * 2.0 / 3.0;
    return ret;
  }
}
