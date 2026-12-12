import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/network/api_client.dart';
import '../models/reward_max_models.dart';
import '../services/auth_service.dart';
import '../services/demo_data.dart';
import '../services/local_cache_service.dart';
import '../services/reward_max_api_service.dart';

/// Populated in main.dart after safely attempting Firebase.initializeApp().
final firebaseInitializedProvider = Provider<bool>((ref) => false);

/// Enables interactive preview mode so all responsive pages & flows can be
/// explored on Web/Windows/Android even before Firebase credentials are added.
final demoModeProvider = StateProvider<bool>((ref) => false);

final demoStoreProvider = Provider<DemoStore>((ref) => DemoStore());

final firebaseAuthProvider = Provider<FirebaseAuth?>((ref) {
  final ready = ref.watch(firebaseInitializedProvider);
  return ready ? FirebaseAuth.instance : null;
});

final googleSignInProvider = Provider<GoogleSignIn?>((ref) {
  if (!ref.watch(firebaseInitializedProvider)) {
    return null;
  }
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
    return null;
  }
  return GoogleSignIn();
});

final localCacheServiceProvider = Provider<LocalCacheService>((ref) {
  return LocalCacheService();
});

class OfflineNotice {
  final int sequence;
  final String message;

  const OfflineNotice({required this.sequence, required this.message});
}

class OfflineNoticeNotifier extends StateNotifier<OfflineNotice?> {
  OfflineNoticeNotifier() : super(null);

  DateTime? _lastEmittedAt;
  int _counter = 0;

  void notify(String message) {
    final now = DateTime.now();
    if (_lastEmittedAt != null &&
        now.difference(_lastEmittedAt!) < const Duration(seconds: 6)) {
      return;
    }
    _lastEmittedAt = now;
    _counter++;
    state = OfflineNotice(sequence: _counter, message: message);
  }

  void clear() {
    _lastEmittedAt = null;
    state = null;
  }
}

final offlineNoticeProvider =
    StateNotifierProvider<OfflineNoticeNotifier, OfflineNotice?>((ref) {
  return OfflineNoticeNotifier();
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    ref.watch(firebaseAuthProvider),
    ref.watch(googleSignInProvider),
    ref.watch(localCacheServiceProvider),
  );
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(firebaseAuthProvider));
});

final apiServiceProvider = Provider<RewardMaxApiService>((ref) {
  return RewardMaxApiService(
    ref.watch(apiClientProvider),
    localCache: ref.watch(localCacheServiceProvider),
    currentUidGetter: () => ref.read(firebaseAuthProvider)?.currentUser?.uid,
    onOfflineFallback: (msg) =>
        ref.read(offlineNoticeProvider.notifier).notify(msg),
    onOnlineRecovered: () => ref.read(offlineNoticeProvider.notifier).clear(),
  );
});

/// Cached banks fetched from O(1) backend cache (or DemoStore).
final banksProvider = FutureProvider<List<BankModel>>((ref) async {
  if (ref.watch(demoModeProvider)) {
    return ref.watch(demoStoreProvider).banks;
  }
  return ref.watch(apiServiceProvider).getBanks();
});

/// Cached categories fetched from O(1) backend cache (or DemoStore).
final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  if (ref.watch(demoModeProvider)) {
    return List.of(ref.watch(demoStoreProvider).categories);
  }
  return ref.watch(apiServiceProvider).getCategories();
});

/// Platform <-> Category mappings for grouping platforms by spend category.
final platformCategoriesProvider =
    FutureProvider<List<PlatformCategoryModel>>((ref) async {
  if (ref.watch(demoModeProvider)) {
    return List.of(ref.watch(demoStoreProvider).platformCategories);
  }
  return ref.watch(apiServiceProvider).getPlatformCategories();
});

/// Currently selected spending category on the Dashboard.
final selectedCategoryIdProvider = StateProvider<int?>((ref) => null);

/// Owned credit cards in the authenticated user's wallet.
final userCardsProvider =
    AsyncNotifierProvider<UserCardsNotifier, List<UserCardModel>>(
  UserCardsNotifier.new,
);

class UserCardsNotifier extends AsyncNotifier<List<UserCardModel>> {
  @override
  Future<List<UserCardModel>> build() async {
    if (ref.watch(demoModeProvider)) {
      return List.of(ref.watch(demoStoreProvider).userCards);
    }
    return ref.watch(apiServiceProvider).getMyCards();
  }

  Future<void> addCard(int cardId, {double? creditLimit}) async {
    if (ref.read(demoModeProvider)) {
      final store = ref.read(demoStoreProvider);
      final catalogCard = store.catalogCards.firstWhere((c) => c.cardId == cardId);
      store.userCards.removeWhere((c) => c.cardId == cardId);
      store.userCards.add(
        UserCardModel(
          cardId: catalogCard.cardId,
          cardName: catalogCard.cardName,
          bankId: catalogCard.bankId,
          bankName: catalogCard.bankName,
          cardThemeColor: catalogCard.cardThemeColor,
          creditLimit: creditLimit,
        ),
      );
      ref.invalidateSelf();
      ref.invalidate(recommendationsProvider);
      return;
    }

    final api = ref.read(apiServiceProvider);
    await api.addOrUpdateUserCard(cardId: cardId, creditLimit: creditLimit);
    ref.invalidateSelf();
    ref.invalidate(recommendationsProvider);
  }

  Future<void> removeCard(int cardId) async {
    if (ref.read(demoModeProvider)) {
      ref.read(demoStoreProvider).userCards.removeWhere((c) => c.cardId == cardId);
      ref.invalidateSelf();
      ref.invalidate(recommendationsProvider);
      return;
    }

    final api = ref.read(apiServiceProvider);
    await api.removeUserCard(cardId);
    ref.invalidateSelf();
    ref.invalidate(recommendationsProvider);
  }
}

/// User's preferred shopping/merchant platforms.
final platformPreferencesProvider = AsyncNotifierProvider<
    PlatformPreferencesNotifier, List<PlatformPreferenceModel>>(
  PlatformPreferencesNotifier.new,
);

class PlatformPreferencesNotifier
    extends AsyncNotifier<List<PlatformPreferenceModel>> {
  @override
  Future<List<PlatformPreferenceModel>> build() async {
    if (ref.watch(demoModeProvider)) {
      return List.of(ref.watch(demoStoreProvider).platformPreferences);
    }
    return ref.watch(apiServiceProvider).getPlatformPreferences();
  }

  Future<void> savePreferences(List<PlatformPreferenceModel> updated) async {
    if (ref.read(demoModeProvider)) {
      ref.read(demoStoreProvider).platformPreferences = List.of(updated);
      state = AsyncData(List.of(updated));
      ref.invalidate(recommendationsProvider);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result =
          await ref.read(apiServiceProvider).updatePlatformPreferences(updated);
      ref.invalidate(recommendationsProvider);
      return result;
    });
  }
}

/// Core recommendation lookup: GET /api/recommendations?category_id={id}
final recommendationsProvider =
    FutureProvider<RecommendationsResponseModel?>((ref) async {
  final selectedCategoryId = ref.watch(selectedCategoryIdProvider);
  final categories = await ref.watch(categoriesProvider.future);
  if (categories.isEmpty) return null;

  final categoryId = selectedCategoryId ?? categories.first.categoryId;
  if (ref.watch(demoModeProvider)) {
    return ref.watch(demoStoreProvider).getRecommendations(categoryId);
  }
  return ref.watch(apiServiceProvider).getRecommendations(categoryId);
});
