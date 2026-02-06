import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const LuopanDemoApp());
}

class LuopanDemoApp extends StatelessWidget {
  const LuopanDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '罗盘 Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF8B4513),
        useMaterial3: true,
      ),
      home: const MapPageDemo(),
    );
  }
}

class MapPageDemo extends StatefulWidget {
  const MapPageDemo({super.key});

  @override
  State<MapPageDemo> createState() => _MapPageDemoState();
}

class _MapPageDemoState extends State<MapPageDemo> {
  double _zoom = 15.0;
  double _compassHeading = 0.0;
  Offset _mapCenter = const Offset(0, 0);
  final List<MapPoint> _points = [];
  bool _showLineInfo = false; // 默认不显示信息面板

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('24山风水罗盘 - 演示版'),
        backgroundColor: Colors.brown[700],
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
            onTapUp: (details) {
              // 检测是否点击了连线
              if (_points.length >= 2) {
                final origin = _points.firstWhere((p) => p.role == 0, orElse: () => _points.first);
                final dest = _points.firstWhere((p) => p.role == 1, orElse: () => _points.last);

                final size = MediaQuery.of(context).size;
                final originPos = Offset(
                  size.width / 2 + origin.position.dx + _mapCenter.dx,
                  size.height / 2 + origin.position.dy + _mapCenter.dy,
                );
                final destPos = Offset(
                  size.width / 2 + dest.position.dx + _mapCenter.dx,
                  size.height / 2 + dest.position.dy + _mapCenter.dy,
                );

                // 计算点击位置到连线的距离
                final tapPos = details.localPosition;
                final distance = _distanceToLine(tapPos, originPos, destPos);

                // 如果距离小于 20 像素，认为点击了连线
                if (distance < 20) {
                  setState(() {
                    _showLineInfo = true;
                  });
                }
              }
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
                size: const Size(250, 250),
              ),
            ),
          ),

          // 十字准星
          Center(
            child: Icon(
              Icons.add,
              size: 50,
              color: Colors.red.withOpacity(0.8),
            ),
          ),

          // 右侧按钮
          Positioned(
            right: 20,
            top: 120,
            child: Column(
              children: [
                _buildButton(Icons.add, '放大', () {
                  setState(() {
                    _zoom = (_zoom + 1).clamp(10, 20);
                  });
                }),
                const SizedBox(height: 12),
                _buildButton(Icons.remove, '缩小', () {
                  setState(() {
                    _zoom = (_zoom - 1).clamp(10, 20);
                  });
                }),
                const SizedBox(height: 12),
                _buildButton(Icons.layers, '图层', () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('图层切换（演示版）')),
                  );
                }),
                const SizedBox(height: 12),
                _buildButton(Icons.location_on, '加点', () {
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
            top: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.95),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.white),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '演示版说明',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '⚠️ 这是 Web 演示版，无真实地图、GPS、罗盘传感器\n✅ 可以测试 UI 布局和交互流程\n✅ 完整版需要在 Android/iOS 真机上运行',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '操作说明：',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '• 拖动地图移动视角\n• 点击"加点"添加原点和终点\n• 使用下方滑块模拟罗盘旋转',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),

          // 罗盘旋转控制（模拟）
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    '模拟罗盘旋转',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    value: _compassHeading,
                    min: 0,
                    max: 360,
                    divisions: 360,
                    label: '${_compassHeading.toStringAsFixed(0)}°',
                    onChanged: (value) {
                      setState(() {
                        _compassHeading = value;
                      });
                    },
                  ),
                  Text(
                    '当前方位: ${_compassHeading.toStringAsFixed(1)}° (${_getDirectionName(_compassHeading)})',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(IconData icon, String tooltip, VoidCallback onPressed) {
    return Tooltip(
      message: tooltip,
      child: FloatingActionButton(
        heroTag: tooltip,
        mini: true,
        onPressed: onPressed,
        child: Icon(icon),
      ),
    );
  }

  void _showAddPointDialog() {
    String name = '';
    int role = 1; // 默认选择终点（1）而不是原点（0）

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('添加点位'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: '点位名称',
                  hintText: '如：我的家',
                ),
                onChanged: (value) => name = value,
              ),
              const SizedBox(height: 16),
              const Text('选择类型:'),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<int>(
                      title: const Text('原点'),
                      value: 0,
                      groupValue: role,
                      onChanged: (value) {
                        setDialogState(() {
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
                        setDialogState(() {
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
                    final offset = Offset(
                      (_points.length * 100.0) - 50,
                      (_points.length * 50.0) - 25,
                    );
                    _points.add(MapPoint(
                      name: name,
                      position: offset,
                      role: role,
                    ));
                    // 移除自动显示信息面板的逻辑
                    // 用户需要点击连线才能显示信息面板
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
        ),
      ),
    );
  }

  Widget _buildLineInfoPanel() {
    final origin = _points.firstWhere((p) => p.role == 0, orElse: () => _points.first);
    final dest = _points.firstWhere((p) => p.role == 1, orElse: () => _points.last);

    // 计算模拟数据
    final azimuth = 45.0 + _compassHeading;
    final distance = 1234.5;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${origin.name} → ${dest.name}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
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
            const Divider(height: 24),
            _buildInfoRow('方位角', '${azimuth.toStringAsFixed(1)}°', Colors.red),
            const SizedBox(height: 12),
            _buildInfoRow('方向', _getDirectionName(azimuth), Colors.orange),
            const SizedBox(height: 12),
            _buildInfoRow('二十四山', _getMountainName(azimuth), Colors.green),
            const SizedBox(height: 12),
            _buildInfoRow('八卦', _getTrigramName(azimuth), Colors.blue),
            const SizedBox(height: 12),
            _buildInfoRow('五行', _getElementName(azimuth), Colors.purple),
            const SizedBox(height: 12),
            _buildInfoRow('距离', '${(distance / 1000).toStringAsFixed(2)} km', Colors.teal),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 15,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  String _getDirectionName(double azimuth) {
    final normalized = azimuth % 360;
    if (normalized >= 337.5 || normalized < 22.5) return '正北';
    if (normalized >= 22.5 && normalized < 67.5) return '东北';
    if (normalized >= 67.5 && normalized < 112.5) return '正东';
    if (normalized >= 112.5 && normalized < 157.5) return '东南';
    if (normalized >= 157.5 && normalized < 202.5) return '正南';
    if (normalized >= 202.5 && normalized < 247.5) return '西南';
    if (normalized >= 247.5 && normalized < 292.5) return '正西';
    return '西北';
  }

  String _getMountainName(double azimuth) {
    final mountains = ['子', '癸', '丑', '艮', '寅', '甲', '卯', '乙', '辰', '巽', '巳', '丙',
      '午', '丁', '未', '坤', '申', '庚', '酉', '辛', '戌', '乾', '亥', '壬'];
    final index = ((azimuth % 360) / 15).floor() % 24;
    return mountains[index];
  }

  String _getTrigramName(double azimuth) {
    final trigrams = ['坎卦', '艮卦', '震卦', '巽卦', '离卦', '坤卦', '兑卦', '乾卦'];
    final index = ((azimuth % 360) / 45).floor() % 8;
    return trigrams[index];
  }

  String _getElementName(double azimuth) {
    final elements = ['水', '土', '木', '木', '火', '土', '金', '金'];
    final index = ((azimuth % 360) / 45).floor() % 8;
    return elements[index];
  }

  /// 计算点到线段的最短距离
  double _distanceToLine(Offset point, Offset lineStart, Offset lineEnd) {
    final dx = lineEnd.dx - lineStart.dx;
    final dy = lineEnd.dy - lineStart.dy;

    if (dx == 0 && dy == 0) {
      // 线段退化为点
      return (point - lineStart).distance;
    }

    // 计算投影参数 t
    final t = ((point.dx - lineStart.dx) * dx + (point.dy - lineStart.dy) * dy) /
              (dx * dx + dy * dy);

    if (t < 0) {
      // 最近点是线段起点
      return (point - lineStart).distance;
    } else if (t > 1) {
      // 最近点是线段终点
      return (point - lineEnd).distance;
    } else {
      // 最近点在线段上
      final projection = Offset(
        lineStart.dx + t * dx,
        lineStart.dy + t * dy,
      );
      return (point - projection).distance;
    }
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
    final gridPaint = Paint()
      ..color = Colors.grey[400]!
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 60) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 60) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 绘制点位
    for (var point in points) {
      final pointPaint = Paint()
        ..color = point.role == 0 ? Colors.red : Colors.blue
        ..style = PaintingStyle.fill;

      final pos = Offset(
        size.width / 2 + point.position.dx + center.dx,
        size.height / 2 + point.position.dy + center.dy,
      );

      canvas.drawCircle(pos, 12, pointPaint);

      // 绘制点位名称
      final textPainter = TextPainter(
        text: TextSpan(
          text: point.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(pos.dx - textPainter.width / 2, pos.dy - textPainter.height / 2),
      );
    }

    // 绘制连线
    if (points.length >= 2) {
      final origin = points.firstWhere((p) => p.role == 0, orElse: () => points.first);
      final dest = points.firstWhere((p) => p.role == 1, orElse: () => points.last);

      final linePaint = Paint()
        ..color = Colors.red
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke;

      final originPos = Offset(
        size.width / 2 + origin.position.dx + center.dx,
        size.height / 2 + origin.position.dy + center.dy,
      );
      final destPos = Offset(
        size.width / 2 + dest.position.dx + center.dx,
        size.height / 2 + dest.position.dy + center.dy,
      );

      canvas.drawLine(originPos, destPos, linePaint);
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

    // 外圈背景
    final circlePaint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, circlePaint);

    // 外圈边框
    final borderPaint = Paint()
      ..color = Colors.brown[800]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius, borderPaint);

    // 24山刻度
    for (int i = 0; i < 24; i++) {
      final angle = i * 15 * math.pi / 180;
      final startRadius = radius * 0.85;
      final endRadius = radius * 0.95;

      final start = Offset(
        center.dx + math.sin(angle) * startRadius,
        center.dy - math.cos(angle) * startRadius,
      );
      final end = Offset(
        center.dx + math.sin(angle) * endRadius,
        center.dy - math.cos(angle) * endRadius,
      );

      final tickPaint = Paint()
        ..color = Colors.brown[700]!
        ..strokeWidth = 2;
      canvas.drawLine(start, end, tickPaint);
    }

    // 指北针
    final needlePaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    final needlePath = Path()
      ..moveTo(center.dx, center.dy - radius * 0.7)
      ..lineTo(center.dx - 12, center.dy + 10)
      ..lineTo(center.dx + 12, center.dy + 10)
      ..close();

    canvas.drawPath(needlePath, needlePaint);

    // 方位标记
    final directions = ['北', '东', '南', '西'];
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      final x = center.dx + math.sin(angle) * radius * 0.7;
      final y = center.dy - math.cos(angle) * radius * 0.7;

      final textPainter = TextPainter(
        text: TextSpan(
          text: directions[i],
          style: TextStyle(
            color: Colors.brown[900],
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    }

    // 中心圆
    final centerPaint = Paint()
      ..color = Colors.brown[700]!
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 8, centerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
