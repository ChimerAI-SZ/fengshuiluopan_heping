import 'dart:ui' show Color;
import 'lat_lng.dart';

/// 折线配置 (与特定地图 SDK 解耦)
class LuopanPolylineOptions {
  final String id;
  final List<LuopanLatLng> points;
  final Color color;
  final double width;
  final bool dashed;
  final bool visible;

  const LuopanPolylineOptions({
    required this.id,
    required this.points,
    this.color = const Color(0xFFFF0000),
    this.width = 3.0,
    this.dashed = false,
    this.visible = true,
  });
}

/// 多边形配置 (用于扇形绘制)
class LuopanPolygonOptions {
  final String id;
  final List<LuopanLatLng> points;
  final Color fillColor;
  final Color strokeColor;
  final double strokeWidth;
  final bool visible;

  const LuopanPolygonOptions({
    required this.id,
    required this.points,
    this.fillColor = const Color(0x33FF0000),
    this.strokeColor = const Color(0xFFFF0000),
    this.strokeWidth = 2.0,
    this.visible = true,
  });
}
