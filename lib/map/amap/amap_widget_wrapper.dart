import 'dart:async';
import 'package:flutter/material.dart';
import 'package:amap_map/amap_map.dart' as amap;
import 'package:x_amap_base/x_amap_base.dart' as amap_base;

import 'amap_controller.dart';

/// 高德地图 Widget 封装
/// 将 AMapWidget 的声明式 API 与 AMapControllerAdapter 桥接
class AMapWidgetWrapper extends StatefulWidget {
  final AMapControllerAdapter mapAdapter;
  final double initialLatitude;
  final double initialLongitude;
  final double initialZoom;

  const AMapWidgetWrapper({
    super.key,
    required this.mapAdapter,
    this.initialLatitude = 39.909187,
    this.initialLongitude = 116.397451,
    this.initialZoom = 15.0,
  });

  @override
  State<AMapWidgetWrapper> createState() => _AMapWidgetWrapperState();
}

class _AMapWidgetWrapperState extends State<AMapWidgetWrapper> {
  StreamSubscription? _overlaySubscription;

  @override
  void initState() {
    super.initState();
    // 监听覆盖物变化以触发重建
    _overlaySubscription = widget.mapAdapter.onOverlayChanged.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _overlaySubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return amap.AMapWidget(
      initialCameraPosition: amap.CameraPosition(
        target: amap_base.LatLng(
          widget.initialLatitude,
          widget.initialLongitude,
        ),
        zoom: widget.initialZoom,
      ),
      mapType: widget.mapAdapter.amapMapType,
      // 手势
      rotateGesturesEnabled: true,
      scrollGesturesEnabled: true,
      zoomGesturesEnabled: true,
      tiltGesturesEnabled: false,
      // 内置 UI 控件关闭 (我们自己实现)
      compassEnabled: false,
      scaleEnabled: true,
      // 覆盖物
      markers: widget.mapAdapter.markerSet,
      polylines: widget.mapAdapter.polylineSet,
      polygons: widget.mapAdapter.polygonSet,
      // 回调
      onMapCreated: (controller) {
        widget.mapAdapter.bindController(controller);
      },
      onCameraMove: widget.mapAdapter.onCameraMoveCallback,
      onCameraMoveEnd: widget.mapAdapter.onCameraMoveEndCallback,
      onTap: widget.mapAdapter.onTapCallback,
      onLongPress: widget.mapAdapter.onLongPressCallback,
    );
  }
}
