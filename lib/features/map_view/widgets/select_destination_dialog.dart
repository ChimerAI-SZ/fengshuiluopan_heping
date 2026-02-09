import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/geo_point.dart';
import '../../../data/repositories/point_repository.dart';
import '../providers/map_state_provider.dart';

/// 选择终点对话框
/// 功能:
/// 1. 显示当前选中原点的所有终点（单选）
/// 2. 选择后移动地图到终点位置
/// 3. 不改变罗盘模式
class SelectDestinationDialog extends ConsumerStatefulWidget {
  const SelectDestinationDialog({super.key});

  @override
  ConsumerState<SelectDestinationDialog> createState() =>
      _SelectDestinationDialogState();
}

class _SelectDestinationDialogState
    extends ConsumerState<SelectDestinationDialog> {
  int? _selectedPointId;

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapStateProvider);
    final selectedOriginIndex = mapState.selectedOriginIndex;

    if (selectedOriginIndex == null) {
      return AlertDialog(
        title: const Text('选择终点'),
        content: const Text('请先选择一个原点'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      );
    }

    // 获取当前选中原点的所有终点
    final destinations = mapState.destinationPoints;

    if (destinations.isEmpty) {
      return AlertDialog(
        title: const Text('选择终点'),
        content: const Text('当前原点没有终点，请在堪舆管理中添加。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      );
    }

    return AlertDialog(
      title: const Text('选择终点'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: destinations.length,
          itemBuilder: (context, index) {
            final point = destinations[index];
            final isSelected = _selectedPointId == point.id;

            return RadioListTile<int>(
              value: point.id,
              groupValue: _selectedPointId,
              onChanged: (value) {
                setState(() {
                  _selectedPointId = value;
                });
              },
              title: Text(point.name),
              subtitle: Text(
                '${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}',
                style: const TextStyle(fontSize: 12),
              ),
              selected: isSelected,
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _selectedPointId == null
              ? null
              : () {
                  Navigator.of(context).pop(_selectedPointId);
                },
          child: const Text('确定'),
        ),
      ],
    );
  }
}
