import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/geo_point.dart';
import '../../../data/repositories/point_repository.dart';
import '../providers/map_state_provider.dart';

/// 点位列表对话框
/// 功能:
/// 1. 显示当前案例的所有点位（原点和终点）
/// 2. 点击点位可以定位到该点位
/// 3. 长按点位可以删除
class PointListDialog extends ConsumerStatefulWidget {
  const PointListDialog({super.key});

  @override
  ConsumerState<PointListDialog> createState() => _PointListDialogState();
}

class _PointListDialogState extends ConsumerState<PointListDialog> {
  List<GeoPoint>? _allPoints;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    try {
      final mapState = ref.read(mapStateProvider);
      final currentCaseId = mapState.currentCaseId;

      if (currentCaseId == null) {
        setState(() {
          _isLoading = false;
          _error = '请先选择一个案例';
        });
        return;
      }

      final pointRepo = ref.read(pointRepositoryProvider);
      final points = await pointRepo.getPointsByCase(currentCaseId);

      setState(() {
        _allPoints = points;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = '加载失败: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('点位列表'),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: _buildContent(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('关闭'),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text(_error!));
    }

    if (_allPoints == null || _allPoints!.isEmpty) {
      return const Center(child: Text('当前案例没有点位'));
    }

    return ListView.builder(
      itemCount: _allPoints!.length,
      itemBuilder: (context, index) {
        final point = _allPoints![index];
        return _PointListItem(
          point: point,
          onTap: () {
            // 返回点位 ID，用于定位
            Navigator.of(context).pop(point.id);
          },
          onDelete: () async {
            // 确认删除
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('确认删除'),
                content: Text('确定要删除点位 "${point.name}" 吗？'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('取消'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('删除'),
                  ),
                ],
              ),
            );

            if (confirmed == true) {
              try {
                final pointRepo = ref.read(pointRepositoryProvider);
                await pointRepo.deletePoint(point.id);

                // 重新加载点位列表
                await _loadPoints();

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('已删除: ${point.name}')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('删除失败: $e')),
                  );
                }
              }
            }
          },
        );
      },
    );
  }
}

/// 点位列表项
class _PointListItem extends StatelessWidget {
  final GeoPoint point;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PointListItem({
    required this.point,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        title: Text(point.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              '角色: ${_getRoleText(point.role)}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: onDelete,
        ),
        onTap: onTap,
      ),
    );
  }

  String _getRoleText(int role) {
    switch (role) {
      case GeoPoint.roleOrigin:
        return '原点';
      case GeoPoint.roleDestination:
        return '终点';
      default:
        return '未知';
    }
  }
}
