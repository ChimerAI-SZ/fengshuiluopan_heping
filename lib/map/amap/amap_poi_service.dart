import '../interfaces/i_poi_search_service.dart';
import '../models/lat_lng.dart';
import '../models/poi_result.dart';

/// 高德 POI 搜索实现
/// TODO: V2 阶段接入高德搜索 SDK，当前为占位实现
class AMapPoiService implements IPoiSearchService {
  @override
  Future<List<PoiResult>> searchByKeyword(
    String keyword, {
    LuopanLatLngBounds? bounds,
    int limit = 50,
  }) async {
    // TODO: 接入高德搜索 API
    return [];
  }

  @override
  Future<List<PoiResult>> searchNearby(
    String keyword,
    LuopanLatLng center,
    double radiusMeters, {
    int limit = 50,
  }) async {
    // TODO: 接入高德搜索 API
    return [];
  }

  @override
  Future<List<PoiResult>> searchSuggestion(String text, {String? city}) async {
    // TODO: 接入高德搜索 API
    return [];
  }
}
