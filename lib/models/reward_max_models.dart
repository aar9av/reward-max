class BankModel {
  final int bankId;
  final String bankName;
  final String? bankLogoUrl;

  const BankModel({
    required this.bankId,
    required this.bankName,
    this.bankLogoUrl,
  });

  factory BankModel.fromJson(Map<String, dynamic> json) => BankModel(
        bankId: (json['bankId'] as num).toInt(),
        bankName: json['bankName'] as String,
        bankLogoUrl: json['bankLogoUrl'] as String?,
      );
}

class PlatformModel {
  final int platformId;
  final String platformName;
  final String? platformImageUrl;

  const PlatformModel({
    required this.platformId,
    required this.platformName,
    this.platformImageUrl,
  });

  factory PlatformModel.fromJson(Map<String, dynamic> json) => PlatformModel(
        platformId: (json['platformId'] as num).toInt(),
        platformName: json['platformName'] as String,
        platformImageUrl: json['platformImageUrl'] as String?,
      );
}

class CategoryModel {
  final int categoryId;
  final String categoryName;
  final String? categoryImageUrl;

  const CategoryModel({
    required this.categoryId,
    required this.categoryName,
    this.categoryImageUrl,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        categoryId: (json['categoryId'] as num).toInt(),
        categoryName: json['categoryName'] as String,
        categoryImageUrl: json['categoryImageUrl'] as String?,
      );
}

class PlatformCreatedModel {
  final int platformId;
  final String platformName;
  final String? platformImageUrl;
  final List<int> categoryIds;
  final List<String> categoryNames;

  const PlatformCreatedModel({
    required this.platformId,
    required this.platformName,
    this.platformImageUrl,
    required this.categoryIds,
    required this.categoryNames,
  });

  factory PlatformCreatedModel.fromJson(Map<String, dynamic> json) =>
      PlatformCreatedModel(
        platformId: (json['platformId'] as num).toInt(),
        platformName: json['platformName'] as String,
        platformImageUrl: json['platformImageUrl'] as String?,
        categoryIds: (json['categoryIds'] as List<dynamic>? ?? const [])
            .map((e) => (e as num).toInt())
            .toList(),
        categoryNames: (json['categoryNames'] as List<dynamic>? ?? const [])
            .map((e) => e as String)
            .toList(),
      );
}

class PlatformCategoryModel {
  final int platformId;
  final int categoryId;

  const PlatformCategoryModel({
    required this.platformId,
    required this.categoryId,
  });

  factory PlatformCategoryModel.fromJson(Map<String, dynamic> json) =>
      PlatformCategoryModel(
        platformId: (json['platformId'] as num).toInt(),
        categoryId: (json['categoryId'] as num).toInt(),
      );
}

class CardModel {
  final int cardId;
  final String cardName;
  final int bankId;
  final String bankName;
  final String? bankLogoUrl;
  final String cardThemeColor;

  const CardModel({
    required this.cardId,
    required this.cardName,
    required this.bankId,
    required this.bankName,
    this.bankLogoUrl,
    required this.cardThemeColor,
  });

  factory CardModel.fromJson(Map<String, dynamic> json) => CardModel(
        cardId: (json['cardId'] as num).toInt(),
        cardName: json['cardName'] as String,
        bankId: (json['bankId'] as num).toInt(),
        bankName: json['bankName'] as String,
        bankLogoUrl: json['bankLogoUrl'] as String?,
        cardThemeColor: (json['cardThemeColor'] as String?) ?? '#1E1E2E',
      );
}

class UserCardModel {
  final int cardId;
  final String cardName;
  final int bankId;
  final String bankName;
  final String cardThemeColor;
  final double? creditLimit;

  const UserCardModel({
    required this.cardId,
    required this.cardName,
    required this.bankId,
    required this.bankName,
    required this.cardThemeColor,
    this.creditLimit,
  });

