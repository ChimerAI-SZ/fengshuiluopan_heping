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

  // 设置 Android 和 iOS 的 API Key
  amap_loc.AMapFlutterLocation.setApiKey(
    'f848f33e16d972fe1dc791c7dafd291f', // Android Key
    'f848f33e16d972fe1dc791c7dafd291f', // iOS Key
  );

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

/// 罗盘模式
enum CompassMode {
  locked,   // 锁定模式: 罗盘固定在地图上的某个位置
  unlocked, // 解锁模式: 罗盘固定在屏幕中央
}

/// 地图状态 (V1: 多原点-多终点)
class MapState {
  final int? currentCaseId;
  final List<GeoPoint> originPoints;      // 原点列表 (最多2个)
  final List<GeoPoint> destinationPoints; // 终点列表 (最多5个)
  final bool showLineInfo;                // 是否显示连线信息面板
  final int? selectedOriginIndex;         // 当前选中的原点索引 (用于罗盘显示)
  final CompassMode compassMode;          // 罗盘模式
  final bool showCrosshair;               // 是否显示十字准星 (默认隐藏，仅在POI搜索选点模式显示)
  final double mapBearing;                // 地图旋转角度 (0-360度，0度为正北)

  const MapState({
    this.currentCaseId,
    this.originPoints = const [],
    this.destinationPoints = const [],
    this.showLineInfo = false,
    this.selectedOriginIndex,
    this.compassMode = CompassMode.unlocked, // 默认解锁模式
    this.showCrosshair = false,              // 默认隐藏十字准星
    this.mapBearing = 0.0,                   // 默认地图朝北
  });

  MapState copyWith({
    int? currentCaseId,
    List<GeoPoint>? originPoints,
    List<GeoPoint>? destinationPoints,
    bool? showLineInfo,
    int? selectedOriginIndex,
    CompassMode? compassMode,
    bool? showCrosshair,
    double? mapBearing,
  }) {
    return MapState(
      currentCaseId: currentCaseId ?? this.currentCaseId,
      originPoints: originPoints ?? this.originPoints,
      destinationPoints: destinationPoints ?? this.destinationPoints,
      showLineInfo: showLineInfo ?? this.showLineInfo,
      selectedOriginIndex: selectedOriginIndex ?? this.selectedOriginIndex,
      compassMode: compassMode ?? this.compassMode,
      showCrosshair: showCrosshair ?? this.showCrosshair,
      mapBearing: mapBearing ?? this.mapBearing,
    );
  }

  /// 是否存在连线 (有原点且有终点)
  bool get hasLine => originPoints.isNotEmpty && destinationPoints.isNotEmpty;

  /// 罗盘应该显示的位置 (WGS-84)
  /// 有选中原点时返回该原点坐标，否则返回第一个原点，都没有则返回 null (需要跟随 GPS)
  LuopanLatLng? get compassPosition {
    if (originPoints.isEmpty) return null;

    final index = selectedOriginIndex ?? 0;
    if (index >= 0 && index < originPoints.length) {
      final origin = originPoints[index];
      return LuopanLatLng(origin.latitude, origin.longitude);
    }
    return null;
  }

  /// 获取所有连线信息列表
  List<LineInfo> get lineInfoList {
    if (!hasLine) return [];

    final lines = <LineInfo>[];
    for (final origin in originPoints) {
      for (final dest in destinationPoints) {
        lines.add(LineInfo(
          originName: origin.name,
          originPos: LuopanLatLng(origin.latitude, origin.longitude),
          destName: dest.name,
          destPos: LuopanLatLng(dest.latitude, dest.longitude),
        ));
      }
    }
    return lines;
  }

  /// V0 兼容: 获取第一条连线信息
  LineInfo? get lineInfo {
    final lines = lineInfoList;
    return lines.isEmpty ? null : lines.first;
  }

  /// V0 兼容: 获取第一个原点
  GeoPoint? get originPoint => originPoints.isEmpty ? null : originPoints.first;

  /// V0 兼容: 获取第一个终点
  GeoPoint? get destinationPoint => destinationPoints.isEmpty ? null : destinationPoints.first;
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
  StreamSubscription? _cameraSubscription;

  MapStateNotifier(this._mapController) : super(const MapState()) {
    _init();
    _listenToCameraChanges();
  }

  /// 监听地图相机变化（包括旋转）
  void _listenToCameraChanges() {
    _cameraSubscription = (_mapController as IMapListener).onCameraMove.listen((position) {
      // 更新地图旋转角度
      if (state.mapBearing != position.bearing) {
        state = state.copyWith(mapBearing: position.bearing);
      }
    });
  }

  @override
  void dispose() {
    _cameraSubscription?.cancel();
    super.dispose();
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
    final origins = <GeoPoint>[];
    final destinations = <GeoPoint>[];

    for (final p in points) {
      if (p.role == GeoPoint.roleOrigin) {
        origins.add(p);
      } else {
        destinations.add(p);
      }
    }

    state = state.copyWith(
      originPoints: origins,
      destinationPoints: destinations,
    );

    // 更新地图显示
    await _updateMapOverlays();
  }

