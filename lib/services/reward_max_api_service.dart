import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../models/reward_max_models.dart';
import 'local_cache_service.dart';

class RewardMaxApiService {
  final Dio _dio;
  final LocalCacheService? _localCache;
  final String? Function()? _currentUidGetter;
  final void Function(String message)? _onOfflineFallback;
  final VoidCallback? _onOnlineRecovered;

  RewardMaxApiService(
    ApiClient client, {
    LocalCacheService? localCache,
    String? Function()? currentUidGetter,
    void Function(String message)? onOfflineFallback,
    VoidCallback? onOnlineRecovered,
  })  : _dio = client.dio,
        _localCache = localCache,
        _currentUidGetter = currentUidGetter,
        _onOfflineFallback = onOfflineFallback,
        _onOnlineRecovered = onOnlineRecovered;

  String? get _uid => _currentUidGetter?.call();

  Future<T> _fetchWithCacheFallback<T>({
    required Future<T> Function() remote,
    Future<void> Function(T data)? saveCache,
    Future<T?> Function()? loadCache,
    String offlineMessage =
        'Unable to reach server — showing saved offline data.',
  }) async {
    try {
      final fresh = await remote();
      await saveCache?.call(fresh);
      _onOnlineRecovered?.call();
      return fresh;
    } on DioException catch (ex) {
      final mapped = ApiClient.mapDioError(ex);
      if (mapped.isServiceUnavailable && loadCache != null) {
        final cached = await loadCache();
        if (cached != null) {
          _onOfflineFallback?.call(offlineMessage);
          return cached;
        }
      }
      throw mapped;
    }
  }

