import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reward_max_models.dart';

/// Persistent local disk cache backed by `SharedPreferences` (Android SharedPreferences,
/// Browser localStorage on Web, and local JSON file on Windows).
///
/// Catalog entries (`banks`, `platforms`, `categories`, `platform_categories`, `cards`)
/// are shared, while wallet cards, platform preferences, and recommendations are
/// strictly namespaced by Firebase `uid` and wiped on logout.
class LocalCacheService {
  static const String _catalogPrefix = 'rm_cache:v1:catalog:';
  static const String _userPrefix = 'rm_cache:v1:user:';

  final Future<SharedPreferences> Function() _prefsProvider;

  LocalCacheService({
    Future<SharedPreferences> Function()? prefsProvider,
  }) : _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  Future<SharedPreferences> get _prefs => _prefsProvider();

  String _catalogKey(String name) => '$_catalogPrefix$name';

  String? _userKey(String? uid, String name) {
    final clean = uid?.trim();
    if (clean == null || clean.isEmpty) return null;
    return '$_userPrefix$clean:$name';
  }

  Future<void> _saveList<T>(
    String? key,
    List<T> items,
    Map<String, dynamic> Function(T item) toJson,
  ) async {
    if (key == null) return;
    final prefs = await _prefs;
    final encoded = jsonEncode(items.map(toJson).toList());
    await prefs.setString(key, encoded);
  }

  Future<List<T>?> _loadList<T>(
    String? key,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    if (key == null) return null;
    try {
      final prefs = await _prefs;
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveBanks(List<BankModel> banks) =>
      _saveList(_catalogKey('banks'), banks, (b) => b.toJson());

  Future<List<BankModel>?> loadBanks() =>
      _loadList(_catalogKey('banks'), BankModel.fromJson);

  Future<void> savePlatforms(List<PlatformModel> platforms) =>
      _saveList(_catalogKey('platforms'), platforms, (p) => p.toJson());

  Future<List<PlatformModel>?> loadPlatforms() =>
      _loadList(_catalogKey('platforms'), PlatformModel.fromJson);

  Future<void> saveCategories(List<CategoryModel> categories) =>
      _saveList(_catalogKey('categories'), categories, (c) => c.toJson());

  Future<List<CategoryModel>?> loadCategories() =>
      _loadList(_catalogKey('categories'), CategoryModel.fromJson);

  Future<void> savePlatformCategories(List<PlatformCategoryModel> mappings) =>
      _saveList(
        _catalogKey('platform_categories'),
        mappings,
        (m) => m.toJson(),
      );

  Future<List<PlatformCategoryModel>?> loadPlatformCategories() =>
      _loadList(
        _catalogKey('platform_categories'),
        PlatformCategoryModel.fromJson,
      );

  Future<void> saveCatalogCards(List<CardModel> cards) =>
      _saveList(_catalogKey('cards'), cards, (c) => c.toJson());

  Future<List<CardModel>?> loadCatalogCards() =>
      _loadList(_catalogKey('cards'), CardModel.fromJson);

  Future<void> saveUserCards(String? uid, List<UserCardModel> cards) =>
      _saveList(_userKey(uid, 'cards'), cards, (c) => c.toJson());

  Future<List<UserCardModel>?> loadUserCards(String? uid) =>
      _loadList(_userKey(uid, 'cards'), UserCardModel.fromJson);

  Future<void> savePlatformPreferences(
    String? uid,
    List<PlatformPreferenceModel> preferences,
  ) =>
      _saveList(
        _userKey(uid, 'platform_prefs'),
        preferences,
        (p) => p.toJson(),
      );

  Future<List<PlatformPreferenceModel>?> loadPlatformPreferences(String? uid) =>
      _loadList(
        _userKey(uid, 'platform_prefs'),
        PlatformPreferenceModel.fromJson,
      );

  Future<void> saveRecommendations(
    String? uid,
    int categoryId,
    RecommendationsResponseModel response,
  ) async {
    final key = _userKey(uid, 'offers:$categoryId');
    if (key == null) return;
    final prefs = await _prefs;
    await prefs.setString(key, jsonEncode(response.toJson()));
  }

  Future<RecommendationsResponseModel?> loadRecommendations(
    String? uid,
    int categoryId, {
    DateTime? nowUtc,
  }) async {
    final key = _userKey(uid, 'offers:$categoryId');
    if (key == null) return null;
    try {
      final prefs = await _prefs;
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;

      final model = RecommendationsResponseModel.fromJson(decoded);
      final now = (nowUtc ?? DateTime.now()).toUtc();
      final unexpired =
          model.offers.where((o) => o.expiryDate.toUtc().isAfter(now)).toList();

      // If cached offers existed originally and all expired while offline,
      // avoid showing stale expired offers as active.
      if (model.offers.isNotEmpty && unexpired.isEmpty) {
        return null;
      }

      return RecommendationsResponseModel(
        categoryId: model.categoryId,
        categoryName: model.categoryName,
        cacheHit: true,
        source: 'OfflineCache',
        offers: unexpired,
        message: model.message,
      );
    } catch (_) {
      return null;
    }
  }

  /// Wipes every user-scoped cache entry so a subsequent user never sees
  /// the previous user's wallet cards, preferences, or offers if offline.
  Future<void> clearAllUserCaches() async {
    final prefs = await _prefs;
    final userKeys =
        prefs.getKeys().where((k) => k.startsWith(_userPrefix)).toList();
    for (final key in userKeys) {
      await prefs.remove(key);
    }
  }
}
