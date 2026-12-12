import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reward_max/core/network/api_client.dart';
import 'package:reward_max/models/reward_max_models.dart';
import 'package:reward_max/services/local_cache_service.dart';
import 'package:reward_max/services/reward_max_api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingHttpClientAdapter implements HttpClientAdapter {
  final DioException Function(RequestOptions options) errorBuilder;

  _FailingHttpClientAdapter(this.errorBuilder);

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw errorBuilder(options);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('LocalCacheService isolates user data and clears it on logout', () async {
    final cache = LocalCacheService();

    const banks = [BankModel(bankId: 1, bankName: 'HDFC Bank')];
    const userACards = [
      UserCardModel(
        cardId: 10,
        cardName: 'HDFC Infinia Metal',
        bankId: 1,
        bankName: 'HDFC Bank',
        cardThemeColor: '#1A1F36',
      ),
    ];

    await cache.saveBanks(banks);
    await cache.saveUserCards('uid-alice', userACards);

    expect((await cache.loadUserCards('uid-alice'))?.length, 1);
    expect(await cache.loadUserCards('uid-bob'), isNull);

    await cache.clearAllUserCaches();

    expect(await cache.loadUserCards('uid-alice'), isNull);
    expect((await cache.loadBanks())?.length, 1);
  });

  test('LocalCacheService filters expired cached offers', () async {
    final cache = LocalCacheService();
    final now = DateTime.utc(2026, 12, 12, 12, 0);

    final response = RecommendationsResponseModel(
      categoryId: 3,
      categoryName: 'Dining',
      cacheHit: true,
      source: 'DatabaseCache',
      offers: [
        OfferRecommendationModel(
          offerId: 1,
          categoryId: 3,
          categoryName: 'Dining',
          platformId: 2,
          platformName: 'Swiggy',
          cardId: 10,
          cardName: 'Swiggy HDFC',
          bankName: 'HDFC Bank',
          cardThemeColor: '#EA580C',
          discountDetails: '10% cashback',
          expiryDate: now.add(const Duration(hours: 6)),
        ),
        OfferRecommendationModel(
          offerId: 2,
          categoryId: 3,
          categoryName: 'Dining',
          platformId: 4,
          platformName: 'Zomato',
          cardId: 10,
          cardName: 'HDFC Millennia',
          bankName: 'HDFC Bank',
          cardThemeColor: '#0F4C81',
          discountDetails: 'Expired deal',
          expiryDate: now.subtract(const Duration(hours: 1)),
        ),
      ],
    );

    await cache.saveRecommendations('uid-alice', 3, response);

    final loaded = await cache.loadRecommendations('uid-alice', 3, nowUtc: now);
    expect(loaded, isNotNull);
    expect(loaded!.source, 'OfflineCache');
    expect(loaded.offers.length, 1);
    expect(loaded.offers.first.offerId, 1);

    final afterAllExpired = await cache.loadRecommendations(
      'uid-alice',
      3,
      nowUtc: now.add(const Duration(hours: 10)),
    );
    expect(afterAllExpired, isNull);
  });

  test('RewardMaxApiService falls back to disk cache when server is down', () async {
    final cache = LocalCacheService();
    await cache.saveUserCards('uid-alice', const [
      UserCardModel(
        cardId: 1,
        cardName: 'Axis Atlas',
        bankId: 4,
        bankName: 'Axis Bank',
        cardThemeColor: '#1E293B',
      ),
    ]);

    final client = ApiClient(null);
    client.dio.httpClientAdapter = _FailingHttpClientAdapter(
      (opts) => DioException(
        requestOptions: opts,
        type: DioExceptionType.connectionError,
        message: 'Connection refused',
      ),
    );

    String? offlineBanner;
    final service = RewardMaxApiService(
      client,
      localCache: cache,
      currentUidGetter: () => 'uid-alice',
      onOfflineFallback: (msg) => offlineBanner = msg,
    );

    final cards = await service.getMyCards();
    expect(cards.length, 1);
    expect(cards.first.cardName, 'Axis Atlas');
    expect(offlineBanner, isNotNull);
  });

  test('RewardMaxApiService does not serve cached data on 401 unauthorized', () async {
    final cache = LocalCacheService();
    await cache.saveUserCards('uid-alice', const [
      UserCardModel(
        cardId: 1,
        cardName: 'Axis Atlas',
        bankId: 4,
        bankName: 'Axis Bank',
        cardThemeColor: '#1E293B',
      ),
    ]);

    final client = ApiClient(null);
    client.dio.httpClientAdapter = _FailingHttpClientAdapter(
      (opts) => DioException(
        requestOptions: opts,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: opts, statusCode: 401),
      ),
    );

    final service = RewardMaxApiService(
      client,
      localCache: cache,
      currentUidGetter: () => 'uid-alice',
    );

    expect(
      () => service.getMyCards(),
      throwsA(
        isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.unauthorized),
      ),
    );
  });
}
