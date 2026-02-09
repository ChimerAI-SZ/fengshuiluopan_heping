import 'package:flutter/material.dart';

/// 地图右侧按键区 (V1 版本: 加点/定位/罗盘模式/原点/终点/列表/放大/缩小/图层切换)
class MapSideButtons extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onToggleLayer;
  final VoidCallback onAddPoint;
  final VoidCallback onLocate;
  final VoidCallback onToggleCompassMode;
  final VoidCallback onSelectOrigin;     // 新增: 选择原点
  final VoidCallback onSelectDestination; // 新增: 选择终点
  final VoidCallback onShowPointList;     // 新增: 显示点位列表
  final bool isSatellite;
  final bool isCompassLocked;

  const MapSideButtons({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onToggleLayer,
    required this.onAddPoint,
    required this.onLocate,
    required this.onToggleCompassMode,
    required this.onSelectOrigin,
    required this.onSelectDestination,
    required this.onShowPointList,
    required this.isSatellite,
    required this.isCompassLocked,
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
            icon: Icons.my_location,
            tooltip: '定位到当前位置',
            onTap: onLocate,
          ),
          const SizedBox(height: 8),
          _buildButton(
            icon: isCompassLocked ? Icons.lock : Icons.lock_open,
            tooltip: isCompassLocked ? '罗盘已锁定' : '罗盘已解锁',
            onTap: onToggleCompassMode,
          ),
          const SizedBox(height: 8),
          _buildDivider(),
          const SizedBox(height: 8),
          _buildButton(
            icon: Icons.radio_button_checked,
            tooltip: '选择原点',
            onTap: onSelectOrigin,
          ),
          const SizedBox(height: 8),
          _buildButton(
            icon: Icons.place,
            tooltip: '选择终点',
            onTap: onSelectDestination,
          ),
          const SizedBox(height: 8),
          _buildButton(
            icon: Icons.list,
            tooltip: '点位列表',
            onTap: onShowPointList,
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