  /// 添加点位 (V1: 最多2个原点，5个终点)
  Future<void> addPoint({
    required String name,
    required LuopanLatLng position, // WGS-84 坐标
    required int role,
  }) async {
    if (state.currentCaseId == null) return;

    // V1 限制: 最多2个原点，5个终点
    if (role == GeoPoint.roleOrigin && state.originPoints.length >= 2) {
      throw Exception('最多只能添加2个原点');
    }
    if (role == GeoPoint.roleDestination && state.destinationPoints.length >= 5) {
      throw Exception('最多只能添加5个终点');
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

    // 视图调整逻辑
    if (role == GeoPoint.roleOrigin) {
      // 新建原点: 移至原点位置，罗盘出现在原点处
      final gcj02Pos = CoordinateConverter.wgs84ToGcj02(position);
      await _mapController.moveTo(gcj02Pos, zoom: 17.0);
    } else if (role == GeoPoint.roleDestination && state.originPoints.isNotEmpty) {
      // 新建终点且有原点: 产生连线，罗盘出现在原点处，视角移回原点
      final firstOrigin = state.originPoints.first;
      final gcj02Origin = CoordinateConverter.wgs84ToGcj02(
        LuopanLatLng(firstOrigin.latitude, firstOrigin.longitude),
      );
      await _mapController.moveTo(gcj02Origin, zoom: 17.0);
    }
    // 新建终点但无原点: 存储终点，地图显示无变化（不做任何视图调整）
  }

  /// Fit Bounds 使所有原点和终点同时可见
  Future<void> _fitBoundsForAllLines() async {
    if (!state.hasLine) return;

    final allPoints = [...state.originPoints, ...state.destinationPoints];
    if (allPoints.isEmpty) return;

    // 转换为 GCJ-02 并计算边界
    double minLat = double.infinity;
    double maxLat = -double.infinity;
    double minLng = double.infinity;
    double maxLng = -double.infinity;

    for (final point in allPoints) {
      final gcj02 = CoordinateConverter.wgs84ToGcj02(
        LuopanLatLng(point.latitude, point.longitude),
      );
      minLat = minLat < gcj02.latitude ? minLat : gcj02.latitude;
      maxLat = maxLat > gcj02.latitude ? maxLat : gcj02.latitude;
      minLng = minLng < gcj02.longitude ? minLng : gcj02.longitude;
      maxLng = maxLng > gcj02.longitude ? maxLng : gcj02.longitude;
    }

    final bounds = LuopanLatLngBounds(
      southwest: LuopanLatLng(minLat, minLng),
      northeast: LuopanLatLng(maxLat, maxLng),
    );

    await _mapController.fitBounds(
      bounds,
      padding: const EdgeInsets.all(80),
    );
  }

  /// 更新地图覆盖物 (Marker + Polyline)
  Future<void> _updateMapOverlays() async {
    _mapController.clearAll();

    // 添加所有原点 Marker
    for (int i = 0; i < state.originPoints.length; i++) {
      final origin = state.originPoints[i];
      final gcj02Pos = CoordinateConverter.wgs84ToGcj02(
        LuopanLatLng(origin.latitude, origin.longitude),
      );
      _mapController.addMarker(LuopanMarkerOptions(
        id: 'origin_${origin.id}',
        position: gcj02Pos,
        title: origin.name,
        snippet: '原点 ${i + 1}',
      ));
    }

    // 添加所有终点 Marker
    for (int i = 0; i < state.destinationPoints.length; i++) {
      final dest = state.destinationPoints[i];
      final gcj02Pos = CoordinateConverter.wgs84ToGcj02(
        LuopanLatLng(dest.latitude, dest.longitude),
      );
      _mapController.addMarker(LuopanMarkerOptions(
        id: 'dest_${dest.id}',
        position: gcj02Pos,
        title: dest.name,
        snippet: '终点 ${i + 1}',
      ));
    }

    // 添加所有连线 (每个原点到每个终点)
    if (state.hasLine) {
      // 定义连线颜色列表 (最多10条线: 2原点 × 5终点)
      final lineColors = [
        LuopanColors.connectionLine,      // 默认颜色
        const Color(0xFFFF6B6B),          // 红色
        const Color(0xFF4ECDC4),          // 青色
        const Color(0xFFFFE66D),          // 黄色
        const Color(0xFF95E1D3),          // 薄荷绿
        const Color(0xFFF38181),          // 粉红
        const Color(0xFFAA96DA),          // 紫色
        const Color(0xFFFCBF49),          // 橙色
        const Color(0xFF06FFA5),          // 荧光绿
        const Color(0xFF118AB2),          // 蓝色
      ];

      int lineIndex = 0;
      for (final origin in state.originPoints) {
        for (final dest in state.destinationPoints) {
          final gcj02Origin = CoordinateConverter.wgs84ToGcj02(
            LuopanLatLng(origin.latitude, origin.longitude),
          );
          final gcj02Dest = CoordinateConverter.wgs84ToGcj02(
            LuopanLatLng(dest.latitude, dest.longitude),
          );

          _mapController.addPolyline(LuopanPolylineOptions(
            id: 'line_${origin.id}_${dest.id}',
            points: [gcj02Origin, gcj02Dest],
            color: lineColors[lineIndex % lineColors.length],
            width: 3.0,
          ));
          lineIndex++;
        }
      }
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

  /// 选择原点 (用于罗盘显示)
  void selectOrigin(int index) {
    if (index >= 0 && index < state.originPoints.length) {
      state = state.copyWith(selectedOriginIndex: index);
    }
  }

  /// 切换到下一个原点
  void switchToNextOrigin() {
    if (state.originPoints.isEmpty) return;

    final currentIndex = state.selectedOriginIndex ?? 0;
    final nextIndex = (currentIndex + 1) % state.originPoints.length;
    selectOrigin(nextIndex);
  }

  /// 切换罗盘模式
  void toggleCompassMode() {
    final newMode = state.compassMode == CompassMode.locked
        ? CompassMode.unlocked
        : CompassMode.locked;
    state = state.copyWith(compassMode: newMode);
  }
}
