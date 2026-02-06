import 'dart:ui' show Color;

/// 连线颜色 (固定顺序, 最多 5 条)
class LineColors {
  static const List<Color> ordered = [
    Color(0xFFE53935), // 红
    Color(0xFF1E88E5), // 蓝
    Color(0xFF43A047), // 绿
    Color(0xFFFB8C00), // 橙
    Color(0xFF8E24AA), // 紫
  ];

  static Color getColor(int index) => ordered[index % ordered.length];
}

/// 罗盘应用配色
class LuopanColors {
  /// 连线颜色 (V0 单连线使用第一个颜色)
  static const Color connectionLine = Color(0xFFE53935); // 红色

  /// 罗盘主色调
  static const Color compassBrown = Color(0xFF8B4513);

  /// 原点 Marker 颜色
  static const Color originMarker = Color(0xFFD32F2F);

  /// 终点 Marker 颜色
  static const Color destMarker = Color(0xFF1976D2);
}
