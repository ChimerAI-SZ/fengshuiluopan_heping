import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/geo_point.dart';
import '../../../data/repositories/point_repository.dart';
import '../providers/map_state_provider.dart';

/// 选择原点对话框
/// 功能:
/// 1. 显示当前案例的所有原点（单选）
/// 2. 选择后自动切换到罗盘锁定模式
/// 3. 移动地图到原点位置
class SelectOriginDialog extends ConsumerStatefulWidget {
  const SelectOriginDialog({super.key});

  @override
  ConsumerState<SelectOriginDialog> createState() => _SelectOriginDialogState();
}

class _SelectOriginDialogState extends ConsumerState<SelectOriginDialog> {
  int? _selectedPointId;

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapStateProvider);
    final currentCaseId = mapState.currentCaseId;

    if (currentCaseId == null) {
      return AlertDialog(
        title: const Text('选择原点'),
        content: const Text('请先选择一个案例'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      );
    }

    // 直接从 mapState 获取原点列表
    final origins = mapState.originPoints;

    if (origins.isEmpty) {
      return AlertDialog(
        title: const Text('选择原点'),
        content: const Text('暂无原点，请在堪舆管理中添加。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      );
    }

    return AlertDialog(
      title: const Text('选择原点'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: origins.length,
          itemBuilder: (context, index) {
            final point = origins[index];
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
