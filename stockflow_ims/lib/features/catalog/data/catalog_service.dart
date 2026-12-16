import '../../../core/config/api_config.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/api_client.dart';
import '../models/catalog_models.dart';

/// Client for catalog-service (:8080/catalog-service/api/v1).
class CatalogService {
  CatalogService(this._apiClient);

  final ApiClient _apiClient;

  Future<PageResult<CatalogItem>> getItems({
    String q = '',
    int page = 0,
    int size = 20,
  }) {
    return _apiClient.get<PageResult<CatalogItem>>(
      '${ApiConfig.catalogServiceUrl}/items',
      queryParams: {
        'q': q.trim(),
        'page': '$page',
        'size': '$size',
      },
      parser: (raw) => PageResult.fromJson(
        raw as Map<String, dynamic>,
        CatalogItem.fromJson,
      ),
      fallbackError: 'Failed to load items',
    );
  }

  Future<CatalogItem> getItemById(int id) {
    return _apiClient.get<CatalogItem>(
      '${ApiConfig.catalogServiceUrl}/items/$id',
      parser: (raw) => CatalogItem.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to load item details',
    );
  }

  Future<CatalogItem> createItem(Map<String, dynamic> payload) {
    return _apiClient.post<CatalogItem>(
      '${ApiConfig.catalogServiceUrl}/items',
      body: payload,
      parser: (raw) => CatalogItem.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to create item',
    );
  }

  Future<CatalogItem> updateItem(int id, Map<String, dynamic> payload) {
    return _apiClient.put<CatalogItem>(
      '${ApiConfig.catalogServiceUrl}/items/$id',
      body: payload,
      parser: (raw) => CatalogItem.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to update item',
    );
  }

  Future<CatalogItem> setBlocked(int id, bool blocked) {
    return _apiClient.patch<CatalogItem>(
      '${ApiConfig.catalogServiceUrl}/items/$id/block',
      queryParams: {'blocked': '$blocked'},
      parser: (raw) => CatalogItem.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to update item block status',
    );
  }

  Future<List<CategoryItem>> getCategories({bool activeOnly = true}) {
    return _apiClient.get<List<CategoryItem>>(
      '${ApiConfig.catalogServiceUrl}/categories',
      queryParams: {'activeOnly': '$activeOnly'},
      parser: (raw) {
        if (raw is! List) return const [];
        return raw
            .whereType<Map<String, dynamic>>()
            .map(CategoryItem.fromJson)
            .toList();
      },
      fallbackError: 'Failed to load categories',
    );
  }

  Future<CategoryItem> createCategory(String name) {
    return _apiClient.post<CategoryItem>(
      '${ApiConfig.catalogServiceUrl}/categories',
      body: {'name': name.trim()},
      parser: (raw) => CategoryItem.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to create category',
    );
  }

  Future<List<SubCategoryItem>> getSubCategories({int? categoryId}) {
    return _apiClient.get<List<SubCategoryItem>>(
      '${ApiConfig.catalogServiceUrl}/sub-categories',
      queryParams: {
        if (categoryId != null) 'categoryId': '$categoryId',
      },
      parser: (raw) {
        if (raw is! List) return const [];
        return raw
            .whereType<Map<String, dynamic>>()
            .map(SubCategoryItem.fromJson)
            .toList();
      },
      fallbackError: 'Failed to load sub-categories',
    );
  }

  Future<SubCategoryItem> createSubCategory(int categoryId, String name) {
    return _apiClient.post<SubCategoryItem>(
      '${ApiConfig.catalogServiceUrl}/sub-categories',
      body: {'categoryId': categoryId, 'name': name.trim()},
      parser: (raw) => SubCategoryItem.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to create sub-category',
    );
  }

  Future<List<UnitItem>> getUnits({bool activeOnly = true}) {
    return _apiClient.get<List<UnitItem>>(
      '${ApiConfig.catalogServiceUrl}/units',
      queryParams: {'activeOnly': '$activeOnly'},
      parser: (raw) {
        if (raw is! List) return const [];
        return raw
            .whereType<Map<String, dynamic>>()
            .map(UnitItem.fromJson)
            .toList();
      },
      fallbackError: 'Failed to load units',
    );
  }

  Future<List<CatalogVendorItem>> getVendors({bool activeOnly = true}) {
    return _apiClient.get<List<CatalogVendorItem>>(
      '${ApiConfig.catalogServiceUrl}/vendors',
      queryParams: {'activeOnly': '$activeOnly'},
      parser: (raw) {
        if (raw is! List) return const [];
        return raw
            .whereType<Map<String, dynamic>>()
            .map(CatalogVendorItem.fromJson)
            .toList();
      },
      fallbackError: 'Failed to load vendors',
    );
  }
}
