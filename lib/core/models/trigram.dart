/// 八卦数据模型
class Trigram {
  final String name;       // 卦名
  final String direction;  // 方位描述
  final double startDeg;   // 起始角度
  final double endDeg;     // 结束角度

  const Trigram({
    required this.name,
    required this.direction,
    required this.startDeg,
    required this.endDeg,
  });

  bool contains(double degree) {
    final d = degree % 360;
    if (startDeg > endDeg) {
      return d >= startDeg || d < endDeg;
    }
    return d >= startDeg && d < endDeg;
  }

  @override
  String toString() => '$name ($direction)';
}

/// 八卦完整数据 (每卦占 45°, 含 3 个山)
const List<Trigram> trigrams8 = [
  Trigram(name: '坎', direction: '正北', startDeg: 337.5, endDeg: 22.5),
  Trigram(name: '艮', direction: '东北', startDeg: 22.5,  endDeg: 67.5),
  Trigram(name: '震', direction: '正东', startDeg: 67.5,  endDeg: 112.5),
  Trigram(name: '巽', direction: '东南', startDeg: 112.5, endDeg: 157.5),
  Trigram(name: '离', direction: '正南', startDeg: 157.5, endDeg: 202.5),
  Trigram(name: '坤', direction: '西南', startDeg: 202.5, endDeg: 247.5),
  Trigram(name: '兑', direction: '正西', startDeg: 247.5, endDeg: 292.5),
  Trigram(name: '乾', direction: '西北', startDeg: 292.5, endDeg: 337.5),
];
