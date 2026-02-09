import 'dart:async';
import 'dart:ui' show Offset;

import 'package:amap_map/amap_map.dart' as amap;
import 'package:x_amap_base/x_amap_base.dart' as amap_base;
import 'package:flutter/widgets.dart' show EdgeInsets;

import '../interfaces/i_map_controller.dart';
import '../interfaces/i_map_listener.dart';
import '../models/lat_lng.dart';
import '../models/marker_options.dart';
import '../models/polyline_options.dart';

/// 高德地图控制器实现
/// 业务层通过 IMapController / IMapListener 接口调用，禁止直接使用此类
class AMapControllerAdapter implements IMapController, IMapListener {
  amap.AMapController? _controller;

  // 当前状态
  double _currentZoom = 15.0;
  LuopanLatLng _currentCenter = const LuopanLatLng(39.909187, 116.397451);
  double _currentBearing = 0.0; // 当前地图旋转角度
  MapLayerType _mapType = MapLayerType.normal;

  // 覆盖物缓存 (声明式渲染: AMapWidget 需要完整的 Set)
  final Map<String, amap.Marker> _markers = {};
  final Map<String, amap.Polyline> _polylines = {};
  final Map<String, amap.Polygon> _polygons = {};

  // 事件流控制器
  final _cameraMoveController = StreamController<LuopanCameraPosition>.broadcast();
  final _cameraIdleController = StreamController<LuopanCameraPosition>.broadcast();
  final _tapController = StreamController<LuopanLatLng>.broadcast();
  final _longPressController = StreamController<LuopanLatLng>.broadcast();
  final _markerTapController = StreamController<String>.broadcast();
  final _polylineTapController = StreamController<String>.broadcast();

  // 覆盖物变化通知 (供 Widget 层监听以触发 setState)
  final _overlayChangeController = StreamController<void>.broadcast();
  Stream<void> get onOverlayChanged => _overlayChangeController.stream;

  /// 获取当前所有 Marker 集合 (供 AMapWidget 使用)
  Set<amap.Marker> get markerSet => _markers.values.toSet();

  /// 获取当前所有 Polyline 集合
  Set<amap.Polyline> get polylineSet => _polylines.values.toSet();

  /// 获取当前所有 Polygon 集合
  Set<amap.Polygon> get polygonSet => _polygons.values.toSet();

  /// 当前地图类型 (供 AMapWidget 使用)
  amap.MapType get amapMapType {
    switch (_mapType) {
      case MapLayerType.satellite:
        return amap.MapType.satellite;
      case MapLayerType.normal:
        return amap.MapType.normal;
    }
  }

  /// 绑定原生控制器 (在 AMapWidget.onMapCreated 中调用)
  void bindController(amap.AMapController controller) {
    _controller = controller;
  }

  // --- 事件回调 (由 AMapWidget 回调参数调用) ---

  void onCameraMoveCallback(amap.CameraPosition position) {
    _currentCenter = LuopanLatLng(
      position.target.latitude,
      position.target.longitude,
    );
    _currentZoom = position.zoom;
    _currentBearing = position.bearing; // 获取地图旋转角度
    _cameraMoveController.add(LuopanCameraPosition(
      target: _currentCenter,
      zoom: _currentZoom,
      bearing: _currentBearing,
    ));
  }

  void onCameraMoveEndCallback(amap.CameraPosition position) {
    _currentCenter = LuopanLatLng(
      position.target.latitude,
      position.target.longitude,
    );
    _currentZoom = position.zoom;
    _currentBearing = position.bearing; // 获取地图旋转角度
    _cameraIdleController.add(LuopanCameraPosition(
      target: _currentCenter,
      zoom: _currentZoom,
      bearing: _currentBearing,
    ));
  }

  void onTapCallback(amap_base.LatLng latLng) {
    _tapController.add(LuopanLatLng(latLng.latitude, latLng.longitude));
  }

  void onLongPressCallback(amap_base.LatLng latLng) {
    _longPressController.add(LuopanLatLng(latLng.latitude, latLng.longitude));
  }

  // --- IMapController 实现 ---

  @override
  Future<void> moveTo(LuopanLatLng position, {double? zoom, bool animate = true}) async {
    final target = amap_base.LatLng(position.latitude, position.longitude);
    final update = zoom != null
        ? amap.CameraUpdate.newLatLngZoom(target, zoom)
        : amap.CameraUpdate.newLatLng(target);
    await _controller?.moveCamera(update, animated: animate);
  }

