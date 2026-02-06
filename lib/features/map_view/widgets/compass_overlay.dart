import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/models/mountain.dart';

/// 24 山罗盘 Canvas 绘制 Widget
/// 显示 24 山刻度盘，支持旋转 (跟随传感器或固定)
class CompassOverlay extends StatelessWidget {
  /// 罗盘旋转角度 (度, 正北为 0, 传感器 heading)
  final double heading;

  /// 罗盘直径
  final double size;

  /// 透明度
  final double opacity;

  const CompassOverlay({
    super.key,
    required this.heading,
    this.size = 200.0,
    this.opacity = 0.85,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _CompassPainter(heading: heading),
          ),
        ),
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  final double heading;

  _CompassPainter({required this.heading});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    canvas.save();
    // 整个罗盘根据 heading 旋转 (逆时针补偿, 使北方始终指向地理北)
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-heading * pi / 180);
    canvas.translate(-center.dx, -center.dy);

    _drawOuterRing(canvas, center, radius);
    _drawTrigramRing(canvas, center, radius * 0.82, radius * 0.65);
    _drawMountainRing(canvas, center, radius * 0.65, radius * 0.40);
    _drawInnerCircle(canvas, center, radius * 0.40);
    _drawDirectionMarkers(canvas, center, radius);

    canvas.restore();
  }

  /// 最外圈: 度数刻度
  void _drawOuterRing(Canvas canvas, Offset center, double radius) {
    final outerPaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // 外圆
    canvas.drawCircle(center, radius, outerPaint);
    canvas.drawCircle(center, radius * 0.95, outerPaint..strokeWidth = 0.5);

    // 每 15° 主刻度线 (24 山分界)
    final tickPaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..strokeWidth = 1.5;

    for (int i = 0; i < 24; i++) {
      final angle = (i * 15.0 - 90) * pi / 180; // -90 使 0° 在顶部
      final outerPoint = Offset(
        center.dx + radius * 0.95 * cos(angle),
        center.dy + radius * 0.95 * sin(angle),
      );
      final innerPoint = Offset(
        center.dx + radius * 0.82 * cos(angle),
        center.dy + radius * 0.82 * sin(angle),
      );
      canvas.drawLine(outerPoint, innerPoint, tickPaint);
    }
  }

  /// 八卦层
  void _drawTrigramRing(Canvas canvas, Offset center, double outerR, double innerR) {
    final ringPaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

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
          color: const Color(0xFF8B4513),
          fontSize: outerR * 0.12,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle + pi / 2); // 文字朝向圆心外侧
      canvas.translate(-textPainter.width / 2, -textPainter.height / 2);
      textPainter.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  /// 24 山层 (核心层)
  void _drawMountainRing(Canvas canvas, Offset center, double outerR, double innerR) {
    final ringPaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    canvas.drawCircle(center, outerR, ringPaint);

    // 24 山分界线
    final divPaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..strokeWidth = 0.5;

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

    // 24 山文字
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final midR = (outerR + innerR) / 2;

    for (int i = 0; i < 24; i++) {
      final mountain = mountains24[i];
      // 山的中心角度 (偏移: 第一个山壬起始于 337.5°, 中心 345°)
      final centerDeg = 337.5 + i * 15.0 + 7.5;
      final angle = (centerDeg - 90) * pi / 180;

      final pos = Offset(
        center.dx + midR * cos(angle),
        center.dy + midR * sin(angle),
      );

      // 子午卯酉用红色突出
      final isCardinal = ['子', '午', '卯', '酉'].contains(mountain.name);
      textPainter.text = TextSpan(
        text: mountain.name,
        style: TextStyle(
          color: isCardinal ? const Color(0xFFD32F2F) : const Color(0xFF5D4037),
          fontSize: outerR * 0.11,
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

  /// 内圆 (天池)
  void _drawInnerCircle(Canvas canvas, Offset center, double radius) {
    // 天池背景
    final fillPaint = Paint()
      ..color = const Color(0xFFFFF8E1)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    final borderPaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, borderPaint);

    // 指南针指针 (红色指北, 白色指南)
    final needleLength = radius * 0.85;
    // 北 (红色)
    final northPath = Path()
      ..moveTo(center.dx, center.dy - needleLength)
      ..lineTo(center.dx - 4, center.dy)
      ..lineTo(center.dx + 4, center.dy)
      ..close();
    canvas.drawPath(
      northPath,
      Paint()..color = const Color(0xFFD32F2F)..style = PaintingStyle.fill,
    );

    // 南 (蓝/白色)
    final southPath = Path()
      ..moveTo(center.dx, center.dy + needleLength)
      ..lineTo(center.dx - 4, center.dy)
      ..lineTo(center.dx + 4, center.dy)
      ..close();
    canvas.drawPath(
      southPath,
      Paint()..color = const Color(0xFF78909C)..style = PaintingStyle.fill,
    );

    // 中心圆点
    canvas.drawCircle(
      center,
      3,
      Paint()..color = const Color(0xFF8B4513)..style = PaintingStyle.fill,
    );
  }

  /// 东南西北标记 (最外围)
  void _drawDirectionMarkers(Canvas canvas, Offset center, double radius) {
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    const directions = ['北', '东', '南', '西'];
    const angles = [-90.0, 0.0, 90.0, 180.0]; // 度
    final markerR = radius * 0.90;

    for (int i = 0; i < 4; i++) {
      final angle = angles[i] * pi / 180;
      final pos = Offset(
        center.dx + markerR * cos(angle),
        center.dy + markerR * sin(angle),
      );

      textPainter.text = TextSpan(
        text: directions[i],
        style: TextStyle(
          color: i == 0 ? const Color(0xFFD32F2F) : const Color(0xFF3E2723),
          fontSize: radius * 0.09,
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

  @override
  bool shouldRepaint(covariant _CompassPainter oldDelegate) {
    return heading != oldDelegate.heading;
  }
}
