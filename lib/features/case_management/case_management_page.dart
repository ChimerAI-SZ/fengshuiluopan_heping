import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/feng_shui_case.dart';
import '../../data/repositories/case_repository.dart';
import 'widgets/case_list_item.dart';
import 'widgets/create_case_dialog.dart';

/// 堪舆管理页面
class CaseManagementPage extends ConsumerStatefulWidget {
  const CaseManagementPage({super.key});

  @override
  ConsumerState<CaseManagementPage> createState() => _CaseManagementPageState();
}

class _CaseManagementPageState extends ConsumerState<CaseManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final caseRepo = ref.watch(caseRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('堪舆管理'),
        backgroundColor: Colors.brown[700],
      ),
      body: Column(
        children: [
          // 搜索栏
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '搜索案例名称...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // 案例列表
          Expanded(
            child: FutureBuilder<List<FengShuiCase>>(
              future: _searchQuery.isEmpty
                  ? caseRepo.getAllCases()
                  : caseRepo.searchCases(_searchQuery),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('加载失败: ${snapshot.error}'),
                  );
                }

                final cases = snapshot.data ?? [];

                if (cases.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_open,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty ? '暂无案例' : '未找到匹配的案例',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (_searchQuery.isEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            '点击右下角 + 按钮创建新案例',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: cases.length,
                  itemBuilder: (context, index) {
                    return CaseListItem(
                      case_: cases[index],
                      onTap: () {
                        // TODO: 导航到案例详情页
                      },
                      onEdit: () {
                        _showEditCaseDialog(cases[index]);
                      },
                      onDelete: () {
                        _showDeleteConfirmDialog(cases[index]);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateCaseDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  /// 显示创建案例对话框
  void _showCreateCaseDialog() {
    showDialog(
      context: context,
      builder: (context) => CreateCaseDialog(
        onConfirm: (title, description) async {
          final caseRepo = ref.read(caseRepositoryProvider);
          await caseRepo.createCase(
            title: title,
            description: description,
          );
          setState(() {}); // 刷新列表
        },
      ),
    );
  }

  /// 显示编辑案例对话框
  void _showEditCaseDialog(FengShuiCase case_) {
    showDialog(
      context: context,
      builder: (context) => CreateCaseDialog(
        initialTitle: case_.title,
        initialDescription: case_.description,
        isEdit: true,
        onConfirm: (title, description) async {
          final caseRepo = ref.read(caseRepositoryProvider);
          await caseRepo.updateCase(
            case_.id,
            title: title,
            description: description,
          );
          setState(() {}); // 刷新列表
        },
      ),
    );
  }

  /// 显示删除确认对话框
  void _showDeleteConfirmDialog(FengShuiCase case_) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除案例"${case_.title}"吗？\n此操作将同时删除该案例下的所有点位。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              final caseRepo = ref.read(caseRepositoryProvider);
              await caseRepo.deleteCase(case_.id);
              if (mounted) {
                Navigator.pop(context);
                setState(() {}); // 刷新列表
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('"${case_.title}" 已删除')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}