  @override
  Future<void> fitBounds(LuopanLatLngBounds bounds, {EdgeInsets padding = const EdgeInsets.all(60)}) async {
    final amapBounds = amap_base.LatLngBounds(
      southwest: amap_base.LatLng(bounds.southwest.latitude, bounds.southwest.longitude),
      northeast: amap_base.LatLng(bounds.northeast.latitude, bounds.northeast.longitude),
    );
    await _controller?.moveCamera(
      amap.CameraUpdate.newLatLngBounds(amapBounds, padding.left),
      animated: true,
    );
  }

  @override
  Future<void> setZoom(double zoom) async {
    await _controller?.moveCamera(amap.CameraUpdate.zoomTo(zoom));
  }

  @override
  double getZoom() => _currentZoom;

  @override
  LuopanLatLng getCenter() => _currentCenter;

  @override
  LuopanLatLngBounds getVisibleBounds() {
    // 简化实现: 基于中心点和缩放级别估算
    // 更精确的实现需要通过 platform channel 获取
    final latDelta = 180.0 / (1 << _currentZoom.toInt());
    final lngDelta = 360.0 / (1 << _currentZoom.toInt());
    return LuopanLatLngBounds(
      southwest: LuopanLatLng(
        _currentCenter.latitude - latDelta / 2,
        _currentCenter.longitude - lngDelta / 2,
      ),
      northeast: LuopanLatLng(
        _currentCenter.latitude + latDelta / 2,
        _currentCenter.longitude + lngDelta / 2,
      ),
    );
  }

  @override
  void addMarker(LuopanMarkerOptions options) {
    final marker = amap.Marker(
      position: amap_base.LatLng(options.position.latitude, options.position.longitude),
      anchor: Offset(options.anchorU, options.anchorV),
      draggable: options.draggable,
      visible: options.visible,
      infoWindow: amap.InfoWindow(
        title: options.title,
        snippet: options.snippet,
      ),
      onTap: (id) => _markerTapController.add(options.id),
    );
    _markers[options.id] = marker;
    _overlayChangeController.add(null);
  }

  @override
  void removeMarker(String markerId) {
    _markers.remove(markerId);
    _overlayChangeController.add(null);
  }

  @override
  void updateMarkerPosition(String markerId, LuopanLatLng position) {
    final existing = _markers[markerId];
    if (existing != null) {
      _markers[markerId] = existing.copyWith(
        positionParam: amap_base.LatLng(position.latitude, position.longitude),
      );
      _overlayChangeController.add(null);
    }
  }

  @override
  void addPolyline(LuopanPolylineOptions options) {
    final polyline = amap.Polyline(
      points: options.points
          .map((p) => amap_base.LatLng(p.latitude, p.longitude))
          .toList(),
      color: options.color,
      width: options.width,
      dashLineType: options.dashed
          ? amap.DashLineType.square
          : amap.DashLineType.none,
      visible: options.visible,
      onTap: (id) => _polylineTapController.add(options.id),
    );
    _polylines[options.id] = polyline;
    _overlayChangeController.add(null);
  }

  @override
  void removePolyline(String lineId) {
    _polylines.remove(lineId);
    _overlayChangeController.add(null);
  }

  @override
  void addPolygon(LuopanPolygonOptions options) {
    final polygon = amap.Polygon(
      points: options.points
          .map((p) => amap_base.LatLng(p.latitude, p.longitude))
          .toList(),
      fillColor: options.fillColor,
      strokeColor: options.strokeColor,
      strokeWidth: options.strokeWidth,
      visible: options.visible,
    );
    _polygons[options.id] = polygon;
    _overlayChangeController.add(null);
  }

  @override
  void removePolygon(String polygonId) {
    _polygons.remove(polygonId);
    _overlayChangeController.add(null);
  }

  @override
  void clearAll() {
    _markers.clear();
    _polylines.clear();
    _polygons.clear();
    _overlayChangeController.add(null);
  }

  @override
  void setMapType(MapLayerType type) {
    _mapType = type;
    _overlayChangeController.add(null);
  }

  @override
  MapLayerType getMapType() => _mapType;

  // --- IMapListener 实现 ---

  @override
  Stream<LuopanCameraPosition> get onCameraMove => _cameraMoveController.stream;

  @override
  Stream<LuopanCameraPosition> get onCameraIdle => _cameraIdleController.stream;

  @override
  Stream<LuopanLatLng> get onTap => _tapController.stream;

  @override
  Stream<LuopanLatLng> get onLongPress => _longPressController.stream;

  @override
  Stream<String> get onMarkerTap => _markerTapController.stream;

  @override
  Stream<String> get onPolylineTap => _polylineTapController.stream;

  /// 释放资源
  void dispose() {
    _cameraMoveController.close();
    _cameraIdleController.close();
    _tapController.close();
    _longPressController.close();
    _markerTapController.close();
    _polylineTapController.close();
    _overlayChangeController.close();
  }
}
