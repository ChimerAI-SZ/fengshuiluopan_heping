import 'package:isar_community/isar.dart';

part 'life_circle.g.dart';

@collection
class LifeCircle {
  Id id = Isar.autoIncrement;

  /// 家 - 对应 GeoPoint.id
  int? homePointId;

  /// 公司/工作地点 - 对应 GeoPoint.id
  int? workPointId;

  /// 娱乐/常去场所 - 对应 GeoPoint.id
  int? leisurePointId;

  /// 向导进度 (0=未开始, 1=已设家, 2=已设公司, 3=已完成)
  int wizardStep = 0;

  /// 是否已完成向导
  bool isComplete = false;
}
