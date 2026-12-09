import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/reward_max_models.dart';

class RewardMaxApiService {
  final Dio _dio;

  RewardMaxApiService(ApiClient client) : _dio = client.dio;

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

  Future<List<BankModel>> getBanks() async {
    try {
      final res = await _dio.get<List<dynamic>>('/api/banks');
      return (res.data ?? const [])
          .map((e) => BankModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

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

  Future<List<PlatformCategoryModel>> getPlatformCategories() async {
    try {
      final res = await _dio.get<List<dynamic>>('/api/platform-categories');
      return (res.data ?? const [])
          .map((e) => PlatformCategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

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

  Future<List<PlatformModel>> getPlatforms() async {
    try {
      final res = await _dio.get<List<dynamic>>('/api/platforms');
      return (res.data ?? const [])
          .map((e) => PlatformModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

  Future<List<CategoryModel>> getCategories({String? query}) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        '/api/categories',
        queryParameters: query != null && query.trim().isNotEmpty
            ? {'q': query.trim()}
            : null,
      );
      return (res.data ?? const [])
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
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

  Future<List<CardModel>> searchCards({String? query, int? bankId}) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        '/api/cards',
        queryParameters: {
          if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
          if (bankId != null) 'bankId': bankId,
        },
      );
      return (res.data ?? const [])
          .map((e) => CardModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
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

  Future<List<UserCardModel>> getMyCards() async {
    try {
      final res = await _dio.get<List<dynamic>>('/api/user/cards');
      return (res.data ?? const [])
          .map((e) => UserCardModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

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

  Future<List<PlatformPreferenceModel>> getPlatformPreferences() async {
    try {
      final res = await _dio.get<List<dynamic>>('/api/user/preferences/platforms');
      return (res.data ?? const [])
          .map((e) => PlatformPreferenceModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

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
      return (res.data ?? const [])
          .map((e) => PlatformPreferenceModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }

  Future<RecommendationsResponseModel> getRecommendations(int categoryId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/api/recommendations',
        queryParameters: {'category_id': categoryId},
      );
      return RecommendationsResponseModel.fromJson(res.data!);
    } on DioException catch (ex) {
      throw ApiClient.mapDioError(ex);
    }
  }
}
