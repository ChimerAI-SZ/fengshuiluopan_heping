/// 24山方位数据模型
class Mountain {
  final int index;        // 0-23
  final String name;      // 山名 (壬、子、癸...)
  final double startDeg;  // 起始角度
  final double endDeg;    // 结束角度
  final String trigram;   // 八卦
  final String wuXing;    // 五行

  const Mountain({
    required this.index,
    required this.name,
    required this.startDeg,
    required this.endDeg,
    required this.trigram,
    required this.wuXing,
  });

  /// 中心角度
  double get centerDeg {
    if (startDeg > endDeg) {
      // 跨越 0° 的情况 (如 子山: 352.5-7.5)
      return (startDeg + endDeg + 360) / 2 % 360;
    }
    return (startDeg + endDeg) / 2;
  }

  /// 判断角度是否属于此山
  bool contains(double degree) {
    final d = degree % 360;
    if (startDeg > endDeg) {
      // 跨越 0° (如 子山: 352.5-7.5)
      return d >= startDeg || d < endDeg;
    }
    return d >= startDeg && d < endDeg;
  }

  @override
  String toString() => '$name山 ($trigram $wuXing)';
}

/// 24山完整数据表
const List<Mountain> mountains24 = [
  Mountain(index: 0,  name: '壬', startDeg: 337.5, endDeg: 352.5, trigram: '坎', wuXing: '水'),
  Mountain(index: 1,  name: '子', startDeg: 352.5, endDeg: 7.5,   trigram: '坎', wuXing: '水'),
  Mountain(index: 2,  name: '癸', startDeg: 7.5,   endDeg: 22.5,  trigram: '坎', wuXing: '水'),
  Mountain(index: 3,  name: '丑', startDeg: 22.5,  endDeg: 37.5,  trigram: '艮', wuXing: '土'),
  Mountain(index: 4,  name: '艮', startDeg: 37.5,  endDeg: 52.5,  trigram: '艮', wuXing: '土'),
  Mountain(index: 5,  name: '寅', startDeg: 52.5,  endDeg: 67.5,  trigram: '艮', wuXing: '木'),
  Mountain(index: 6,  name: '甲', startDeg: 67.5,  endDeg: 82.5,  trigram: '震', wuXing: '木'),
  Mountain(index: 7,  name: '卯', startDeg: 82.5,  endDeg: 97.5,  trigram: '震', wuXing: '木'),
  Mountain(index: 8,  name: '乙', startDeg: 97.5,  endDeg: 112.5, trigram: '震', wuXing: '木'),
  Mountain(index: 9,  name: '辰', startDeg: 112.5, endDeg: 127.5, trigram: '巽', wuXing: '土'),
  Mountain(index: 10, name: '巽', startDeg: 127.5, endDeg: 142.5, trigram: '巽', wuXing: '木'),
  Mountain(index: 11, name: '巳', startDeg: 142.5, endDeg: 157.5, trigram: '巽', wuXing: '火'),
  Mountain(index: 12, name: '丙', startDeg: 157.5, endDeg: 172.5, trigram: '离', wuXing: '火'),
  Mountain(index: 13, name: '午', startDeg: 172.5, endDeg: 187.5, trigram: '离', wuXing: '火'),
  Mountain(index: 14, name: '丁', startDeg: 187.5, endDeg: 202.5, trigram: '离', wuXing: '火'),
  Mountain(index: 15, name: '未', startDeg: 202.5, endDeg: 217.5, trigram: '坤', wuXing: '土'),
  Mountain(index: 16, name: '坤', startDeg: 217.5, endDeg: 232.5, trigram: '坤', wuXing: '土'),
  Mountain(index: 17, name: '申', startDeg: 232.5, endDeg: 247.5, trigram: '坤', wuXing: '金'),
  Mountain(index: 18, name: '庚', startDeg: 247.5, endDeg: 262.5, trigram: '兑', wuXing: '金'),
  Mountain(index: 19, name: '酉', startDeg: 262.5, endDeg: 277.5, trigram: '兑', wuXing: '金'),
  Mountain(index: 20, name: '辛', startDeg: 277.5, endDeg: 292.5, trigram: '兑', wuXing: '金'),
  Mountain(index: 21, name: '戌', startDeg: 292.5, endDeg: 307.5, trigram: '乾', wuXing: '土'),
  Mountain(index: 22, name: '乾', startDeg: 307.5, endDeg: 322.5, trigram: '乾', wuXing: '金'),
  Mountain(index: 23, name: '亥', startDeg: 322.5, endDeg: 337.5, trigram: '乾', wuXing: '水'),
];
