import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/models/feng_shui_case.dart';
import '../../data/models/geo_point.dart';
import '../../data/repositories/point_repository.dart';
import 'widgets/add_point_dialog.dart';
import 'widgets/point_list_item.dart';

/// 案例详情页
class CaseDetailPage extends ConsumerStatefulWidget {
  final FengShuiCase case_;

  const CaseDetailPage({
    super.key,
    required this.case_,
  });

  @override
  ConsumerState<CaseDetailPage> createState() => _CaseDetailPageState();
}

class _CaseDetailPageState extends ConsumerState<CaseDetailPage> {
  @override
  Widget build(BuildContext context) {
    final pointRepo = ref.watch(pointRepositoryProvider);
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.case_.title),
        backgroundColor: Colors.brown[700],
      ),
      body: Column(
        children: [
          // 案例信息卡片
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.folder,
                        color: Colors.brown[700],
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.case_.title,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (widget.case_.description != null &&
                                widget.case_.description!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                widget.case_.description!,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        '创建于 ${dateFormat.format(widget.case_.createdAt)}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 点位列表标题
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text(
                  '点位列表',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                FutureBuilder<List<GeoPoint>>(
                  future: pointRepo.getPointsByCase(widget.case_.id),
                  builder: (context, snapshot) {
                    final points = snapshot.data ?? [];
                    final originCount = points.where((p) => p.role == GeoPoint.roleOrigin).length;
                    final destCount = points.where((p) => p.role == GeoPoint.roleDestination).length;
                    return Text(
                      '原点: $originCount  终点: $destCount',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // 点位列表
          Expanded(
            child: FutureBuilder<List<GeoPoint>>(
              future: pointRepo.getPointsByCase(widget.case_.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('加载失败: ${snapshot.error}'),
                  );
                }

                final points = snapshot.data ?? [];

                if (points.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_off,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '暂无点位',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '点击右下角 + 按钮添加点位',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // 分组显示：原点和终点
                final origins = points.where((p) => p.role == GeoPoint.roleOrigin).toList();
                final destinations = points.where((p) => p.role == GeoPoint.roleDestination).toList();

                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    if (origins.isNotEmpty) ...[
                      _buildSectionHeader('原点', origins.length, Colors.red),
                      ...origins.map((point) => PointListItem(
                            point: point,
                            onEdit: () => _showEditPointDialog(point),
                            onDelete: () => _showDeletePointDialog(point),
                          )),
                      const SizedBox(height: 16),
                    ],
                    if (destinations.isNotEmpty) ...[
                      _buildSectionHeader('终点', destinations.length, Colors.blue),
                      ...destinations.map((point) => PointListItem(
                            point: point,
                            onEdit: () => _showEditPointDialog(point),
                            onDelete: () => _showDeletePointDialog(point),
                          )),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddPointDialog,
        child: const Icon(Icons.add_location),
      ),
    );
  }

  Widget _buildSectionHeader(String title, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 显示添加点位对话框
  void _showAddPointDialog() {
    showDialog(
      context: context,
      builder: (context) => AddPointDialog(
        caseId: widget.case_.id,
        onConfirm: () {
          setState(() {}); // 刷新列表
        },
      ),
    );
  }

  /// 显示编辑点位对话框
  void _showEditPointDialog(GeoPoint point) {
    showDialog(
      context: context,
      builder: (context) => AddPointDialog(
        caseId: widget.case_.id,
        initialPoint: point,
        isEdit: true,
        onConfirm: () {
          setState(() {}); // 刷新列表
        },
      ),
    );
  }

  /// 显示删除点位确认对话框
  void _showDeletePointDialog(GeoPoint point) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除点位"${point.name}"吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              final pointRepo = ref.read(pointRepositoryProvider);
              await pointRepo.deletePoint(point.id);
              if (mounted) {
                Navigator.pop(context);
                setState(() {}); // 刷新列表
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('"${point.name}" 已删除')),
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