  factory UserCardModel.fromJson(Map<String, dynamic> json) => UserCardModel(
        cardId: (json['cardId'] as num).toInt(),
        cardName: json['cardName'] as String,
        bankId: (json['bankId'] as num).toInt(),
        bankName: json['bankName'] as String,
        cardThemeColor: (json['cardThemeColor'] as String?) ?? '#1E1E2E',
        creditLimit: (json['creditLimit'] as num?)?.toDouble(),
      );
}

class PlatformPreferenceModel {
  final int platformId;
  final String platformName;
  final String? platformImageUrl;
  final bool isPreferred;

  const PlatformPreferenceModel({
    required this.platformId,
    required this.platformName,
    this.platformImageUrl,
    required this.isPreferred,
  });

  PlatformPreferenceModel copyWith({bool? isPreferred}) => PlatformPreferenceModel(
        platformId: platformId,
        platformName: platformName,
        platformImageUrl: platformImageUrl,
        isPreferred: isPreferred ?? this.isPreferred,
      );

  factory PlatformPreferenceModel.fromJson(Map<String, dynamic> json) =>
      PlatformPreferenceModel(
        platformId: (json['platformId'] as num).toInt(),
        platformName: json['platformName'] as String,
        platformImageUrl: json['platformImageUrl'] as String?,
        isPreferred: json['isPreferred'] as bool? ?? false,
      );
}

class OfferRecommendationModel {
  final int offerId;
  final int categoryId;
  final String categoryName;
  final int platformId;
  final String platformName;
  final String? platformImageUrl;
  final int cardId;
  final String cardName;
  final String bankName;
  final String cardThemeColor;
  final String discountDetails;
  final DateTime expiryDate;
  final String? sourceUrl;

  const OfferRecommendationModel({
    required this.offerId,
    required this.categoryId,
    required this.categoryName,
    required this.platformId,
    required this.platformName,
    this.platformImageUrl,
    required this.cardId,
    required this.cardName,
    required this.bankName,
    required this.cardThemeColor,
    required this.discountDetails,
    required this.expiryDate,
    this.sourceUrl,
  });

  factory OfferRecommendationModel.fromJson(Map<String, dynamic> json) =>
      OfferRecommendationModel(
        offerId: (json['offerId'] as num).toInt(),
        categoryId: (json['categoryId'] as num).toInt(),
        categoryName: json['categoryName'] as String,
        platformId: (json['platformId'] as num).toInt(),
        platformName: json['platformName'] as String,
        platformImageUrl: json['platformImageUrl'] as String?,
        cardId: (json['cardId'] as num).toInt(),
        cardName: json['cardName'] as String,
        bankName: json['bankName'] as String,
        cardThemeColor: (json['cardThemeColor'] as String?) ?? '#1E1E2E',
        discountDetails: json['discountDetails'] as String,
        expiryDate: DateTime.parse(json['expiryDate'] as String),
        sourceUrl: json['sourceUrl'] as String?,
      );
}

class RecommendationsResponseModel {
  final int categoryId;
  final String categoryName;
  final bool cacheHit;
  final String source;
  final List<OfferRecommendationModel> offers;
  final String? message;

  const RecommendationsResponseModel({
    required this.categoryId,
    required this.categoryName,
    required this.cacheHit,
    required this.source,
    required this.offers,
    this.message,
  });

  factory RecommendationsResponseModel.fromJson(Map<String, dynamic> json) =>
      RecommendationsResponseModel(
        categoryId: (json['categoryId'] as num).toInt(),
        categoryName: json['categoryName'] as String,
        cacheHit: json['cacheHit'] as bool? ?? false,
        source: (json['source'] as String?) ?? 'Unknown',
        offers: (json['offers'] as List<dynamic>? ?? const [])
            .map((e) => OfferRecommendationModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        message: json['message'] as String?,
      );
}

enum ApiErrorKind {
  serverUnavailable,
  unauthorized,
  rateLimited,
  conflict,
  badRequest,
  unknown,
}

class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final ApiErrorKind kind;

  const ApiException(
    this.message, {
    this.statusCode,
    this.kind = ApiErrorKind.unknown,
  });

  bool get isServiceUnavailable => kind == ApiErrorKind.serverUnavailable;

  @override
  String toString() => message;
}