  Future<void> syncUserProfile({String? profilePictureUrl}) async {
    try {
      await _dio.post<void>(
        '/api/users/sync',
        data: {'profilePictureUrl': profilePictureUrl},
      );
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

  Future<List<BankModel>> getBanks() => _fetchWithCacheFallback(
        remote: () async {
          final res = await _dio.get<List<dynamic>>('/api/banks');
          return (res.data ?? const [])
              .map((e) => BankModel.fromJson(e as Map<String, dynamic>))
              .toList();
        },
        saveCache: (banks) async => _localCache?.saveBanks(banks),
        loadCache: () async => _localCache?.loadBanks(),
      );

  Future<BankModel> createBank({
    required String bankName,
    String? bankLogoUrl,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/banks',
        data: {
          'bankName': bankName,
          if (bankLogoUrl != null && bankLogoUrl.trim().isNotEmpty)
            'bankLogoUrl': bankLogoUrl.trim(),
        },
      );
      return BankModel.fromJson(res.data!);
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

  Future<List<PlatformCategoryModel>> getPlatformCategories() =>
      _fetchWithCacheFallback(
        remote: () async {
          final res = await _dio.get<List<dynamic>>('/api/platform-categories');
          return (res.data ?? const [])
              .map((e) =>
                  PlatformCategoryModel.fromJson(e as Map<String, dynamic>))
              .toList();
        },
        saveCache: (items) async =>
            _localCache?.savePlatformCategories(items),
        loadCache: () async => _localCache?.loadPlatformCategories(),
      );

  Future<PlatformCreatedModel> createPlatform({
    required String platformName,
    String? platformImageUrl,
    String? description,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/platforms',
        data: {
          'platformName': platformName,
          if (platformImageUrl != null && platformImageUrl.trim().isNotEmpty)
            'platformImageUrl': platformImageUrl.trim(),
          if (description != null && description.trim().isNotEmpty)
            'description': description.trim(),
        },
      );
      return PlatformCreatedModel.fromJson(res.data!);
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

  Future<List<PlatformModel>> getPlatforms() => _fetchWithCacheFallback(
        remote: () async {
          final res = await _dio.get<List<dynamic>>('/api/platforms');
          return (res.data ?? const [])
              .map((e) => PlatformModel.fromJson(e as Map<String, dynamic>))
              .toList();
        },
        saveCache: (items) async => _localCache?.savePlatforms(items),
        loadCache: () async => _localCache?.loadPlatforms(),
      );

  Future<List<CategoryModel>> getCategories({String? query}) {
    final trimmed = query?.trim() ?? '';
    return _fetchWithCacheFallback(
      remote: () async {
        final res = await _dio.get<List<dynamic>>(
          '/api/categories',
          queryParameters: trimmed.isNotEmpty ? {'q': trimmed} : null,
        );
        return (res.data ?? const [])
            .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
      saveCache: trimmed.isEmpty
          ? (items) async => _localCache?.saveCategories(items)
          : null,
      loadCache: () async {
        final cached = await _localCache?.loadCategories();
        if (cached == null || trimmed.isEmpty) return cached;
        final needle = trimmed.toLowerCase();
        return cached
            .where((c) => c.categoryName.toLowerCase().contains(needle))
            .toList();
      },
    );
  }

  Future<CategoryModel> createCategory({
    required String categoryName,
    String? categoryImageUrl,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/categories',
        data: {
          'categoryName': categoryName,
          if (categoryImageUrl != null && categoryImageUrl.trim().isNotEmpty)
            'categoryImageUrl': categoryImageUrl.trim(),
        },
      );
      return CategoryModel.fromJson(res.data!);
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

  Future<List<CardModel>> searchCards({String? query, int? bankId}) {
    final trimmed = query?.trim() ?? '';
    final isUnfiltered = trimmed.isEmpty && bankId == null;
    return _fetchWithCacheFallback(
      remote: () async {
        final res = await _dio.get<List<dynamic>>(
          '/api/cards',
          queryParameters: {
            if (trimmed.isNotEmpty) 'q': trimmed,
            if (bankId != null) 'bankId': bankId,
          },
        );
        return (res.data ?? const [])
            .map((e) => CardModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
      saveCache: isUnfiltered
          ? (items) async => _localCache?.saveCatalogCards(items)
          : null,
      loadCache: () async {
        final cached = await _localCache?.loadCatalogCards();
        if (cached == null) return null;
        return cached.where((card) {
          if (bankId != null && card.bankId != bankId) return false;
          if (trimmed.isNotEmpty &&
              !card.cardName.toLowerCase().contains(trimmed.toLowerCase()) &&
              !card.bankName.toLowerCase().contains(trimmed.toLowerCase())) {
            return false;
          }
          return true;
        }).toList();
      },
    );
  }

  Future<CardModel> createCard({
    required String cardName,
    required int bankId,
    required String cardThemeColor,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/cards',
        data: {
          'cardName': cardName,
          'bankId': bankId,
          'cardThemeColor': cardThemeColor,
        },
      );
      return CardModel.fromJson(res.data!);
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

  Future<List<UserCardModel>> getMyCards() => _fetchWithCacheFallback(
        remote: () async {
          final res = await _dio.get<List<dynamic>>('/api/user/cards');
          return (res.data ?? const [])
              .map((e) => UserCardModel.fromJson(e as Map<String, dynamic>))
              .toList();
        },
        saveCache: (items) async => _localCache?.saveUserCards(_uid, items),
        loadCache: () async => _localCache?.loadUserCards(_uid),
      );

  Future<UserCardModel> addOrUpdateUserCard({
    required int cardId,
    double? creditLimit,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/user/cards',
        data: {
          'cardId': cardId,
          if (creditLimit != null) 'creditLimit': creditLimit,
        },
      );
      return UserCardModel.fromJson(res.data!);
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

  Future<void> removeUserCard(int cardId) async {
    try {
      await _dio.delete<void>('/api/user/cards/$cardId');
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

  Future<List<PlatformPreferenceModel>> getPlatformPreferences() =>
      _fetchWithCacheFallback(
        remote: () async {
          final res =
              await _dio.get<List<dynamic>>('/api/user/preferences/platforms');
          return (res.data ?? const [])
              .map((e) =>
                  PlatformPreferenceModel.fromJson(e as Map<String, dynamic>))
              .toList();
        },
        saveCache: (items) async =>
            _localCache?.savePlatformPreferences(_uid, items),
        loadCache: () async => _localCache?.loadPlatformPreferences(_uid),
      );

  Future<List<PlatformPreferenceModel>> updatePlatformPreferences(
    List<PlatformPreferenceModel> preferences,
  ) async {
    try {
      final res = await _dio.put<List<dynamic>>(
        '/api/user/preferences/platforms',
        data: {
          'preferences': preferences
              .map((p) => {
                    'platformId': p.platformId,
                    'isPreferred': p.isPreferred,
                  })
              .toList(),
        },
      );
      final updated = (res.data ?? const [])
          .map((e) =>
              PlatformPreferenceModel.fromJson(e as Map<String, dynamic>))
          .toList();
      await _localCache?.savePlatformPreferences(_uid, updated);
      return updated;
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

  Future<RecommendationsResponseModel> getRecommendations(int categoryId) =>
      _fetchWithCacheFallback(
        remote: () async {
          final res = await _dio.get<Map<String, dynamic>>(
            '/api/recommendations',
            queryParameters: {'category_id': categoryId},
          );
          return RecommendationsResponseModel.fromJson(res.data!);
        },
        saveCache: (resp) async =>
            _localCache?.saveRecommendations(_uid, categoryId, resp),
        loadCache: () async =>
            _localCache?.loadRecommendations(_uid, categoryId),
        offlineMessage:
            'Unable to refresh offers right now — showing saved offers.',
      );
}
