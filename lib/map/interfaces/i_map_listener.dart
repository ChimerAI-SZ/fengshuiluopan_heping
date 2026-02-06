import '../models/lat_lng.dart';

/// 地图事件监听接口
abstract class IMapListener {
  /// 地图相机移动事件流
  Stream<LuopanCameraPosition> get onCameraMove;

  /// 地图相机移动结束事件流
  Stream<LuopanCameraPosition> get onCameraIdle;

  /// 地图单击事件流
  Stream<LuopanLatLng> get onTap;

  /// 地图长按事件流
  Stream<LuopanLatLng> get onLongPress;

  /// Marker 点击事件流 (返回 markerId)
  Stream<String> get onMarkerTap;

  /// 折线点击事件流 (返回 polylineId)
  Stream<String> get onPolylineTap;
}
