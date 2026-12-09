import '../models/reward_max_models.dart';

/// In-memory interactive preview dataset used when exploring the UI without
/// live Firebase credentials, keeping all CRUD, search, and cache indicators working.
class DemoStore {
  final List<BankModel> banks = [
    const BankModel(bankId: 1, bankName: 'HDFC Bank'),
    const BankModel(bankId: 2, bankName: 'ICICI Bank'),
    const BankModel(bankId: 3, bankName: 'SBI Card'),
    const BankModel(bankId: 4, bankName: 'Axis Bank'),
    const BankModel(bankId: 5, bankName: 'American Express'),
    const BankModel(bankId: 6, bankName: 'Chase'),
  ];

  final List<CardModel> catalogCards = [
    const CardModel(
      cardId: 1,
      cardName: 'HDFC Infinia Metal',
      bankId: 1,
      bankName: 'HDFC Bank',
      cardThemeColor: '#1A1F36',
    ),
    const CardModel(
      cardId: 2,
      cardName: 'HDFC Millennia',
      bankId: 1,
      bankName: 'HDFC Bank',
      cardThemeColor: '#0F4C81',
    ),
    const CardModel(
      cardId: 3,
      cardName: 'ICICI Amazon Pay',
      bankId: 2,
      bankName: 'ICICI Bank',
      cardThemeColor: '#232F3E',
    ),
    const CardModel(
      cardId: 4,
      cardName: 'SBI Cashback',
      bankId: 3,
      bankName: 'SBI Card',
      cardThemeColor: '#1C4E80',
    ),
    const CardModel(
      cardId: 5,
      cardName: 'Axis Ace',
      bankId: 4,
      bankName: 'Axis Bank',
      cardThemeColor: '#6A1B4D',
    ),
    const CardModel(
      cardId: 6,
      cardName: 'Amex Membership Rewards',
      bankId: 5,
      bankName: 'American Express',
      cardThemeColor: '#1D6F72',
    ),
    const CardModel(
      cardId: 7,
      cardName: 'Chase Sapphire Preferred',
      bankId: 6,
      bankName: 'Chase',
      cardThemeColor: '#0D3B66',
    ),
  ];

  final List<UserCardModel> userCards = [
    const UserCardModel(
      cardId: 1,
      cardName: 'HDFC Infinia Metal',
      bankId: 1,
      bankName: 'HDFC Bank',
      cardThemeColor: '#1A1F36',
      creditLimit: 800000,
    ),
    const UserCardModel(
      cardId: 3,
      cardName: 'ICICI Amazon Pay',
      bankId: 2,
      bankName: 'ICICI Bank',
      cardThemeColor: '#232F3E',
      creditLimit: 350000,
    ),
    const UserCardModel(
      cardId: 4,
      cardName: 'SBI Cashback',
      bankId: 3,
      bankName: 'SBI Card',
      cardThemeColor: '#1C4E80',
      creditLimit: 250000,
    ),
  ];

  final List<CategoryModel> categories = [
    const CategoryModel(categoryId: 1, categoryName: 'Electronics'),
    const CategoryModel(categoryId: 2, categoryName: 'Dining & Food Delivery'),
    const CategoryModel(categoryId: 3, categoryName: 'Flights & Hotels'),
    const CategoryModel(categoryId: 4, categoryName: 'Groceries'),
    const CategoryModel(categoryId: 5, categoryName: 'Rides & Commute'),
  ];

  List<PlatformPreferenceModel> platformPreferences = [
    const PlatformPreferenceModel(
      platformId: 1,
      platformName: 'Amazon',
      isPreferred: true,
    ),
    const PlatformPreferenceModel(
      platformId: 2,
      platformName: 'Flipkart',
      isPreferred: true,
    ),
    const PlatformPreferenceModel(
      platformId: 3,
      platformName: 'Swiggy',
      isPreferred: true,
    ),
    const PlatformPreferenceModel(
      platformId: 4,
      platformName: 'Zomato',
      isPreferred: false,
    ),
    const PlatformPreferenceModel(
      platformId: 5,
      platformName: 'MakeMyTrip',
      isPreferred: true,
    ),
    const PlatformPreferenceModel(
      platformId: 6,
      platformName: 'Uber',
      isPreferred: false,
    ),
  ];

