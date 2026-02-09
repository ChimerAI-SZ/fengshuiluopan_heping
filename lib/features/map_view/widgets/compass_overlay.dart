import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/models/mountain.dart';

/// 24 山罗盘 Canvas 绘制 Widget
/// 显示 24 山刻度盘，跟随地图旋转，始终指向地图北方
/// 使用细灰色线，不影响地图观测
class CompassOverlay extends StatelessWidget {
  /// 罗盘直径
  final double size;

  /// 透明度
  final double opacity;

  /// 地图旋转角度 (0-360度，0度为正北)
  final double bearing;

  const CompassOverlay({
    super.key,
    this.size = 200.0,
    this.opacity = 0.3,
    this.bearing = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: -bearing * pi / 180, // 负号是因为地图顺时针旋转，罗盘需要逆时针旋转以保持指北
          child: SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _CompassPainter(),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // 不旋转，固定显示，圈层顺序从外到内：
    // 1. 360° 精细刻度
    // 2. 24山
    // 3. 八方位
    // 4. 八卦
    _draw360DegreeRing(canvas, center, radius);
    _drawMountainRing(canvas, center, radius * 0.85, radius * 0.65);
    _drawEightDirectionsRing(canvas, center, radius * 0.65, radius * 0.50);
    _drawTrigramRing(canvas, center, radius * 0.50, radius * 0.30);
    _drawCenterCircle(canvas, center, radius * 0.30);
  }

  /// 最外圈: 360° 精细刻度
  void _draw360DegreeRing(Canvas canvas, Offset center, double radius) {
    // 使用细灰色线
    final linePaint = Paint()
      ..color = Colors.grey.shade400
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    // 外圆
    canvas.drawCircle(center, radius, linePaint);
    canvas.drawCircle(center, radius * 0.98, linePaint..strokeWidth = 0.3);

    // 每 1° 一个小刻度，每 5° 一个中刻度，每 15° 一个大刻度
    for (int i = 0; i < 360; i++) {
      final angle = (i - 90) * pi / 180; // -90 使 0° 在顶部

      double tickLength;
      double tickWidth;
      if (i % 15 == 0) {
        // 大刻度 (24山分界)
        tickLength = 0.10;
        tickWidth = 0.8;
      } else if (i % 5 == 0) {
        // 中刻度
        tickLength = 0.06;
        tickWidth = 0.5;
      } else {
        // 小刻度
        tickLength = 0.03;
        tickWidth = 0.3;
      }

      final outerPoint = Offset(
        center.dx + radius * 0.98 * cos(angle),
        center.dy + radius * 0.98 * sin(angle),
      );
      final innerPoint = Offset(
        center.dx + radius * (0.98 - tickLength) * cos(angle),
        center.dy + radius * (0.98 - tickLength) * sin(angle),
      );

      canvas.drawLine(
        outerPoint,
        innerPoint,
        Paint()
          ..color = Colors.grey.shade400
          ..strokeWidth = tickWidth,
      );
    }
  }

  /// 24 山层 (第二层)
  void _drawMountainRing(Canvas canvas, Offset center, double outerR, double innerR) {
    // 使用细灰色线
    final ringPaint = Paint()
      ..color = Colors.grey.shade400
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    canvas.drawCircle(center, outerR, ringPaint);
    canvas.drawCircle(center, innerR, ringPaint);

    // 24 山分界线
    final divPaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 0.4;

    for (int i = 0; i < 24; i++) {
      final angle = (i * 15.0 - 90) * pi / 180;
      final outerPoint = Offset(
        center.dx + outerR * cos(angle),
        center.dy + outerR * sin(angle),
      );
      final innerPoint = Offset(
        center.dx + innerR * cos(angle),
        center.dy + innerR * sin(angle),
      );
      canvas.drawLine(outerPoint, innerPoint, divPaint);
    }

    // 24 山文字 - 使用灰色
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final midR = (outerR + innerR) / 2;

    for (int i = 0; i < 24; i++) {
      final mountain = mountains24[i];
      final centerDeg = 337.5 + i * 15.0 + 7.5;
      final angle = (centerDeg - 90) * pi / 180;

      final pos = Offset(
        center.dx + midR * cos(angle),
        center.dy + midR * sin(angle),
      );

      // 子午卯酉用深灰色突出
      final isCardinal = ['子', '午', '卯', '酉'].contains(mountain.name);
      textPainter.text = TextSpan(
        text: mountain.name,
        style: TextStyle(
          color: isCardinal ? Colors.grey.shade700 : Colors.grey.shade600,
          fontSize: outerR * 0.10,
          fontWeight: isCardinal ? FontWeight.bold : FontWeight.w500,
        ),
      );
      textPainter.layout();

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle + pi / 2);
      canvas.translate(-textPainter.width / 2, -textPainter.height / 2);
      textPainter.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  /// 八方位层 (第三层)
  void _drawEightDirectionsRing(Canvas canvas, Offset center, double outerR, double innerR) {
    final ringPaint = Paint()
      ..color = Colors.grey.shade400
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    canvas.drawCircle(center, outerR, ringPaint);
    canvas.drawCircle(center, innerR, ringPaint);

    // 八方位分界线
    final divPaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 0.4;

    for (int i = 0; i < 8; i++) {
      final angle = (i * 45.0 - 90) * pi / 180;
      final outerPoint = Offset(
        center.dx + outerR * cos(angle),
        center.dy + outerR * sin(angle),
      );
      final innerPoint = Offset(
        center.dx + innerR * cos(angle),
        center.dy + innerR * sin(angle),
      );
      canvas.drawLine(outerPoint, innerPoint, divPaint);
    }

    // 八方位文字
    const directions = ['北', '东北', '东', '东南', '南', '西南', '西', '西北'];
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final midR = (outerR + innerR) / 2;

    for (int i = 0; i < 8; i++) {
      final angle = (i * 45.0 - 90) * pi / 180;
      final pos = Offset(
        center.dx + midR * cos(angle),
        center.dy + midR * sin(angle),
      );

      textPainter.text = TextSpan(
        text: directions[i],
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: outerR * 0.10,
          fontWeight: FontWeight.w500,
        ),
      );
      textPainter.layout();

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle + pi / 2);
      canvas.translate(-textPainter.width / 2, -textPainter.height / 2);
      textPainter.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  /// 八卦层 (第四层，最内层)
  void _drawTrigramRing(Canvas canvas, Offset center, double outerR, double innerR) {
    final ringPaint = Paint()
      ..color = Colors.grey.shade400
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    canvas.drawCircle(center, outerR, ringPaint);
    canvas.drawCircle(center, innerR, ringPaint);

    // 八卦文字
    const trigrams = ['坎', '艮', '震', '巽', '离', '坤', '兑', '乾'];
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final midR = (outerR + innerR) / 2;

    for (int i = 0; i < 8; i++) {
      final angle = (i * 45.0 - 90) * pi / 180;
      final pos = Offset(
        center.dx + midR * cos(angle),
        center.dy + midR * sin(angle),
      );

      textPainter.text = TextSpan(
        text: trigrams[i],
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: outerR * 0.12,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle + pi / 2);
      canvas.translate(-textPainter.width / 2, -textPainter.height / 2);
      textPainter.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  /// 中心圆 (天池) - 不再绘制指针
  void _drawCenterCircle(Canvas canvas, Offset center, double radius) {
    // 天池背景 - 半透明
    final fillPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    final borderPaint = Paint()
      ..color = Colors.grey.shade400
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    canvas.drawCircle(center, radius, borderPaint);

    // 中心圆点
    canvas.drawCircle(
      center,
      2,
      Paint()..color = Colors.grey.shade600..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _CompassPainter oldDelegate) {
    return false; // 不再需要重绘，因为不旋转
  }
}
