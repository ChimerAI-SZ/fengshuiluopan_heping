import 'package:isar_community/isar.dart';

part 'feng_shui_case.g.dart';

@collection
class FengShuiCase {
  Id id = Isar.autoIncrement;

  /// 案例名称 (必填)
  late String title;

  /// 案例描述 (可选)
  String? description;

  late DateTime createdAt;
  late DateTime updatedAt;

  /// 0: 普通案例, 1: 生活圈模式
  int type = 0;
}
