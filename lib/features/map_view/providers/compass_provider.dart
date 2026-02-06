import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_compass/flutter_compass.dart';

/// 罗盘方位角 Provider (0-360度, 正北为0)
final compassHeadingProvider = StreamProvider<double>((ref) {
  return FlutterCompass.events!.map((event) {
    // heading 为 null 时返回 0
    return event.heading ?? 0.0;
  });
});
