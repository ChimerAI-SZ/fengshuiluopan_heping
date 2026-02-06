import 'package:flutter/material.dart';

/// 地图右侧按键区 (V0 版本: 放大/缩小/图层切换/加点)
class MapSideButtons extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onToggleLayer;
  final VoidCallback onAddPoint;
  final bool isSatellite;

  const MapSideButtons({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onToggleLayer,
    required this.onAddPoint,
    required this.isSatellite,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 12,
      top: MediaQuery.of(context).padding.top + 60,
      child: Column(
        children: [
          _buildButton(
            icon: Icons.add,
            tooltip: '添加点位',
            onTap: onAddPoint,
          ),
          const SizedBox(height: 8),
          _buildDivider(),
          const SizedBox(height: 8),
          _buildButton(
            icon: Icons.add_circle_outline,
            tooltip: '放大',
            onTap: onZoomIn,
          ),
          const SizedBox(height: 4),
          _buildButton(
            icon: Icons.remove_circle_outline,
            tooltip: '缩小',
            onTap: onZoomOut,
          ),
          const SizedBox(height: 8),
          _buildButton(
            icon: isSatellite ? Icons.map : Icons.satellite_alt,
            tooltip: isSatellite ? '矢量图' : '卫星图',
            onTap: onToggleLayer,
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Tooltip(
            message: tooltip,
            child: Icon(icon, size: 22, color: Colors.black87),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 30,
      height: 1,
      color: Colors.grey[300],
    );
  }
}
