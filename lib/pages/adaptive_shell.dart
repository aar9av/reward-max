import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/layout/responsive_layout.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';
import 'add_search_card_page.dart';
import 'add_search_category_page.dart';
import 'home_page.dart';
import 'platform_preferences_page.dart';

final activeTabProvider = StateProvider<int>((ref) => 0);

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

const _navItems = <_NavItem>[
  _NavItem(
    label: 'Dashboard',
    icon: Icons.space_dashboard_outlined,
    activeIcon: Icons.space_dashboard_rounded,
  ),
  _NavItem(
    label: 'My Cards',
    icon: Icons.credit_card_outlined,
    activeIcon: Icons.credit_card_rounded,
  ),
  _NavItem(
    label: 'Categories',
    icon: Icons.category_outlined,
    activeIcon: Icons.category_rounded,
  ),
  _NavItem(
    label: 'Platforms',
    icon: Icons.storefront_outlined,
    activeIcon: Icons.storefront_rounded,
  ),
];

/// Responsive navigation shell:
/// - Mobile (<640px): Bottom NavigationBar
/// - Tablet (640..1039px): Compact NavigationRail
/// - Desktop/Web (>=1040px): Persistent minimalist dark Sidebar
class AdaptiveShell extends ConsumerWidget {
  const AdaptiveShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<OfflineNotice?>(offlineNoticeProvider, (prev, next) {
      if (next == null || next.sequence == prev?.sequence) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger == null) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  size: 18,
                  color: AppTheme.accentAmber,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(next.message)),
              ],
            ),
            duration: const Duration(seconds: 4),
          ),
        );
    });

    final activeIndex = ref.watch(activeTabProvider);
    final screen = ResponsiveBreakpoints.of(context);
    final isDemo = ref.watch(demoModeProvider);
    final firebaseUser = ref.watch(authStateProvider).valueOrNull;

    final pages = const <Widget>[
      HomePage(),
      AddSearchCardPage(),
      AddSearchCategoryPage(),
      PlatformPreferencesPage(),
    ];

    Future<void> signOut() async {
      if (isDemo) {
        ref.read(demoModeProvider.notifier).state = false;
      } else {
        await ref.read(authServiceProvider).signOut();
      }
      ref.read(offlineNoticeProvider.notifier).clear();
      ref.read(selectedCategoryIdProvider.notifier).state = null;
      ref.invalidate(userCardsProvider);
      ref.invalidate(platformPreferencesProvider);
      ref.invalidate(recommendationsProvider);
      ref.read(activeTabProvider.notifier).state = 0;
    }

    if (screen == ScreenSize.mobile) {
      return Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppTheme.accentEmerald.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: AppTheme.accentEmerald,
                ),
              ),
              const SizedBox(width: 10),
              Text(_navItems[activeIndex].label),
            ],
          ),
          actions: [
            if (isDemo)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentIndigo.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Demo',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.accentIndigo,
                  ),
                ),
              ),
            IconButton(
              tooltip: 'Sign Out',
              icon: const Icon(Icons.logout_rounded, size: 20),
              onPressed: signOut,
            ),
          ],
        ),
        body: IndexedStack(index: activeIndex, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: activeIndex,
          onDestinationSelected: (idx) =>
              ref.read(activeTabProvider.notifier).state = idx,
          destinations: _navItems
              .map(
                (item) => NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.activeIcon),
                  label: item.label,
                ),
              )
              .toList(),
        ),
      );
    }

    if (screen == ScreenSize.tablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              backgroundColor: AppTheme.sidebar,
              selectedIndex: activeIndex,
              onDestinationSelected: (idx) =>
                  ref.read(activeTabProvider.notifier).state = idx,
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppTheme.accentEmerald.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppTheme.accentEmerald,
                    size: 20,
                  ),
                ),
              ),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: IconButton(
                      tooltip: 'Sign Out',
                      icon: const Icon(Icons.logout_rounded),
                      onPressed: signOut,
                    ),
                  ),
                ),
              ),
              destinations: _navItems
                  .map(
                    (item) => NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.activeIcon),
                      label: Text(item.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: SafeArea(
                child: IndexedStack(index: activeIndex, children: pages),
              ),
            ),
          ],
        ),
      );
    }

    // Desktop & Web wide layout
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 244,
            color: AppTheme.sidebar,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppTheme.accentEmerald.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppTheme.accentEmerald.withOpacity(0.35),
                          ),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: AppTheme.accentEmerald,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reward Max',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            'AI Card Optimizer',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _navItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (_, idx) {
                      final item = _navItems[idx];
                      final selected = idx == activeIndex;
                      return Material(
                        color: selected
                            ? AppTheme.accentEmerald.withOpacity(0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () =>
                              ref.read(activeTabProvider.notifier).state = idx,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  selected ? item.activeIcon : item.icon,
                                  size: 20,
                                  color: selected
                                      ? AppTheme.accentEmerald
                                      : AppTheme.textSecondary,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: selected
                                        ? AppTheme.textPrimary
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 17,
                        backgroundColor: AppTheme.surfaceElevated,
                        backgroundImage: firebaseUser?.photoURL != null
                            ? NetworkImage(firebaseUser!.photoURL!)
                            : null,
                        child: firebaseUser?.photoURL == null
                            ? const Icon(
                                Icons.person_outline_rounded,
                                size: 18,
                                color: AppTheme.accentEmerald,
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isDemo
                                  ? 'Demo Workspace'
                                  : (firebaseUser?.displayName ?? 'Member'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              isDemo ? 'Interactive Preview' : 'Firebase JWT',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Sign Out',
                        icon: const Icon(
                          Icons.logout_rounded,
                          size: 18,
                          color: AppTheme.textSecondary,
                        ),
                        onPressed: signOut,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: IndexedStack(index: activeIndex, children: pages),
          ),
        ],
      ),
    );
  }
}
