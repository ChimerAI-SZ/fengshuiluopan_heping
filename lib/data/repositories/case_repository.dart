import 'package:isar_community/isar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database.dart';
import '../models/feng_shui_case.dart';
import '../models/geo_point.dart';

/// CaseRepository Provider
final caseRepositoryProvider = Provider<CaseRepository>((ref) {
  return CaseRepository();
});

class CaseRepository {
  Future<Isar> get _db => AppDatabase.instance;

  /// 创建案例
  Future<int> createCase({
    required String title,
    String? description,
    int type = 0,
  }) async {
    final db = await _db;
    final now = DateTime.now();
    final fCase = FengShuiCase()
      ..title = title
      ..description = description
      ..type = type
      ..createdAt = now
      ..updatedAt = now;
    return db.writeTxn(() => db.fengShuiCases.put(fCase));
  }

  /// 获取所有普通案例
  Future<List<FengShuiCase>> getAllCases() async {
    final db = await _db;
    return db.fengShuiCases.filter().typeEqualTo(0).findAll();
  }

  /// 根据 ID 获取案例
  Future<FengShuiCase?> getCaseById(int id) async {
    final db = await _db;
    return db.fengShuiCases.get(id);
  }

  /// 更新案例
  Future<void> updateCase(
    int id, {
    required String title,
    String? description,
  }) async {
    final db = await _db;
    final fCase = await db.fengShuiCases.get(id);
    if (fCase != null) {
      fCase.title = title;
      fCase.description = description;
      fCase.updatedAt = DateTime.now();
      await db.writeTxn(() => db.fengShuiCases.put(fCase));
    }
  }

  /// 删除案例 (同时删除关联点位)
  Future<void> deleteCase(int caseId) async {
    final db = await _db;
    await db.writeTxn(() async {
      // 先删除关联点位
      final pointIds = await db.geoPoints
          .filter()
          .caseIdEqualTo(caseId)
          .idProperty()
          .findAll();
      await db.geoPoints.deleteAll(pointIds);
      // 再删除案例
      await db.fengShuiCases.delete(caseId);
    });
  }

  /// 搜索案例
  Future<List<FengShuiCase>> searchCases(String keyword) async {
    final db = await _db;
    return db.fengShuiCases
        .filter()
        .typeEqualTo(0)
        .titleContains(keyword, caseSensitive: false)
        .findAll();
  }
}
