import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io' show Platform;

import 'features/map_view/map_page.dart';
import 'features/map_view_linux/map_page_linux.dart';

class LuopanApp extends StatelessWidget {
  const LuopanApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 根据平台选择不同的首页
    Widget homePage;
    if (kIsWeb) {
      homePage = const MapPageLinux(); // Web 使用模拟版
    } else if (Platform.isLinux) {
      homePage = const MapPageLinux(); // Linux 使用模拟版
    } else {
      homePage = const MapPage(); // Android/iOS 使用真实版
    }

    return ProviderScope(
      child: MaterialApp(
        title: '罗盘',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF8B4513), // 棕色系, 风水主题
          useMaterial3: true,
        ),
        home: homePage,
      ),
    );
  }
}
