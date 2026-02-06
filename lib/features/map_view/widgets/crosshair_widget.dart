import 'package:flutter/material.dart';

/// 屏幕中心十字准星
/// 始终固定在屏幕几何中心，不随地图移动
class CrosshairWidget extends StatelessWidget {
  final double size;
  final Color color;
  final double strokeWidth;

  const CrosshairWidget({
    super.key,
    this.size = 40.0,
    this.color = const Color(0xCC333333),
    this.strokeWidth = 1.5,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _CrosshairPainter(
              color: color,
              strokeWidth: strokeWidth,
            ),
          ),
        ),
      ),
    );
  }
}

class _CrosshairPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _CrosshairPainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final gap = 4.0; // 中心留出小间隙

    // 水平线 (左半段 + 右半段)
    canvas.drawLine(
      Offset(0, centerY),
      Offset(centerX - gap, centerY),
      paint,
    );
    canvas.drawLine(
      Offset(centerX + gap, centerY),
      Offset(size.width, centerY),
      paint,
    );

    // 垂直线 (上半段 + 下半段)
    canvas.drawLine(
      Offset(centerX, 0),
      Offset(centerX, centerY - gap),
      paint,
    );
    canvas.drawLine(
      Offset(centerX, centerY + gap),
      Offset(centerX, size.height),
      paint,
    );

    // 中心小圆点
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(centerX, centerY), 2.0, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _CrosshairPainter oldDelegate) {
    return color != oldDelegate.color || strokeWidth != oldDelegate.strokeWidth;
  }
}
