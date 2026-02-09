import 'dart:math';
import 'package:flutter/material.dart';

/// 指北针组件
/// 显示在屏幕左上角，红色指针始终指向地图上的北方位
/// 跟随地图旋转，始终指向地图北方
class NorthIndicator extends StatelessWidget {
  /// 指北针大小
  final double size;

  /// 地图旋转角度 (0-360度，0度为正北)
  final double bearing;

  const NorthIndicator({
    super.key,
    this.size = 48.0,
    this.bearing = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Transform.rotate(
        angle: -bearing * pi / 180, // 负号是因为地图顺时针旋转，指针需要逆时针旋转以保持指北
        child: CustomPaint(
          painter: _NorthIndicatorPainter(),
        ),
      ),
    );
  }
}

class _NorthIndicatorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // 绘制外圈
    final circlePaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius - 2, circlePaint);

    // 绘制指针 (红色箭头指向北方，即屏幕上方)
    final needleLength = radius * 0.7;

    // 北方指针 (红色)
    final northPath = Path();
    northPath.moveTo(center.dx, center.dy - needleLength); // 顶点
    northPath.lineTo(center.dx - 4, center.dy); // 左下
    northPath.lineTo(center.dx + 4, center.dy); // 右下
    northPath.close();

    final northPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;
    canvas.drawPath(northPath, northPaint);

    // 南方指针 (白色/灰色)
    final southPath = Path();
    southPath.moveTo(center.dx, center.dy + needleLength); // 底点
    southPath.lineTo(center.dx - 4, center.dy); // 左上
    southPath.lineTo(center.dx + 4, center.dy); // 右上
    southPath.close();

    final southPaint = Paint()
      ..color = Colors.grey.shade400
      ..style = PaintingStyle.fill;
    canvas.drawPath(southPath, southPaint);

    // 中心圆点
    final centerPaint = Paint()
      ..color = Colors.grey.shade700
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 3, centerPaint);

    // 绘制 "N" 字母
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'N',
        style: TextStyle(
          color: Colors.red,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - needleLength - textPainter.height - 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _NorthIndicatorPainter oldDelegate) {
    return false; // 不旋转，不需要重绘
  }
}
