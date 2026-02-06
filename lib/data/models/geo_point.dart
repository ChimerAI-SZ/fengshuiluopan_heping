import 'package:isar_community/isar.dart';

part 'geo_point.g.dart';

@collection
class GeoPoint {
  Id id = Isar.autoIncrement;

  /// 外键: 关联 FengShuiCase.id
  late int caseId;

  /// 点位名称 (如 "大门", "主卧")
  late String name;

  /// WGS-84 纬度 (高精度)
  late double latitude;

  /// WGS-84 经度 (高精度)
  late double longitude;

  /// 0: 原点 (立极点), 1: 终点 (砂水点)
  int role = 0;

  /// 排序序号
  int sortOrder = 0;

  late DateTime createdAt;

  /// 便捷常量
  static const int roleOrigin = 0;
  static const int roleDestination = 1;
}
