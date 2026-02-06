import 'package:isar_community/isar.dart';
import '../database.dart';
import '../models/life_circle.dart';

class LifeCircleRepository {
  Future<Isar> get _db => AppDatabase.instance;

  /// 获取生活圈 (单例模式, 不存在则创建)
  Future<LifeCircle> getLifeCircle() async {
    final db = await _db;
    var lc = await db.lifeCircles.get(1);
    if (lc == null) {
      lc = LifeCircle();
      await db.writeTxn(() => db.lifeCircles.put(lc!));
    }
    return lc;
  }

  /// 更新生活圈
  Future<void> updateLifeCircle(LifeCircle lc) async {
    final db = await _db;
    await db.writeTxn(() => db.lifeCircles.put(lc));
  }

  /// 重置生活圈
  Future<void> resetLifeCircle() async {
    final db = await _db;
    await db.writeTxn(() => db.lifeCircles.clear());
  }
}
