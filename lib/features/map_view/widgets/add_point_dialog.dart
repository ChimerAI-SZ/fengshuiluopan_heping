import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/geo_point.dart';
import '../../../data/models/feng_shui_case.dart';
import '../../../data/repositories/case_repository.dart';

/// 加点结果
class AddPointResult {
  final String name;
  final int role;
  final int caseId; // 新增: 案例 ID

  const AddPointResult({
    required this.name,
    required this.role,
    required this.caseId,
  });
}

/// 加点对话框 (V1: 支持选择案例)
class AddPointDialog extends ConsumerStatefulWidget {
  const AddPointDialog({super.key});

  @override
  ConsumerState<AddPointDialog> createState() => _AddPointDialogState();
}

class _AddPointDialogState extends ConsumerState<AddPointDialog> {
  final _nameController = TextEditingController();
  int _selectedRole = GeoPoint.roleOrigin;
  int? _selectedCaseId;
  List<FengShuiCase> _cases = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCases();
  }

  Future<void> _loadCases() async {
    try {
      final caseRepo = ref.read(caseRepositoryProvider);
      final cases = await caseRepo.getAllCases();
      if (mounted) {
        setState(() {
          _cases = cases;
          _isLoading = false;
          // 默认选中第一个案例
          if (cases.isNotEmpty) {
            _selectedCaseId = cases.first.id;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载案例失败: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AlertDialog(
        content: SizedBox(
          height: 100,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_cases.isEmpty) {
      return AlertDialog(
        title: const Text('无可用案例'),
        content: const Text('请先在堪舆管理中创建案例'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确定'),
          ),
        ],
      );
    }

    return AlertDialog(
      title: const Text('添加点位'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 点位名称
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '点位名称',
                hintText: '如：我的家',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            // 选择案例
            const Text(
              '选择案例',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: _selectedCaseId,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              items: _cases.map((case_) {
                return DropdownMenuItem<int>(
                  value: case_.id,
                  child: Text(
                    case_.title,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCaseId = value;
                });
              },
            ),
            const SizedBox(height: 16),
            // 选择点位类型
            const Text(
              '点位类型',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<int>(
                    title: const Text('原点'),
                    value: GeoPoint.roleOrigin,
                    groupValue: _selectedRole,
                    onChanged: (value) {
                      setState(() {
                        _selectedRole = value!;
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                Expanded(
                  child: RadioListTile<int>(
                    title: const Text('终点'),
                    value: GeoPoint.roleDestination,
                    groupValue: _selectedRole,
                    onChanged: (value) {
                      setState(() {
                        _selectedRole = value!;
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('请输入点位名称')),
              );
              return;
            }
            if (_selectedCaseId == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('请选择案例')),
              );
              return;
            }
            Navigator.pop(
              context,
              AddPointResult(
                name: name,
                role: _selectedRole,
                caseId: _selectedCaseId!,
              ),
            );
          },
          child: const Text('确定'),
        ),
      ],
    );
  }
}
