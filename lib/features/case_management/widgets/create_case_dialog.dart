import 'package:flutter/material.dart';

/// 创建/编辑案例对话框
class CreateCaseDialog extends StatefulWidget {
  final String? initialTitle;
  final String? initialDescription;
  final bool isEdit;
  final Function(String title, String? description) onConfirm;

  const CreateCaseDialog({
    super.key,
    this.initialTitle,
    this.initialDescription,
    this.isEdit = false,
    required this.onConfirm,
  });

  @override
  State<CreateCaseDialog> createState() => _CreateCaseDialogState();
}

class _CreateCaseDialogState extends State<CreateCaseDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _descriptionController = TextEditingController(text: widget.initialDescription);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEdit ? '编辑案例' : '新建堪舆案例'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: '案例名称 *',
                  hintText: '如：我的家',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入案例名称';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: '案例描述（可选）',
                  hintText: '如：位于北京市朝阳区',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final title = _titleController.text.trim();
              final description = _descriptionController.text.trim();
              widget.onConfirm(
                title,
                description.isEmpty ? null : description,
              );
              Navigator.pop(context);
            }
          },
          child: Text(widget.isEdit ? '保存' : '创建'),
        ),
      ],
    );
  }
}
