import 'lat_lng.dart';

/// Marker 配置 (与特定地图 SDK 解耦)
class LuopanMarkerOptions {
  final String id;
  final LuopanLatLng position;
  final String? title;
  final String? snippet;
  final double anchorU;
  final double anchorV;
  final bool draggable;
  final bool visible;

  const LuopanMarkerOptions({
    required this.id,
    required this.position,
    this.title,
    this.snippet,
    this.anchorU = 0.5,
    this.anchorV = 0.5,
    this.draggable = false,
    this.visible = true,
  });
}
