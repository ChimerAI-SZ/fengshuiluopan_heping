import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amap_flutter_location/amap_flutter_location.dart' as amap_loc;

import '../../../map/amap/amap_controller.dart';
import '../../../map/amap/amap_poi_service.dart';
import '../../../map/interfaces/i_map_controller.dart';
import '../../../map/interfaces/i_map_listener.dart';
import '../../../map/interfaces/i_poi_search_service.dart';
import '../../../map/models/lat_lng.dart';
import '../../../map/models/marker_options.dart';
import '../../../map/models/polyline_options.dart';
import '../../../core/coordinate_converter.dart';
import '../../../data/repositories/case_repository.dart';
import '../../../data/repositories/point_repository.dart';
import '../../../data/models/geo_point.dart';
import '../../../shared/constants/colors.dart';
import '../widgets/line_info_panel.dart';

/// 地图控制器适配器 Provider (单例)
final mapAdapterProvider = Provider<AMapControllerAdapter>((ref) {
  final adapter = AMapControllerAdapter();
  ref.onDispose(() => adapter.dispose());
  return adapter;
});

/// 地图控制器接口 Provider
final mapControllerProvider = Provider<IMapController>((ref) {
  return ref.watch(mapAdapterProvider);
});

/// 地图事件监听接口 Provider
final mapListenerProvider = Provider<IMapListener>((ref) {
  return ref.watch(mapAdapterProvider);
});

/// POI 搜索服务 Provider
final poiSearchProvider = Provider<IPoiSearchService>((ref) {
  return AMapPoiService();
});

/// 当前地图图层类型
final mapLayerTypeProvider = StateProvider<MapLayerType>((ref) {
  return MapLayerType.normal;
});

/// 当前 GPS 位置 Provider
final currentLocationProvider = StreamProvider<LuopanLatLng?>((ref) async* {
  final locationPlugin = amap_loc.AMapFlutterLocation();

  // 配置隐私合规 (静态方法)
  amap_loc.AMapFlutterLocation.updatePrivacyAgree(true);
  amap_loc.AMapFlutterLocation.updatePrivacyShow(true, true);

  // 启动定位 (使用默认配置)
  locationPlugin.startLocation();

  // 监听位置变化
  await for (final event in locationPlugin.onLocationChanged()) {
    if (event['latitude'] != null && event['longitude'] != null) {
      yield LuopanLatLng(
        event['latitude'] as double,
        event['longitude'] as double,
      );
    }
  }
});

/// 地图状态 (V0: 单原点-单终点)
class MapState {
  final int? currentCaseId;
  final GeoPoint? originPoint;      // 当前原点 (最多1个)
  final GeoPoint? destinationPoint;  // 当前终点 (最多1个)
  final bool showLineInfo;           // 是否显示连线信息面板

  const MapState({
    this.currentCaseId,
    this.originPoint,
    this.destinationPoint,
    this.showLineInfo = false,
  });

  MapState copyWith({
    int? currentCaseId,
    GeoPoint? originPoint,
    GeoPoint? destinationPoint,
    bool? showLineInfo,
  }) {
    return MapState(
      currentCaseId: currentCaseId ?? this.currentCaseId,
      originPoint: originPoint ?? this.originPoint,
      destinationPoint: destinationPoint ?? this.destinationPoint,
      showLineInfo: showLineInfo ?? this.showLineInfo,
    );
  }

  /// 是否存在连线 (有原点且有终点)
  bool get hasLine => originPoint != null && destinationPoint != null;

  /// 罗盘应该显示的位置 (WGS-84)
  /// 有原点时返回原点坐标，否则返回 null (需要跟随 GPS)
  LuopanLatLng? get compassPosition {
    if (originPoint != null) {
      return LuopanLatLng(originPoint!.latitude, originPoint!.longitude);
    }
    return null;
  }

  /// 获取连线信息
  LineInfo? get lineInfo {
    if (!hasLine) return null;
    return LineInfo(
      originName: originPoint!.name,
      originPos: LuopanLatLng(originPoint!.latitude, originPoint!.longitude),
      destName: destinationPoint!.name,
      destPos: LuopanLatLng(destinationPoint!.latitude, destinationPoint!.longitude),
    );
  }
}

/// 地图状态管理 Provider
final mapStateProvider = StateNotifierProvider<MapStateNotifier, MapState>((ref) {
  return MapStateNotifier(
    ref.read(mapControllerProvider),
  );
});

/// 地图状态管理器
class MapStateNotifier extends StateNotifier<MapState> {
  final IMapController _mapController;
  final _caseRepo = CaseRepository();
  final _pointRepo = PointRepository();

  MapStateNotifier(this._mapController) : super(const MapState()) {
    _init();
  }

  Future<void> _init() async {
    // V0: 创建默认案例 (如果不存在)
    final cases = await _caseRepo.getAllCases();
    int caseId;
    if (cases.isEmpty) {
      caseId = await _caseRepo.createCase(title: '默认案例');
    } else {
      caseId = cases.first.id;
    }
    state = state.copyWith(currentCaseId: caseId);
    await _loadPoints();
  }

