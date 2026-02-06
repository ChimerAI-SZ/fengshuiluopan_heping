import 'package:flutter/material.dart';
import '../../../data/models/geo_point.dart';

/// 加点结果
class AddPointResult {
  final String name;
  final int role;

  const AddPointResult({
    required this.name,
    required this.role,
  });
}

/// 加点对话框 (V0: 简化版)
class AddPointDialog extends StatefulWidget {
  const AddPointDialog({super.key});

  @override
  State<AddPointDialog> createState() => _AddPointDialogState();
}

class _AddPointDialogState extends State<AddPointDialog> {
  final _nameController = TextEditingController();
  int _selectedRole = GeoPoint.roleOrigin;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('添加点位'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: '点位名称',
              hintText: '如：我的家',
            ),
            autofocus: true,
          ),
          const SizedBox(height: 16),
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
            final name = _nameController.text.trim();
            if (name.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('请输入点位名称')),
              );
              return;
            }
            Navigator.pop(
              context,
              AddPointResult(name: name, role: _selectedRole),
            );
          },
          child: const Text('确定'),
        ),
      ],
    );
  }
}
