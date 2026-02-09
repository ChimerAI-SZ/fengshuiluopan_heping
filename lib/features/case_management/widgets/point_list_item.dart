import 'package:flutter/material.dart';
import '../../../data/models/geo_point.dart';

/// 点位列表项组件
class PointListItem extends StatelessWidget {
  final GeoPoint point;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const PointListItem({
    super.key,
    required this.point,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isOrigin = point.role == GeoPoint.roleOrigin;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isOrigin
              ? Colors.green.shade100
              : Colors.blue.shade100,
          child: Icon(
            isOrigin ? Icons.home : Icons.location_on,
            color: isOrigin ? Colors.green : Colors.blue,
            size: 20,
          ),
        ),
        title: Text(
          point.name,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '经度: ${point.longitude.toStringAsFixed(6)}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              '纬度: ${point.latitude.toStringAsFixed(6)}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              onPressed: onEdit,
              tooltip: '编辑',
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 20),
              color: Colors.red.shade400,
              onPressed: onDelete,
              tooltip: '删除',
            ),
          ],
        ),
      ),
    );
  }
}