  /// 加载当前案例的点位
  Future<void> _loadPoints() async {
    if (state.currentCaseId == null) return;

    final points = await _pointRepo.getPointsByCase(state.currentCaseId!);
    GeoPoint? origin;
    GeoPoint? dest;

    for (final p in points) {
      if (p.role == GeoPoint.roleOrigin) {
        origin = p;
      } else {
        dest = p;
      }
    }

    state = state.copyWith(
      originPoint: origin,
      destinationPoint: dest,
    );

    // 更新地图显示
    await _updateMapOverlays();
  }

  /// 添加点位 (V0: 单原点-单终点)
  Future<void> addPoint({
    required String name,
    required LuopanLatLng position, // WGS-84 坐标
    required int role,
  }) async {
    if (state.currentCaseId == null) return;

    // V0 限制: 单原点-单终点
    if (role == GeoPoint.roleOrigin && state.originPoint != null) {
      throw Exception('V0 版本只支持单原点，请先删除现有原点');
    }
    if (role == GeoPoint.roleDestination && state.destinationPoint != null) {
      throw Exception('V0 版本只支持单终点，请先删除现有终点');
    }

    // 保存到数据库 (存储 WGS-84 坐标)
    await _pointRepo.createPoint(
      caseId: state.currentCaseId!,
      name: name,
      latitude: position.latitude,
      longitude: position.longitude,
      role: role,
    );

    // 重新加载点位
    await _loadPoints();

    // 视图调整逻辑 (根据文档 Q1, Q2)
    if (role == GeoPoint.roleOrigin) {
      // 新建原点: 移至原点位置 (不是 fitBounds)
      final gcj02Pos = CoordinateConverter.wgs84ToGcj02(position);
      await _mapController.moveTo(gcj02Pos, zoom: 17.0);
    } else if (role == GeoPoint.roleDestination && state.originPoint != null) {
      // 新建终点且有原点: Fit Bounds
      await _fitBoundsForLine();
    }
  }

  /// Fit Bounds 使原点和终点同时可见
  Future<void> _fitBoundsForLine() async {
    if (!state.hasLine) return;

    final origin = state.originPoint!;
    final dest = state.destinationPoint!;

    // 转换为 GCJ-02
    final gcj02Origin = CoordinateConverter.wgs84ToGcj02(
      LuopanLatLng(origin.latitude, origin.longitude),
    );
    final gcj02Dest = CoordinateConverter.wgs84ToGcj02(
      LuopanLatLng(dest.latitude, dest.longitude),
    );

    final bounds = LuopanLatLngBounds(
      southwest: LuopanLatLng(
        gcj02Origin.latitude < gcj02Dest.latitude ? gcj02Origin.latitude : gcj02Dest.latitude,
        gcj02Origin.longitude < gcj02Dest.longitude ? gcj02Origin.longitude : gcj02Dest.longitude,
      ),
      northeast: LuopanLatLng(
        gcj02Origin.latitude > gcj02Dest.latitude ? gcj02Origin.latitude : gcj02Dest.latitude,
        gcj02Origin.longitude > gcj02Dest.longitude ? gcj02Origin.longitude : gcj02Dest.longitude,
      ),
    );

    await _mapController.fitBounds(
      bounds,
      padding: const EdgeInsets.all(80),
    );
  }

  /// 更新地图覆盖物 (Marker + Polyline)
  Future<void> _updateMapOverlays() async {
    _mapController.clearAll();

    // 添加原点 Marker
    if (state.originPoint != null) {
      final origin = state.originPoint!;
      final gcj02Pos = CoordinateConverter.wgs84ToGcj02(
        LuopanLatLng(origin.latitude, origin.longitude),
      );
      _mapController.addMarker(LuopanMarkerOptions(
        id: 'origin_${origin.id}',
        position: gcj02Pos,
        title: origin.name,
        snippet: '原点',
      ));
    }

    // 添加终点 Marker
    if (state.destinationPoint != null) {
      final dest = state.destinationPoint!;
      final gcj02Pos = CoordinateConverter.wgs84ToGcj02(
        LuopanLatLng(dest.latitude, dest.longitude),
      );
      _mapController.addMarker(LuopanMarkerOptions(
        id: 'dest_${dest.id}',
        position: gcj02Pos,
        title: dest.name,
        snippet: '终点',
      ));
    }

    // 添加连线
    if (state.hasLine) {
      final origin = state.originPoint!;
      final dest = state.destinationPoint!;
      final gcj02Origin = CoordinateConverter.wgs84ToGcj02(
        LuopanLatLng(origin.latitude, origin.longitude),
      );
      final gcj02Dest = CoordinateConverter.wgs84ToGcj02(
        LuopanLatLng(dest.latitude, dest.longitude),
      );

      _mapController.addPolyline(LuopanPolylineOptions(
        id: 'line_${origin.id}_${dest.id}',
        points: [gcj02Origin, gcj02Dest],
        color: LuopanColors.connectionLine,
        width: 3.0,
      ));
    }
  }

  /// 点击连线，显示信息面板
  void showLineInfoPanel() {
    if (state.hasLine) {
      state = state.copyWith(showLineInfo: true);
    }
  }

  /// 关闭信息面板
  void hideLineInfoPanel() {
    state = state.copyWith(showLineInfo: false);
  }

  /// 删除点位
  Future<void> deletePoint(int pointId) async {
    await _pointRepo.deletePoint(pointId);
    await _loadPoints();
  }
}
