import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'models/feng_shui_case.dart';
import 'models/geo_point.dart';
import 'models/life_circle.dart';
import 'models/app_settings.dart';

class AppDatabase {
  static Isar? _isar;

  static Future<Isar> get instance async {
    if (_isar != null && _isar!.isOpen) return _isar!;
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [
        FengShuiCaseSchema,
        GeoPointSchema,
        LifeCircleSchema,
        AppSettingsSchema,
      ],
      directory: dir.path,
      name: 'luopan',
    );
    return _isar!;
  }

  static Future<void> close() async {
    await _isar?.close();
    _isar = null;
  }
}
