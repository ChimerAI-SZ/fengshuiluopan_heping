import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../map/amap/amap_widget_wrapper.dart';
import '../../map/interfaces/i_map_controller.dart';
import '../../core/coordinate_converter.dart';
import '../../shared/utils/permission_helper.dart';
import 'providers/map_state_provider.dart';
import 'providers/compass_provider.dart';
import 'widgets/crosshair_widget.dart';
import 'widgets/side_buttons.dart';
import 'widgets/compass_overlay.dart';
import 'widgets/add_point_dialog.dart';
import 'widgets/line_info_panel.dart';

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

    // 罗盘位置: 有原点用原点，无原点用 GPS
    final compassHeading = ref.watch(compassHeadingProvider).value ?? 0.0;
    final currentLocation = ref.watch(currentLocationProvider).value;
    final compassPosition = mapState.compassPosition ?? currentLocation;

    return Scaffold(
      body: Stack(
        children: [
          // 底层: 高德地图
          AMapWidgetWrapper(
            mapAdapter: mapAdapter,
            initialZoom: 15.0,
          ),

          // 中层: 罗盘叠加层 (固定在屏幕中心)
          if (compassPosition != null)
            Center(
              child: CompassOverlay(
                heading: compassHeading,
                size: 200,
                opacity: 0.85,
              ),
            ),

          // 中层: 屏幕中心十字准星
          const CrosshairWidget(),

          // 右侧按键区
          MapSideButtons(
            isSatellite: isSatellite,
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
      // 获取当前地图中心点 (屏幕十字准心位置)
      final mapController = ref.read(mapControllerProvider);
      final gcj02Center = mapController.getCenter();

      // 转换为 WGS-84 存储
      final wgs84Pos = CoordinateConverter.gcj02ToWgs84(gcj02Center);

      // 保存点位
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
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('添加失败: $e')),
        );
      }
    }
  }
}
