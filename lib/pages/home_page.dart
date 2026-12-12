import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/layout/responsive_layout.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';
import '../widgets/credit_card_visual.dart';
import '../widgets/offer_visual_card.dart';
import '../widgets/service_error_view.dart';
import 'adaptive_shell.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screen = ResponsiveBreakpoints.of(context);
    final banksAsync = ref.watch(banksProvider);
    final userCardsAsync = ref.watch(userCardsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final prefsAsync = ref.watch(platformPreferencesProvider);
    final selectedCategoryId = ref.watch(selectedCategoryIdProvider);
    final recommendationsAsync = ref.watch(recommendationsProvider);

    final bankLogoById = <int, String?>{
      for (final b in banksAsync.valueOrNull ?? const []) b.bankId: b.bankLogoUrl,
    };

    final ownedCount = userCardsAsync.valueOrNull?.length ?? 0;
    final preferredCount =
        prefsAsync.valueOrNull?.where((p) => p.isPreferred).length ?? 0;
    final offerCount = recommendationsAsync.valueOrNull?.offers.length ?? 0;

    final primaryError = userCardsAsync.error ??
        categoriesAsync.error ??
        recommendationsAsync.error ??
        prefsAsync.error;

    void refreshAll() {
      ref.read(offlineNoticeProvider.notifier).clear();
      ref.invalidate(banksProvider);
      ref.invalidate(userCardsProvider);
      ref.invalidate(categoriesProvider);
      ref.invalidate(platformPreferencesProvider);
      ref.invalidate(recommendationsProvider);
    }

    if (primaryError != null &&
        userCardsAsync.valueOrNull == null &&
        categoriesAsync.valueOrNull == null) {
      return RefreshIndicator(
        color: AppTheme.accentEmerald,
        onRefresh: () async => refreshAll(),
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: screen == ScreenSize.mobile ? 16 : 28,
            vertical: screen == ScreenSize.mobile ? 24 : 48,
          ),
          children: [
            MaxWidthContainer(
              child: ServiceErrorView(
                error: primaryError,
                onRetry: refreshAll,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppTheme.accentEmerald,
      onRefresh: () async {
        ref.read(offlineNoticeProvider.notifier).clear();
        ref.invalidate(userCardsProvider);
        ref.invalidate(categoriesProvider);
        ref.invalidate(platformPreferencesProvider);
        ref.invalidate(recommendationsProvider);
      },
      child: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: screen == ScreenSize.mobile ? 16 : 28,
          vertical: screen == ScreenSize.mobile ? 12 : 28,
        ),
        children: [
          MaxWidthContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (screen != ScreenSize.mobile) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dashboard',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Real-time reward recommendations tailored to your cards and platforms.',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          ref.read(offlineNoticeProvider.notifier).clear();
                          ref.invalidate(recommendationsProvider);
                        },
                        icon: const Icon(Icons.refresh_rounded, size: 17),
                        label: const Text('Refresh Offers'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                ],

                // Responsive KPI Summary Strip
                ResponsiveGrid(
                  maxColumns: 3,
                  minTileWidth: 210,
                  spacing: 12,
                  children: [
                    _StatPill(
                      icon: Icons.credit_card_rounded,
                      label: 'Owned Cards',
                      value: '$ownedCount',
                      onTap: () =>
                          ref.read(activeTabProvider.notifier).state = 1,
                    ),
                    _StatPill(
                      icon: Icons.storefront_rounded,
                      label: 'Preferred Platforms',
                      value: '$preferredCount',
                      onTap: () =>
                          ref.read(activeTabProvider.notifier).state = 3,
                    ),
                    _StatPill(
                      icon: Icons.auto_awesome_rounded,
                      label: 'Matched Offers',
                      value: '$offerCount',
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Owned Cards Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Your Card Wallet',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          ref.read(activeTabProvider.notifier).state = 1,
                      icon: const Icon(Icons.tune_rounded, size: 16),
                      label: const Text('Manage'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                userCardsAsync.when(
                  data: (cards) {
                    if (cards.isEmpty) {
                      return _EmptyStateCard(
                        icon: Icons.add_card_rounded,
                        title: 'Your wallet is empty',
                        subtitle:
                            'Add your credit cards so Reward Max can match offers.',
                        actionLabel: 'Add Cards',
                        onAction: () =>
                            ref.read(activeTabProvider.notifier).state = 1,
                      );
                    }
                    if (screen == ScreenSize.mobile) {
                      return SizedBox(
                        height: 178,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: cards.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (_, idx) => SizedBox(
                            width: 282,
                            child: CreditCardVisual(
                              bankName: cards[idx].bankName,
                              bankLogoUrl: bankLogoById[cards[idx].bankId],
                              cardName: cards[idx].cardName,
                              themeHex: cards[idx].cardThemeColor,
                              creditLimit: cards[idx].creditLimit,
                            ),
                          ),
                        ),
                      );
                    }
                    return ResponsiveGrid(
                      maxColumns: 3,
                      minTileWidth: 275,
                      spacing: 14,
                      children: cards
                          .map(
                            (c) => CreditCardVisual(
                              bankName: c.bankName,
                              bankLogoUrl: bankLogoById[c.bankId],
                              cardName: c.cardName,
                              themeHex: c.cardThemeColor,
                              creditLimit: c.creditLimit,
                            ),
                          )
                          .toList(),
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, _) => ServiceErrorView(
                    error: err,
                    onRetry: () => ref.invalidate(userCardsProvider),
                  ),
                ),
                const SizedBox(height: 30),

                // Spend Categories Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Spend Category',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          ref.read(activeTabProvider.notifier).state = 2,
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('Explore All'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                categoriesAsync.when(
                  data: (categories) {
                    if (categories.isEmpty) {
                      return const Text(
                        'No categories available.',
                        style: TextStyle(color: AppTheme.textSecondary),
                      );
                    }
                    final activeId =
                        selectedCategoryId ?? categories.first.categoryId;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((category) {
                        final selected = category.categoryId == activeId;
                        return ChoiceChip(
                          label: Text(category.categoryName),
                          selected: selected,
                          onSelected: (_) {
                            ref.read(selectedCategoryIdProvider.notifier).state =
                                category.categoryId;
                          },
                        );
                      }).toList(),
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (err, _) => ServiceErrorView(
                    error: err,
                    onRetry: () => ref.invalidate(categoriesProvider),
                  ),
                ),
                const SizedBox(height: 28),

                // Best Offers Section
                recommendationsAsync.when(
                  data: (response) {
                    if (response == null) return const SizedBox.shrink();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Best Offers • ${response.categoryName}',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                              ),
                            ),
                            if (response.offers.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: response.cacheHit
                                      ? AppTheme.accentEmerald
                                          .withOpacity(0.14)
                                      : AppTheme.accentIndigo
                                          .withOpacity(0.16),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  response.cacheHit
                                      ? 'DB TTL Cache • 0 AI calls'
                                      : 'Gemini AI • Cached 24h',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: response.cacheHit
                                        ? AppTheme.accentEmerald
                                        : AppTheme.accentIndigo,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (response.offers.isEmpty)
                          _EmptyStateCard(
                            icon: Icons.auto_awesome_outlined,
                            title: 'No offers for ${response.categoryName}',
                            subtitle: response.message ??
                                'Try selecting another category or enabling more preferred platforms.',
                            actionLabel: 'Platform Preferences',
                            onAction: () =>
                                ref.read(activeTabProvider.notifier).state = 3,
                          )
                        else
                          ResponsiveGrid(
                            maxColumns: 3,
                            minTileWidth: 280,
                            spacing: 14,
                            children: response.offers
                                .map((offer) => OfferVisualCard(offer: offer))
                                .toList(),
                          ),
                      ],
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, _) => ServiceErrorView(
                    error: err,
                    onRetry: () => ref.invalidate(recommendationsProvider),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _StatPill({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppTheme.accentEmerald.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 19, color: AppTheme.accentEmerald),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppTheme.textSecondary,
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyStateCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                Icon(icon, size: 32, color: AppTheme.textSecondary),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: onAction,
                    child: Text(actionLabel!),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
