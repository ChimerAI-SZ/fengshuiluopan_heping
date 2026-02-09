import 'package:isar_community/isar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database.dart';
import '../models/geo_point.dart';

/// Point Repository Provider
final pointRepositoryProvider = Provider<PointRepository>((ref) {
  return PointRepository();
});

class PointRepository {
  Future<Isar> get _db => AppDatabase.instance;

  /// 创建点位
  Future<int> createPoint({
    required int caseId,
    required String name,
    required double latitude,
    required double longitude,
    required int role,
  }) async {
    final db = await _db;
    // 检查限制: 原点 ≤ 2, 终点 ≤ 5
    final existingCount = await db.geoPoints
        .filter()
        .caseIdEqualTo(caseId)
        .roleEqualTo(role)
        .count();
    final limit = role == GeoPoint.roleOrigin ? 2 : 5;
    if (existingCount >= limit) {
      throw Exception(
        role == GeoPoint.roleOrigin
            ? '原点数量已达上限(最多2个)'
            : '终点数量已达上限(最多5个)',
      );
    }

    final point = GeoPoint()
      ..caseId = caseId
      ..name = name
      ..latitude = latitude
      ..longitude = longitude
      ..role = role
      ..sortOrder = existingCount
      ..createdAt = DateTime.now();
    return db.writeTxn(() => db.geoPoints.put(point));
  }

  /// 获取案例下所有点位
  Future<List<GeoPoint>> getPointsByCase(int caseId) async {
    final db = await _db;
    return db.geoPoints
        .filter()
        .caseIdEqualTo(caseId)
        .sortBySortOrder()
        .findAll();
  }

  /// 获取案例下所有原点
  Future<List<GeoPoint>> getOriginsByCase(int caseId) async {
    final db = await _db;
    return db.geoPoints
        .filter()
        .caseIdEqualTo(caseId)
        .roleEqualTo(GeoPoint.roleOrigin)
        .sortBySortOrder()
        .findAll();
  }

  /// 获取案例下所有终点
  Future<List<GeoPoint>> getDestinationsByCase(int caseId) async {
    final db = await _db;
    return db.geoPoints
        .filter()
        .caseIdEqualTo(caseId)
        .roleEqualTo(GeoPoint.roleDestination)
        .sortBySortOrder()
        .findAll();
  }

  /// 根据 ID 获取点位
  Future<GeoPoint?> getPointById(int id) async {
    final db = await _db;
    return db.geoPoints.get(id);
  }

  /// 更新点位
  Future<void> updatePoint(GeoPoint point) async {
    final db = await _db;
    await db.writeTxn(() => db.geoPoints.put(point));
  }

  /// 删除点位
  Future<bool> deletePoint(int id) async {
    final db = await _db;
    return db.writeTxn(() => db.geoPoints.delete(id));
  }
}
