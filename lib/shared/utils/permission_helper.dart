import 'package:permission_handler/permission_handler.dart';

/// 权限管理工具
class PermissionHelper {
  /// 请求 GPS 定位权限
  static Future<bool> requestLocationPermission() async {
    var status = await Permission.location.status;
    if (status.isGranted) return true;

    status = await Permission.location.request();
    if (status.isGranted) return true;

    // 如果用户拒绝且选择了"不再询问"
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }

    return false;
  }

  /// 检查定位权限是否已授予
  static Future<bool> hasLocationPermission() async {
    return await Permission.location.isGranted;
  }
}
