import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/layout/responsive_layout.dart';
import '../core/theme/app_theme.dart';
import '../models/reward_max_models.dart';
import '../providers/app_providers.dart';
import '../widgets/service_error_view.dart';
import 'adaptive_shell.dart';

class AddSearchCategoryPage extends ConsumerStatefulWidget {
  const AddSearchCategoryPage({super.key});

  @override
  ConsumerState<AddSearchCategoryPage> createState() =>
      _AddSearchCategoryPageState();
}

class _AddSearchCategoryPageState extends ConsumerState<AddSearchCategoryPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showCreateCategoryDialog() async {
    final nameController = TextEditingController();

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
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Add Spending Category',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Checked against existing categories via fuzzy match & Gemini AI.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Category Name',
                          hintText: 'e.g. Fuel & EV Charging',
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
                                      CategoryModel created;
                                      if (ref.read(demoModeProvider)) {
                                        final store =
                                            ref.read(demoStoreProvider);
                                        final exists = store.categories.any(
                                          (c) =>
                                              c.categoryName.toLowerCase() ==
                                              name.toLowerCase(),
                                        );
                                        if (exists) {
                                          throw const ApiException(
                                            'A matching category already exists.',
                                            statusCode: 409,
                                          );
                                        }
                                        created = CategoryModel(
                                          categoryId:
                                              store.categories.length + 1,
                                          categoryName: name,
                                        );
                                        store.categories.add(created);
                                      } else {
                                        created = await ref
                                            .read(apiServiceProvider)
                                            .createCategory(categoryName: name);
                                      }

                                      ref.invalidate(categoriesProvider);
                                      ref
                                          .read(selectedCategoryIdProvider
                                              .notifier)
                                          .state = created.categoryId;
                                      if (ctx.mounted) {
                                        Navigator.pop(ctx);
                                      }
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${created.categoryName} created.',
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
                                  ? 'Validating...'
                                  : 'Create Category',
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
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedId = ref.watch(selectedCategoryIdProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.accentEmerald,
        foregroundColor: const Color(0xFF042F2E),
        onPressed: _showCreateCategoryDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Category'),
      ),
      body: ListView(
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
                  const Text(
                    'Add / Search Categories',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Select a spending category to view its best credit card offers on the Dashboard.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) =>
                        setState(() => _query = val.trim().toLowerCase()),
                    decoration: const InputDecoration(
                      hintText: 'Filter categories...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                categoriesAsync.when(
                  data: (categories) {
                    final filtered = _query.isEmpty
                        ? categories
                        : categories
                            .where(
                              (c) =>
                                  c.categoryName.toLowerCase().contains(_query),
                            )
                            .toList();

                    if (filtered.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text(
                            'No matching categories found.',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      );
                    }

                    return ResponsiveGrid(
                      maxColumns: 3,
                      spacing: 14,
                      children: filtered.map((category) {
                        final isSelected = category.categoryId == selectedId;
                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            ref
                                .read(selectedCategoryIdProvider.notifier)
                                .state = category.categoryId;
                            ref.read(activeTabProvider.notifier).state = 0;
                          },
                          child: Ink(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.accentEmerald
                                    : AppTheme.border,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentEmerald
                                        .withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.category_rounded,
                                    color: AppTheme.accentEmerald,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    category.categoryName,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Icon(
                                  isSelected
                                      ? Icons.check_circle_rounded
                                      : Icons.arrow_forward_ios_rounded,
                                  size: isSelected ? 20 : 14,
                                  color: isSelected
                                      ? AppTheme.accentEmerald
                                      : AppTheme.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, _) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: ServiceErrorView(
                      error: err,
                      onRetry: () => ref.invalidate(categoriesProvider),
                    ),
                  ),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
