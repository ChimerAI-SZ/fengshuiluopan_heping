/// 五行数据模型
class WuXing {
  final String name;    // 五行名称
  final String symbol;  // 符号/颜色描述

  const WuXing({required this.name, required this.symbol});

  @override
  String toString() => name;
}

/// 五行常量
class WuXingConstants {
  static const wood  = WuXing(name: '木', symbol: '🟢');
  static const fire  = WuXing(name: '火', symbol: '🔴');
  static const earth = WuXing(name: '土', symbol: '🟡');
  static const metal = WuXing(name: '金', symbol: '⚪');
  static const water = WuXing(name: '水', symbol: '🔵');

  static WuXing fromName(String name) {
    switch (name) {
      case '木': return wood;
      case '火': return fire;
      case '土': return earth;
      case '金': return metal;
      case '水': return water;
      default: throw ArgumentError('Unknown WuXing: $name');
    }
  }
}