  final List<PlatformCategoryModel> platformCategories = const [
    PlatformCategoryModel(platformId: 1, categoryId: 1),
    PlatformCategoryModel(platformId: 1, categoryId: 4),
    PlatformCategoryModel(platformId: 2, categoryId: 1),
    PlatformCategoryModel(platformId: 3, categoryId: 2),
    PlatformCategoryModel(platformId: 4, categoryId: 2),
    PlatformCategoryModel(platformId: 5, categoryId: 3),
    PlatformCategoryModel(platformId: 6, categoryId: 5),
  ];

  RecommendationsResponseModel getRecommendations(int categoryId) {
    final category = categories.firstWhere(
      (c) => c.categoryId == categoryId,
      orElse: () => categories.first,
    );
    final preferredNames = platformPreferences
        .where((p) => p.isPreferred)
        .map((p) => p.platformName)
        .toSet();
    final ownedIds = userCards.map((c) => c.cardId).toSet();

    if (preferredNames.isEmpty || ownedIds.isEmpty) {
      return RecommendationsResponseModel(
        categoryId: category.categoryId,
        categoryName: category.categoryName,
        cacheHit: true,
        source: 'None',
        offers: const [],
        message: 'Select at least one card and preferred platform.',
      );
    }

    final expiry = DateTime.now().toUtc().add(const Duration(hours: 18));
    final allOffers = <OfferRecommendationModel>[
      OfferRecommendationModel(
        offerId: 101,
        categoryId: 1,
        categoryName: 'Electronics',
        platformId: 1,
        platformName: 'Amazon',
        cardId: 3,
        cardName: 'ICICI Amazon Pay',
        bankName: 'ICICI Bank',
        cardThemeColor: '#232F3E',
        discountDetails: 'Unlimited 5% back as Amazon Pay balance for Prime members on electronics.',
        expiryDate: expiry,
        sourceUrl: 'https://www.amazon.in',
      ),
      OfferRecommendationModel(
        offerId: 102,
        categoryId: 1,
        categoryName: 'Electronics',
        platformId: 2,
        platformName: 'Flipkart',
        cardId: 4,
        cardName: 'SBI Cashback',
        bankName: 'SBI Card',
        cardThemeColor: '#1C4E80',
        discountDetails: 'Flat 5% cashback on online merchant transactions up to ₹5,000/month.',
        expiryDate: expiry,
        sourceUrl: 'https://www.sbicard.com',
      ),
      OfferRecommendationModel(
        offerId: 103,
        categoryId: 2,
        categoryName: 'Dining & Food Delivery',
        platformId: 3,
        platformName: 'Swiggy',
        cardId: 1,
        cardName: 'HDFC Infinia Metal',
        bankName: 'HDFC Bank',
        cardThemeColor: '#1A1F36',
        discountDetails: 'Up to 16.5% reward return via SmartBuy Swiggy vouchers + dining privileges.',
        expiryDate: expiry,
        sourceUrl: 'https://offers.smartbuy.hdfcbank.com',
      ),
      OfferRecommendationModel(
        offerId: 104,
        categoryId: 3,
        categoryName: 'Flights & Hotels',
        platformId: 5,
        platformName: 'MakeMyTrip',
        cardId: 1,
        cardName: 'HDFC Infinia Metal',
        bankName: 'HDFC Bank',
        cardThemeColor: '#1A1F36',
        discountDetails: '5X–10X Reward Points (~16%–33% value back) on flights and hotel bookings.',
        expiryDate: expiry,
        sourceUrl: 'https://offers.smartbuy.hdfcbank.com',
      ),
      OfferRecommendationModel(
        offerId: 105,
        categoryId: 4,
        categoryName: 'Groceries',
        platformId: 1,
        platformName: 'Amazon',
        cardId: 3,
        cardName: 'ICICI Amazon Pay',
        bankName: 'ICICI Bank',
        cardThemeColor: '#232F3E',
        discountDetails: '5% instant cashback on Amazon Fresh orders with zero minimum cap.',
        expiryDate: expiry,
        sourceUrl: 'https://www.amazon.in/fresh',
      ),
    ];

    final matched = allOffers
        .where((o) =>
            o.categoryId == category.categoryId &&
            preferredNames.contains(o.platformName) &&
            ownedIds.contains(o.cardId))
        .toList();

    final cacheHit = category.categoryId % 2 == 1;
    return RecommendationsResponseModel(
      categoryId: category.categoryId,
      categoryName: category.categoryName,
      cacheHit: cacheHit,
      source: cacheHit ? 'DatabaseCache' : 'GeminiAI',
      offers: matched,
      message: matched.isEmpty
          ? 'No active offers matched your selected platforms and cards for ${category.categoryName}.'
          : null,
    );
  }
}
