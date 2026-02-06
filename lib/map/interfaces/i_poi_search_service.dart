import '../models/lat_lng.dart';
import '../models/poi_result.dart';

/// POI 搜索接口
abstract class IPoiSearchService {
  /// 按关键词搜索 (可限定区域)
  Future<List<PoiResult>> searchByKeyword(
    String keyword, {
    LuopanLatLngBounds? bounds,
    int limit = 50,
  });

  /// 按关键词在圆形范围内搜索
  Future<List<PoiResult>> searchNearby(
    String keyword,
    LuopanLatLng center,
    double radiusMeters, {
    int limit = 50,
  });

  /// 输入提示/联想搜索
  Future<List<PoiResult>> searchSuggestion(String text, {String? city});
}
