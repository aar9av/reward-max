import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/layout/responsive_layout.dart';
import '../core/theme/app_theme.dart';
import '../models/reward_max_models.dart';
import '../providers/app_providers.dart';
import '../widgets/brand_logo_avatar.dart';
import '../widgets/service_error_view.dart';

class PlatformPreferencesPage extends ConsumerStatefulWidget {
  const PlatformPreferencesPage({super.key});

  @override
  ConsumerState<PlatformPreferencesPage> createState() =>
      _PlatformPreferencesPageState();
}

class _PlatformPreferencesPageState
    extends ConsumerState<PlatformPreferencesPage> {
  Map<int, PlatformPreferenceModel>? _draftById;
  int? _selectedCategoryId;
  String _searchQuery = '';
  bool _isSaving = false;

  Future<void> _save() async {
    final draft = _draftById;
    if (draft == null) return;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(platformPreferencesProvider.notifier)
          .savePreferences(draft.values.toList());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Platform preferences updated.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save preferences: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _togglePlatform(int platformId, bool value) {
    final draft = _draftById;
    if (draft == null) return;
    final current = draft[platformId];
    if (current == null) return;
    setState(() {
      draft[platformId] = current.copyWith(isPreferred: value);
    });
  }

  void _setCategorySelection(List<int> platformIds, bool selectAll) {
    final draft = _draftById;
    if (draft == null) return;
    setState(() {
      for (final id in platformIds) {
        final current = draft[id];
        if (current != null) {
          draft[id] = current.copyWith(isPreferred: selectAll);
        }
      }
    });
  }

  String? _normalizeLogoInput(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://t2.gstatic.com/faviconV2?client=SOCIAL&type=FAVICON&fallback_opts=TYPE,SIZE,URL&url=https://$trimmed&size=128';
  }

  Future<void> _showCreatePlatformDialog() async {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final logoController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        bool isSubmitting = false;
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return Dialog(
              backgroundColor: AppTheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppTheme.border),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Add New Platform',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'AI checks for duplicates, finds its logo, and maps matching categories automatically.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Platform Name',
                          hintText: 'e.g. Ownly, District, Tata Cliq',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descController,
                        decoration: const InputDecoration(
                          labelText: 'What does it do? (Optional)',
                          hintText: 'e.g. food delivery by Rapido',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: logoController,
                        decoration: const InputDecoration(
                          labelText: 'Website or Logo URL (Optional)',
                          hintText: 'Leave blank — AI auto-finds platform logo',
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: isSubmitting
                                ? null
                                : () async {
                                    final name = nameController.text.trim();
                                    if (name.length < 2) return;
                                    setDialogState(() => isSubmitting = true);
                                    try {
                                      final logoUrl = _normalizeLogoInput(
                                        logoController.text,
                                      );
                                      PlatformCreatedModel created;
                                      if (ref.read(demoModeProvider)) {
                                        final store =
                                            ref.read(demoStoreProvider);
                                        final exists = store.platformPreferences
                                            .any(
                                          (p) =>
                                              p.platformName.toLowerCase() ==
                                              name.toLowerCase(),
                                        );
                                        if (exists) {
                                          throw const ApiException(
                                            'A matching platform already exists.',
                                            statusCode: 409,
                                          );
                                        }
                                        final newId =
                                            store.platformPreferences.length +
                                                1;
                                        final pref = PlatformPreferenceModel(
                                          platformId: newId,
                                          platformName: name,
                                          platformImageUrl: logoUrl,
                                          isPreferred: true,
                                        );
                                        store.platformPreferences.add(pref);
                                        created = PlatformCreatedModel(
                                          platformId: newId,
                                          platformName: name,
                                          platformImageUrl: logoUrl,
                                          categoryIds: [
                                            store.categories.first.categoryId
                                          ],
                                          categoryNames: [
                                            store.categories.first.categoryName
                                          ],
                                        );
                                      } else {
                                        created = await ref
                                            .read(apiServiceProvider)
                                            .createPlatform(
                                              platformName: name,
                                              platformImageUrl: logoUrl,
                                              description: descController.text,
                                            );
                                      }

                                      setState(() {
                                        _draftById ??= {};
                                        _draftById![created.platformId] =
                                            PlatformPreferenceModel(
                                          platformId: created.platformId,
                                          platformName: created.platformName,
                                          platformImageUrl:
                                              created.platformImageUrl,
                                          isPreferred: true,
                                        );
                                      });

                                      ref.invalidate(
                                          platformPreferencesProvider);
                                      ref.invalidate(
                                          platformCategoriesProvider);

                                      if (ctx.mounted) {
                                        Navigator.pop(ctx);
                                      }
                                      if (!mounted) return;
                                      final catSummary =
                                          created.categoryNames.isEmpty
                                              ? 'saved'
                                              : 'linked to ${created.categoryNames.join(', ')}';
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${created.platformName} added ($catSummary).',
                                          ),
                                        ),
                                      );
                                    } catch (e) {
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(content: Text(e.toString())),
                                      );
                                    } finally {
                                      if (ctx.mounted) {
                                        setDialogState(
                                            () => isSubmitting = false);
                                      }
                                    }
                                  },
                            child: Text(
                              isSubmitting
                                  ? 'Validating with AI...'
                                  : 'Create Platform',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = ResponsiveBreakpoints.of(context);
    final prefsAsync = ref.watch(platformPreferencesProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final mappingsAsync = ref.watch(platformCategoriesProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: prefsAsync.when(
        data: (prefs) {
          _draftById ??= {for (final p in prefs) p.platformId: p};
          // Merge any newly added backend platforms into existing draft cleanly
          for (final p in prefs) {
            _draftById!.putIfAbsent(p.platformId, () => p);
          }

          final draftMap = _draftById!;
          final categories = categoriesAsync.valueOrNull ?? const [];
          final mappings = mappingsAsync.valueOrNull ?? const [];

          final categoryPlatformsMap = <int, List<PlatformPreferenceModel>>{};
          final categorizedPlatformIds = <int>{};

          for (final mapping in mappings) {
            final platform = draftMap[mapping.platformId];
            if (platform == null) continue;
            categorizedPlatformIds.add(platform.platformId);
            categoryPlatformsMap
                .putIfAbsent(mapping.categoryId, () => [])
                .add(platform);
          }

          final sections = <_CategorySection>[];
          for (final cat in categories) {
            if (_selectedCategoryId != null &&
                cat.categoryId != _selectedCategoryId) {
              continue;
            }
            final items = (categoryPlatformsMap[cat.categoryId] ?? const [])
                .where(
                  (p) =>
                      _searchQuery.isEmpty ||
                      p.platformName.toLowerCase().contains(_searchQuery),
                )
                .toList()
              ..sort((a, b) => a.platformName.compareTo(b.platformName));

            if (items.isNotEmpty) {
              sections.add(
                _CategorySection(
                  categoryName: cat.categoryName,
                  platforms: items,
                ),
              );
            }
          }

          if (_selectedCategoryId == null) {
            final uncategorized = draftMap.values
                .where(
                  (p) =>
                      !categorizedPlatformIds.contains(p.platformId) &&
                      (_searchQuery.isEmpty ||
                          p.platformName.toLowerCase().contains(_searchQuery)),
                )
                .toList()
              ..sort((a, b) => a.platformName.compareTo(b.platformName));
            if (uncategorized.isNotEmpty) {
              sections.add(
                _CategorySection(
                  categoryName: 'Other Platforms',
                  platforms: uncategorized,
                ),
              );
            }
          }

          final totalSelected =
              draftMap.values.where((p) => p.isPreferred).length;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal: screen == ScreenSize.mobile ? 16 : 28,
                    vertical: screen == ScreenSize.mobile ? 12 : 28,
                  ),
                  children: [
                    MaxWidthContainer(
                      maxWidth: 1080,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (screen != ScreenSize.mobile) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Platform Preferences',
                                        style: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Organized by category so you only pick the merchants you actually use.',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                OutlinedButton.icon(
                                  onPressed: _showCreatePlatformDialog,
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: const Text('New Platform'),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentEmerald
                                        .withOpacity(0.14),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '$totalSelected selected',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.accentEmerald,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 460),
                                  child: TextField(
                                    onChanged: (val) => setState(
                                      () => _searchQuery =
                                          val.trim().toLowerCase(),
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: 'Filter platforms...',
                                      prefixIcon: Icon(Icons.search_rounded),
                                    ),
                                  ),
                                ),
                              ),
                              if (screen == ScreenSize.mobile) ...[
                                const SizedBox(width: 10),
                                SizedBox(
                                  height: 48,
                                  child: OutlinedButton.icon(
                                    onPressed: _showCreatePlatformDialog,
                                    icon:
                                        const Icon(Icons.add_rounded, size: 18),
                                    label: const Text('Add'),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ChoiceChip(
                                label: const Text('All Categories'),
                                selected: _selectedCategoryId == null,
                                onSelected: (_) =>
                                    setState(() => _selectedCategoryId = null),
                              ),
                              ...categories.map(
                                (cat) => ChoiceChip(
                                  label: Text(cat.categoryName),
                                  selected:
                                      _selectedCategoryId == cat.categoryId,
                                  onSelected: (_) => setState(
                                    () => _selectedCategoryId = cat.categoryId,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if (sections.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 40),
                              child: Center(
                                child: Text(
                                  'No platforms match your filter.',
                                  style:
                                      TextStyle(color: AppTheme.textSecondary),
                                ),
                              ),
                            )
                          else
                            ...sections.map((section) {
                              final ids = section.platforms
                                  .map((p) => p.platformId)
                                  .toList();
                              final selectedInCat = section.platforms
                                  .where((p) => p.isPreferred)
                                  .length;
                              final allSelected =
                                  selectedInCat == section.platforms.length;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  section.categoryName,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                '$selectedInCat/${section.platforms.length}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppTheme.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              _setCategorySelection(
                                            ids,
                                            !allSelected,
                                          ),
                                          child: Text(
                                            allSelected
                                                ? 'Clear'
                                                : 'Select All',
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ResponsiveGrid(
                                      maxColumns: 3,
                                      minTileWidth: 255,
                                      spacing: 12,
                                      children: section.platforms.map((item) {
                                        return Card(
                                          child: SwitchListTile(
                                            activeColor: AppTheme.accentEmerald,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 4,
                                            ),
                                            secondary: BrandLogoAvatar(
                                              imageUrl: item.platformImageUrl,
                                              fallbackIcon:
                                                  Icons.storefront_rounded,
                                              size: 36,
                                              borderRadius: 10,
                                            ),
                                            title: Text(
                                              item.platformName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14,
                                              ),
                                            ),
                                            subtitle: Text(
                                              item.isPreferred
                                                  ? 'Preferred'
                                                  : 'Ignored',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: item.isPreferred
                                                    ? AppTheme.accentEmerald
                                                    : AppTheme.textSecondary,
                                              ),
                                            ),
                                            value: item.isPreferred,
                                            onChanged: (value) =>
                                                _togglePlatform(
                                              item.platformId,
                                              value,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          const SizedBox(height: 72),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screen == ScreenSize.mobile ? 16 : 28,
                  vertical: 14,
                ),
                decoration: const BoxDecoration(
                  color: AppTheme.sidebar,
                  border: Border(top: BorderSide(color: AppTheme.border)),
                ),
                child: MaxWidthContainer(
                  maxWidth: 1080,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$totalSelected platforms selected',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      SizedBox(
                        width: screen == ScreenSize.mobile ? 170 : 210,
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed: _isSaving ? null : _save,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.check_rounded, size: 18),
                          label: Text(
                            _isSaving ? 'Saving...' : 'Save Preferences',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Padding(
          padding: const EdgeInsets.all(24),
          child: ServiceErrorView(
            error: err,
            onRetry: () {
              ref.invalidate(platformPreferencesProvider);
              ref.invalidate(platformCategoriesProvider);
            },
          ),
        ),
      ),
    );
  }
}

class _CategorySection {
  final String categoryName;
  final List<PlatformPreferenceModel> platforms;

  const _CategorySection({
    required this.categoryName,
    required this.platforms,
  });
}
