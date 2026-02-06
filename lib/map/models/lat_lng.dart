/// 经纬度坐标点 (与特定地图 SDK 解耦)
class LuopanLatLng {
  final double latitude;
  final double longitude;

  const LuopanLatLng(this.latitude, this.longitude);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LuopanLatLng &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => latitude.hashCode ^ longitude.hashCode;

  @override
  String toString() => 'LuopanLatLng($latitude, $longitude)';
}

/// 经纬度矩形区域
class LuopanLatLngBounds {
  final LuopanLatLng southwest;
  final LuopanLatLng northeast;

  const LuopanLatLngBounds({
    required this.southwest,
    required this.northeast,
  });
}

/// 相机位置
class LuopanCameraPosition {
  final LuopanLatLng target;
  final double zoom;

  const LuopanCameraPosition({
    required this.target,
    required this.zoom,
  });
}
