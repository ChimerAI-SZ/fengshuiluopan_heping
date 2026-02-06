import 'lat_lng.dart';

/// POI 搜索结果 (与特定地图 SDK 解耦)
class PoiResult {
  final String id;
  final String name;
  final String? address;
  final LuopanLatLng position;
  final String? category;
  final double? distance;

  const PoiResult({
    required this.id,
    required this.name,
    this.address,
    required this.position,
    this.category,
    this.distance,
  });
}
