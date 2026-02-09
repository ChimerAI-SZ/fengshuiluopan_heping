import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/geo_point.dart';
import '../../../data/repositories/point_repository.dart';

/// 添加/编辑点位对话框
class AddPointDialog extends ConsumerStatefulWidget {
  final int caseId;
  final GeoPoint? initialPoint; // 如果为 null 则是添加，否则是编辑
  final bool isEdit; // 是否为编辑模式
  final VoidCallback onConfirm; // 确认回调

  const AddPointDialog({
    super.key,
    required this.caseId,
    this.initialPoint,
    this.isEdit = false,
    required this.onConfirm,
  });

  @override
  ConsumerState<AddPointDialog> createState() => _AddPointDialogState();
}

class _AddPointDialogState extends ConsumerState<AddPointDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _longitudeController;
  late TextEditingController _latitudeController;
  late int _role;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialPoint?.name ?? '',
    );
    _longitudeController = TextEditingController(
      text: widget.initialPoint?.longitude.toString() ?? '',
    );
    _latitudeController = TextEditingController(
      text: widget.initialPoint?.latitude.toString() ?? '',
    );
    _role = widget.initialPoint?.role ?? GeoPoint.roleOrigin;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _longitudeController.dispose();
    _latitudeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEdit ? '编辑点位' : '添加点位'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 点位类型选择（仅在添加时显示）
              if (!widget.isEdit)
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(
                      value: 0,
                      label: Text('原点'),
                      icon: Icon(Icons.home, size: 16),
                    ),
                    ButtonSegment(
                      value: 1,
                      label: Text('终点'),
                      icon: Icon(Icons.location_on, size: 16),
                    ),
                  ],
                  selected: {_role},
                  onSelectionChanged: (Set<int> newSelection) {
                    setState(() {
                      _role = newSelection.first;
                    });
                  },
                ),
              if (!widget.isEdit) const SizedBox(height: 16),
              // 点位名称
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '点位名称',
                  hintText: '请输入点位名称',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入点位名称';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // 经度
              TextFormField(
                controller: _longitudeController,
                decoration: const InputDecoration(
                  labelText: '经度',
                  hintText: '请输入经度（-180 ~ 180）',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')),
                ],
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入经度';
                  }
                  final longitude = double.tryParse(value);
                  if (longitude == null) {
                    return '请输入有效的数字';
                  }
                  if (longitude < -180 || longitude > 180) {
                    return '经度范围：-180 ~ 180';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // 纬度
              TextFormField(
                controller: _latitudeController,
                decoration: const InputDecoration(
                  labelText: '纬度',
                  hintText: '请输入纬度（-90 ~ 90）',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')),
                ],
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入纬度';
                  }
                  final latitude = double.tryParse(value);
                  if (latitude == null) {
                    return '请输入有效的数字';
                  }
                  if (latitude < -90 || latitude > 90) {
                    return '纬度范围：-90 ~ 90';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _handleSubmit,
          child: Text(widget.isEdit ? '保存' : '添加'),
        ),
      ],
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      final pointRepo = ref.read(pointRepositoryProvider);

      if (widget.isEdit && widget.initialPoint != null) {
        // 编辑模式：更新现有点位
        final updatedPoint = widget.initialPoint!
          ..name = _nameController.text.trim()
          ..longitude = double.parse(_longitudeController.text.trim())
          ..latitude = double.parse(_latitudeController.text.trim());

        await pointRepo.updatePoint(updatedPoint);
      } else {
        // 添加模式：创建新点位
        await pointRepo.createPoint(
          caseId: widget.caseId,
          name: _nameController.text.trim(),
          latitude: double.parse(_latitudeController.text.trim()),
          longitude: double.parse(_longitudeController.text.trim()),
          role: _role,
        );
      }

      if (mounted) {
        Navigator.of(context).pop();
        widget.onConfirm();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isEdit ? '点位已更新' : '点位已添加'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('操作失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}