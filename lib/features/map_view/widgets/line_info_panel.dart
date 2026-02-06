import 'package:flutter/material.dart';
import '../../../map/models/lat_lng.dart';
import '../../../core/feng_shui_engine.dart';

/// 连线信息数据
class LineInfo {
  final String originName;
  final LuopanLatLng originPos;
  final String destName;
  final LuopanLatLng destPos;

  const LineInfo({
    required this.originName,
    required this.originPos,
    required this.destName,
    required this.destPos,
  });
}

/// 连线信息面板 (底部弹出)
class LineInfoPanel extends StatelessWidget {
  final LineInfo info;
  final VoidCallback onClose;

  const LineInfoPanel({
    super.key,
    required this.info,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    // 计算方位角和距离
    final azimuth = FengShuiEngine.calculateAzimuth(
      info.originPos,
      info.destPos,
    );

    final distance = FengShuiEngine.calculateDistance(
      info.originPos,
      info.destPos,
    );

    // 获取风水信息
    final mountain = FengShuiEngine.get24Mountain(azimuth);
    final trigram = FengShuiEngine.getTrigram(azimuth);
    final wuXing = FengShuiEngine.getWuXing(azimuth);
    final sittingFacing = FengShuiEngine.getSittingFacing(azimuth);

    // 方向名称 (简化版: 8方位)
    final direction = _getDirectionName(azimuth);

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 标题栏
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${info.originName} → ${info.destName}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: onClose,
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // 信息网格
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _InfoRow(
                  label: '方位角',
                  value: '${azimuth.toStringAsFixed(1)}°',
                  color: Colors.red,
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  label: '方向',
                  value: direction,
                  color: Colors.orange,
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  label: '二十四山',
                  value: mountain.name,
                  color: Colors.green,
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  label: '八卦',
                  value: trigram.name,
                  color: Colors.blue,
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  label: '五行',
                  value: wuXing.name,
                  color: Colors.purple,
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  label: '坐向',
                  value: sittingFacing,
                  color: Colors.indigo,
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  label: '距离',
                  value: _formatDistance(distance),
                  color: Colors.teal,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.toStringAsFixed(1)} m';
    } else {
      return '${(meters / 1000).toStringAsFixed(2)} km';
    }
  }

  String _getDirectionName(double azimuth) {
    if (azimuth >= 337.5 || azimuth < 22.5) return '北';
    if (azimuth >= 22.5 && azimuth < 67.5) return '东北';
    if (azimuth >= 67.5 && azimuth < 112.5) return '东';
    if (azimuth >= 112.5 && azimuth < 157.5) return '东南';
    if (azimuth >= 157.5 && azimuth < 202.5) return '南';
    if (azimuth >= 202.5 && azimuth < 247.5) return '西南';
    if (azimuth >= 247.5 && azimuth < 292.5) return '西';
    return '西北';
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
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
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
