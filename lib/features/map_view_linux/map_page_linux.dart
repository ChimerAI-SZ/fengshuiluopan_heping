import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;

/// Linux 桌面版地图页面（模拟版）
/// 用于测试 UI 布局，不包含真实地图和传感器
class MapPageLinux extends ConsumerStatefulWidget {
  const MapPageLinux({super.key});

  @override
  ConsumerState<MapPageLinux> createState() => _MapPageLinuxState();
}

class _MapPageLinuxState extends ConsumerState<MapPageLinux> {
  double _zoom = 15.0;
  double _compassHeading = 0.0;
  Offset _mapCenter = const Offset(0, 0);
  final List<MapPoint> _points = [];
  bool _showLineInfo = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('罗盘 App - Linux 模拟版'),
        backgroundColor: Colors.blue,
      ),
      body: Stack(
        children: [
          // 模拟地图背景
          GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _mapCenter += details.delta;
              });
            },
            child: Container(
              color: Colors.grey[300],
              child: CustomPaint(
                painter: _MapPainter(
                  center: _mapCenter,
                  zoom: _zoom,
                  points: _points,
                ),
                size: Size.infinite,
              ),
            ),
          ),

          // 罗盘叠加层
          Center(
            child: Transform.rotate(
              angle: -_compassHeading * math.pi / 180,
              child: CustomPaint(
                painter: _CompassPainter(),
                size: const Size(200, 200),
              ),
            ),
          ),

          // 十字准星
          Center(
            child: Icon(
              Icons.add,
              size: 40,
              color: Colors.red.withOpacity(0.7),
            ),
          ),

          // 右侧按钮
          Positioned(
            right: 16,
            top: 100,
            child: Column(
              children: [
                _buildButton(Icons.add, () {
                  setState(() {
                    _zoom = (_zoom + 1).clamp(10, 20);
                  });
                }),
                const SizedBox(height: 8),
                _buildButton(Icons.remove, () {
                  setState(() {
                    _zoom = (_zoom - 1).clamp(10, 20);
                  });
                }),
                const SizedBox(height: 8),
                _buildButton(Icons.layers, () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('图层切换（Linux 模拟）')),
                  );
                }),
                const SizedBox(height: 8),
                _buildButton(Icons.location_on, () {
                  _showAddPointDialog();
                }),
              ],
            ),
          ),

          // 底部信息面板
          if (_showLineInfo && _points.length >= 2)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildLineInfoPanel(),
            ),

          // 顶部提示
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '⚠️ Linux 模拟版：无真实地图、GPS、罗盘传感器\n仅用于测试 UI 布局',
                style: TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          // 罗盘旋转控制（模拟）
          Positioned(
            bottom: 16,
            left: 16,
            child: Column(
              children: [
                const Text('模拟罗盘旋转:'),
                Slider(
                  value: _compassHeading,
                  min: 0,
                  max: 360,
                  onChanged: (value) {
                    setState(() {
                      _compassHeading = value;
                    });
                  },
                ),
                Text('${_compassHeading.toStringAsFixed(0)}°'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(IconData icon, VoidCallback onPressed) {
    return FloatingActionButton(
      mini: true,
      onPressed: onPressed,
      child: Icon(icon),
    );
  }

  void _showAddPointDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String name = '';
        int role = 0; // 0: 原点, 1: 终点
        return AlertDialog(
          title: const Text('添加点位'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: '点位名称'),
                onChanged: (value) => name = value,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<int>(
                      title: const Text('原点'),
                      value: 0,
                      groupValue: role,
                      onChanged: (value) {
                        setState(() {
                          role = value!;
                        });
                      },
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<int>(
                      title: const Text('终点'),
                      value: 1,
                      groupValue: role,
                      onChanged: (value) {
                        setState(() {
                          role = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                if (name.isNotEmpty) {
                  setState(() {
                    _points.add(MapPoint(
                      name: name,
                      position: Offset.zero,
                      role: role,
                    ));
                    if (_points.length >= 2) {
                      _showLineInfo = true;
                    }
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$name 已添加')),
                  );
                }
              },
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLineInfoPanel() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    '原点 → 终点',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    setState(() {
                      _showLineInfo = false;
                    });
                  },
                ),
              ],
            ),
            const Divider(),
            _buildInfoRow('方位角', '45.0°', Colors.red),
            const SizedBox(height: 8),
            _buildInfoRow('方向', '东北', Colors.orange),
            const SizedBox(height: 8),
            _buildInfoRow('二十四山', '艮', Colors.green),
            const SizedBox(height: 8),
            _buildInfoRow('八卦', '艮卦', Colors.blue),
            const SizedBox(height: 8),
            _buildInfoRow('五行', '土', Colors.purple),
            const SizedBox(height: 8),
            _buildInfoRow('距离', '1.23 km', Colors.teal),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

class MapPoint {
  final String name;
  final Offset position;
  final int role;

  MapPoint({required this.name, required this.position, required this.role});
}

class _MapPainter extends CustomPainter {
  final Offset center;
  final double zoom;
  final List<MapPoint> points;

  _MapPainter({required this.center, required this.zoom, required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    // 绘制网格
    final paint = Paint()
      ..color = Colors.grey[400]!
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 50) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 50) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // 绘制点位
    for (var point in points) {
      final pointPaint = Paint()
        ..color = point.role == 0 ? Colors.red : Colors.blue
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(size.width / 2 + point.position.dx, size.height / 2 + point.position.dy),
        10,
        pointPaint,
      );
    }

    // 绘制连线
    if (points.length >= 2) {
      final linePaint = Paint()
        ..color = Colors.red
        ..strokeWidth = 3;

      canvas.drawLine(
        Offset(size.width / 2 + points[0].position.dx, size.height / 2 + points[0].position.dy),
        Offset(size.width / 2 + points[1].position.dx, size.height / 2 + points[1].position.dy),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _CompassPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // 外圈
    final circlePaint = Paint()
      ..color = Colors.white.withOpacity(0.85)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, circlePaint);

    final borderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, borderPaint);

    // 指北针
    final needlePaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    final needlePath = Path()
      ..moveTo(center.dx, center.dy - radius * 0.7)
      ..lineTo(center.dx - 10, center.dy)
      ..lineTo(center.dx + 10, center.dy)
      ..close();

    canvas.drawPath(needlePath, needlePaint);

    // 方位标记
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    final directions = ['N', 'E', 'S', 'W'];
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      final x = center.dx + math.sin(angle) * radius * 0.8;
      final y = center.dy - math.cos(angle) * radius * 0.8;

      textPainter.text = TextSpan(
        text: directions[i],
        style: const TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
