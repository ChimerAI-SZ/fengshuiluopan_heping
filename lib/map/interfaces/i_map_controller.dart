import 'package:flutter/widgets.dart' show EdgeInsets;
import '../models/lat_lng.dart';
import '../models/marker_options.dart';
import '../models/polyline_options.dart';

/// 地图控制器接口
/// 所有业务代码只调用此接口，禁止直接依赖特定地图 SDK
abstract class IMapController {
  /// 移动地图到指定位置
  Future<void> moveTo(LuopanLatLng position, {double? zoom, bool animate = true});

  /// 自适应缩放使所有点可见
  Future<void> fitBounds(LuopanLatLngBounds bounds, {EdgeInsets padding});

  /// 设置缩放级别
  Future<void> setZoom(double zoom);

  /// 获取当前缩放级别
  double getZoom();

  /// 获取当前地图中心点
  LuopanLatLng getCenter();

  /// 获取当前地图可视区域
  LuopanLatLngBounds getVisibleBounds();

  // --- Overlay 管理 ---

  /// 添加 Marker
  void addMarker(LuopanMarkerOptions options);

  /// 移除 Marker
  void removeMarker(String markerId);

  /// 更新 Marker 位置
  void updateMarkerPosition(String markerId, LuopanLatLng position);

  /// 添加折线
  void addPolyline(LuopanPolylineOptions options);

  /// 移除折线
  void removePolyline(String lineId);

  /// 添加多边形 (用于扇形区域)
  void addPolygon(LuopanPolygonOptions options);

  /// 移除多边形
  void removePolygon(String polygonId);

  /// 清除所有覆盖物
  void clearAll();

  // --- 图层控制 ---

  /// 切换地图类型 (矢量/卫星)
  void setMapType(MapLayerType type);

  /// 获取当前地图类型
  MapLayerType getMapType();
}

/// 地图图层类型
enum MapLayerType {
  /// 矢量地图 (标准)
  normal,
  /// 卫星地图
  satellite,
}
