import 'package:isar_community/isar.dart';

part 'app_settings.g.dart';

@collection
class AppSettings {
  /// 单例: 始终使用 id = 0
  Id id = 0;

  /// 是否已完成新手引导
  bool hasCompletedOnboarding = false;

  /// 上次打开的案例 ID
  int? lastCaseId;

  /// 上次选中的原点 ID
  int? lastOriginPointId;
}
