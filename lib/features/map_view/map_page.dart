import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../map/amap/amap_widget_wrapper.dart';
import '../../map/interfaces/i_map_controller.dart';
import '../../core/coordinate_converter.dart';
import '../../map/models/lat_lng.dart';
import '../../shared/utils/permission_helper.dart';
import '../../data/repositories/point_repository.dart';
import '../../data/models/geo_point.dart';
import 'providers/map_state_provider.dart';
import 'providers/compass_provider.dart';
import 'widgets/crosshair_widget.dart';
import 'widgets/side_buttons.dart';
import 'widgets/compass_overlay.dart';
import 'widgets/add_point_dialog.dart';
import 'widgets/line_info_panel.dart';
import 'widgets/north_indicator.dart';
import 'widgets/select_origin_dialog.dart';
import 'widgets/select_destination_dialog.dart';
import 'widgets/point_list_dialog.dart';

/// 地图主页面 (V0)
class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key});

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  bool _locationPermissionGranted = false;
  bool _isInitialized = false;
  StreamSubscription? _polylineTapSub;

  @override
  void initState() {
    super.initState();
    _initPermissions();
  }

  Future<void> _initPermissions() async {
    final granted = await PermissionHelper.requestLocationPermission();
    if (mounted) {
      setState(() {
        _locationPermissionGranted = granted;
        _isInitialized = true;
      });

      // 监听连线点击事件
      if (granted) {
        _listenPolylineTap();
      }
    }
  }

  void _listenPolylineTap() {
    final mapListener = ref.read(mapListenerProvider);
    _polylineTapSub = mapListener.onPolylineTap.listen((lineId) {
      // 点击连线，显示信息面板
      ref.read(mapStateProvider.notifier).showLineInfoPanel();
    });
  }

  @override
  void dispose() {
    _polylineTapSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_locationPermissionGranted) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_off, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('需要定位权限才能使用罗盘功能'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initPermissions,
                child: const Text('授予权限'),
              ),
            ],
          ),
        ),
      );
    }

    final mapAdapter = ref.watch(mapAdapterProvider);
    final layerType = ref.watch(mapLayerTypeProvider);
    final isSatellite = layerType == MapLayerType.satellite;
    final mapState = ref.watch(mapStateProvider);

    // 罗盘位置: 只在有原点时显示，显示在原点处
    final compassHeading = ref.watch(compassHeadingProvider).value ?? 0.0;
    final currentLocationAsync = ref.watch(currentLocationProvider);
    final currentLocation = currentLocationAsync.value;
    final compassPosition = mapState.compassPosition; // 只使用原点位置，不使用 GPS

    return Scaffold(
      body: Stack(
        children: [
          // 底层: 高德地图
          AMapWidgetWrapper(
            mapAdapter: mapAdapter,
            initialZoom: 15.0,
          ),

          // 中层: 罗盘叠加层 (跟随地图旋转，始终指向地图北方)
          // 解锁模式: 罗盘固定在屏幕中央
          // 锁定模式: 罗盘作为地图 Marker 显示（在 AMapController 中处理）
          if (compassPosition != null && mapState.compassMode == CompassMode.unlocked)
            Center(
              child: CompassOverlay(
                size: 400,
                opacity: 1.0,
                bearing: mapState.mapBearing,
              ),
            ),

          // 中层: 屏幕中心十字准星 (默认隐藏，仅在POI搜索选点模式显示)
          if (mapState.showCrosshair) const CrosshairWidget(),

          // 左上角: 指北针 (红色指针始终指向地图北方)
          Positioned(
            top: 16,
            left: 16,
            child: NorthIndicator(
              size: 48,
              bearing: mapState.mapBearing,
            ),
          ),

          // 调试信息: 定位状态 (右上角)
          Positioned(
            top: 16,
            right: 80,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                currentLocationAsync.when(
                  data: (location) => location != null
                      ? 'GPS: ${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}'
                      : 'GPS: 等待定位...',
                  loading: () => 'GPS: 初始化中...',
                  error: (err, stack) => 'GPS: 错误 - $err',
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),

          // 右侧按键区
          MapSideButtons(
            isSatellite: isSatellite,
            isCompassLocked: mapState.compassMode == CompassMode.locked,
            onZoomIn: () {
              final currentZoom = mapAdapter.getZoom();
              mapAdapter.setZoom(currentZoom + 1);
            },
            onZoomOut: () {
              final currentZoom = mapAdapter.getZoom();
              mapAdapter.setZoom(currentZoom - 1);
            },
            onToggleLayer: () {
              final newType = isSatellite
                  ? MapLayerType.normal
                  : MapLayerType.satellite;
              ref.read(mapLayerTypeProvider.notifier).state = newType;
              mapAdapter.setMapType(newType);
            },
            onAddPoint: () {
              _showAddPointDialog();
            },
            onLocate: () {
              _locateToCurrentPosition();
            },
            onToggleCompassMode: () {
              ref.read(mapStateProvider.notifier).toggleCompassMode();
              final newMode = ref.read(mapStateProvider).compassMode;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    newMode == CompassMode.locked ? '罗盘已锁定' : '罗盘已解锁',
                  ),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            onSelectOrigin: () {
              _showSelectOriginDialog();
            },
            onSelectDestination: () {
              _showSelectDestinationDialog();
            },
            onShowPointList: () {
              _showPointListDialog();
            },
          ),

          // 底部: 连线信息面板
          if (mapState.showLineInfo && mapState.lineInfo != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: LineInfoPanel(
                info: mapState.lineInfo!,
                onClose: () {
                  ref.read(mapStateProvider.notifier).hideLineInfoPanel();
                },
              ),
            ),
        ],
      ),
    );
  }

  /// 显示加点对话框
  Future<void> _showAddPointDialog() async {
    final result = await showDialog<AddPointResult>(
      context: context,
      builder: (context) => const AddPointDialog(),
    );

    if (result == null) return;

    try {
      // 如果选择的案例与当前案例不同，先切换案例
      final currentCaseId = ref.read(mapStateProvider).currentCaseId;
      if (currentCaseId != result.caseId) {
        // TODO: 实现切换案例的功能
        // 暂时直接使用 PointRepository 添加到指定案例
        final pointRepo = ref.read(pointRepositoryProvider);
        final mapController = ref.read(mapControllerProvider);
        final gcj02Center = mapController.getCenter();
        final wgs84Pos = CoordinateConverter.gcj02ToWgs84(gcj02Center);

        await pointRepo.createPoint(
          caseId: result.caseId,
          name: result.name,
          latitude: wgs84Pos.latitude,
          longitude: wgs84Pos.longitude,
          role: result.role,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${result.name} 已添加到选中的案例')),
          );
        }
      } else {
        // 使用当前案例，调用 MapStateNotifier 的 addPoint
        final mapController = ref.read(mapControllerProvider);
        final gcj02Center = mapController.getCenter();
        final wgs84Pos = CoordinateConverter.gcj02ToWgs84(gcj02Center);

        await ref.read(mapStateProvider.notifier).addPoint(
              name: result.name,
              position: wgs84Pos,
              role: result.role,
            );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${result.name} 已添加')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('添加失败: $e')),
        );
      }
    }
  }

  /// 定位到当前位置
  void _locateToCurrentPosition() {
    final currentLocation = ref.read(currentLocationProvider).value;
    if (currentLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('正在获取位置...')),
      );
      return;
    }

    // 转换为 GCJ-02 坐标系
    final gcj02Pos = CoordinateConverter.wgs84ToGcj02(currentLocation);

    // 移动地图到当前位置，缩放级别设置为 17
    final mapController = ref.read(mapControllerProvider);
    mapController.moveTo(gcj02Pos, zoom: 17.0);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已定位到当前位置')),
      );
    }
  }

  /// 显示选择原点对话框
  Future<void> _showSelectOriginDialog() async {
    final selectedPointId = await showDialog<int>(
      context: context,
      builder: (context) => const SelectOriginDialog(),
    );

    if (selectedPointId == null) return;

    try {
      // 获取选中的点位
      final mapState = ref.read(mapStateProvider);

      // 找到选中点位在原点列表中的索引
      final originIndex = mapState.originPoints.indexWhere((p) => p.id == selectedPointId);
      if (originIndex == -1) return;

      // 选择该原点（会自动切换到锁定模式并移动地图）
      ref.read(mapStateProvider.notifier).selectOrigin(originIndex);

      // 移动地图到原点位置
      final selectedPoint = mapState.originPoints[originIndex];
      final gcj02Pos = CoordinateConverter.wgs84ToGcj02(
        LuopanLatLng(selectedPoint.latitude, selectedPoint.longitude),
      );
      final mapController = ref.read(mapControllerProvider);
      mapController.moveTo(gcj02Pos, zoom: 17.0);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已设置原点: ${selectedPoint.name}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('设置原点失败: $e')),
        );
      }
    }
  }

  /// 显示选择终点对话框
  Future<void> _showSelectDestinationDialog() async {
    final selectedPointId = await showDialog<int>(
      context: context,
      builder: (context) => const SelectDestinationDialog(),
    );

    if (selectedPointId == null) return;

    try {
      // 获取选中的点位
      final mapState = ref.read(mapStateProvider);

      // 在终点列表中查找
      final selectedPoint = mapState.destinationPoints.firstWhere(
        (p) => p.id == selectedPointId,
        orElse: () => throw Exception('未找到选中的终点'),
      );

      // 移动地图到终点位置
      final gcj02Pos = CoordinateConverter.wgs84ToGcj02(
        LuopanLatLng(selectedPoint.latitude, selectedPoint.longitude),
      );
      final mapController = ref.read(mapControllerProvider);
      mapController.moveTo(gcj02Pos, zoom: 17.0);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已移动到: ${selectedPoint.name}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('移动失败: $e')),
        );
      }
    }
  }

  /// 显示点位列表对话框
  Future<void> _showPointListDialog() async {
    final selectedPointId = await showDialog<int>(
      context: context,
      builder: (context) => const PointListDialog(),
    );

    if (selectedPointId == null) return;

    try {
      // 获取选中的点位
      final pointRepo = ref.read(pointRepositoryProvider);
      final mapState = ref.read(mapStateProvider);
      final currentCaseId = mapState.currentCaseId;

      if (currentCaseId == null) return;

      final points = await pointRepo.getPointsByCase(currentCaseId);
      final selectedPoint = points.firstWhere(
        (p) => p.id == selectedPointId,
        orElse: () => throw Exception('未找到选中的点位'),
      );

      // 移动地图到点位位置
      final gcj02Pos = CoordinateConverter.wgs84ToGcj02(
        LuopanLatLng(selectedPoint.latitude, selectedPoint.longitude),
      );
      final mapController = ref.read(mapControllerProvider);
      mapController.moveTo(gcj02Pos, zoom: 17.0);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已定位到: ${selectedPoint.name}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('定位失败: $e')),
        );
      }
    }
  }
}
