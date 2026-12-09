import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/layout/responsive_layout.dart';
import '../core/theme/app_theme.dart';
import '../models/reward_max_models.dart';
import '../providers/app_providers.dart';
import '../widgets/brand_logo_avatar.dart';
import '../widgets/credit_card_visual.dart';
import '../widgets/service_error_view.dart';

class AddSearchCardPage extends ConsumerStatefulWidget {
  const AddSearchCardPage({super.key});

  @override
  ConsumerState<AddSearchCardPage> createState() => _AddSearchCardPageState();
}

class _AddSearchCardPageState extends ConsumerState<AddSearchCardPage> {
  final _searchController = TextEditingController();
  int? _selectedBankId;
  List<CardModel> _searchResults = [];
  bool _isLoading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(_runSearch);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final isDemo = ref.read(demoModeProvider);
      final q = _searchController.text.trim().toLowerCase();

      List<CardModel> results;
      if (isDemo) {
        final store = ref.read(demoStoreProvider);
        results = store.catalogCards.where((c) {
          final bankMatch =
              _selectedBankId == null || c.bankId == _selectedBankId;
          final queryMatch = q.isEmpty ||
              c.cardName.toLowerCase().contains(q) ||
              c.bankName.toLowerCase().contains(q);
          return bankMatch && queryMatch;
        }).toList();
      } else {
        results = await ref.read(apiServiceProvider).searchCards(
              query: _searchController.text,
              bankId: _selectedBankId,
            );
      }

      if (mounted) {
        setState(() => _searchResults = results);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _promptAddUserCard(CardModel card) async {
    final limitController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text('Add ${card.cardName}'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: TextField(
            controller: limitController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Credit Limit (Optional)',
              hintText: 'e.g. 250000',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Add to Wallet'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final parsedLimit = double.tryParse(limitController.text.trim());

    try {
      await ref.read(userCardsProvider.notifier).addCard(
            card.cardId,
            creditLimit: parsedLimit,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${card.cardName} added to your wallet.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add card: $e')),
      );
    }
  }

  String? _normalizeLogoInput(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    // Treat plain domain like "sliceit.com" as favicon source
    return 'https://t2.gstatic.com/faviconV2?client=SOCIAL&type=FAVICON&fallback_opts=TYPE,SIZE,URL&url=https://$trimmed&size=128';
  }

  Future<BankModel?> _showCreateBankDialog() async {
    final bankNameController = TextEditingController();
    final logoController = TextEditingController();

    return showDialog<BankModel>(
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
                        'Add Issuing Bank',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Deduplicated via DB fuzzy match & Gemini AI before creation.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: bankNameController,
                        decoration: const InputDecoration(
                          labelText: 'Bank Name',
                          hintText: 'e.g. Slice Bank',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: logoController,
                        decoration: const InputDecoration(
                          labelText: 'Website or Logo URL (Optional)',
                          hintText: 'Leave blank — AI auto-finds bank logo',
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
                                    final name = bankNameController.text.trim();
                                    if (name.length < 2) return;
                                    setDialogState(() => isSubmitting = true);
                                    try {
                                      final logoUrl = _normalizeLogoInput(
                                        logoController.text,
                                      );
                                      BankModel created;
                                      if (ref.read(demoModeProvider)) {
                                        final store =
                                            ref.read(demoStoreProvider);
                                        final exists = store.banks.any(
                                          (b) =>
                                              b.bankName.toLowerCase() ==
                                              name.toLowerCase(),
                                        );
                                        if (exists) {
                                          throw const ApiException(
                                            'A matching bank already exists.',
                                            statusCode: 409,
                                          );
                                        }
                                        created = BankModel(
                                          bankId: store.banks.length + 1,
                                          bankName: name,
                                          bankLogoUrl: logoUrl,
                                        );
                                        store.banks.add(created);
                                      } else {
                                        created = await ref
                                            .read(apiServiceProvider)
                                            .createBank(
                                              bankName: name,
                                              bankLogoUrl: logoUrl,
                                            );
                                      }

                                      ref.invalidate(banksProvider);
                                      if (ctx.mounted) {
                                        Navigator.pop(ctx, created);
                                      }
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${created.bankName} added.',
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
                              isSubmitting ? 'Validating...' : 'Create Bank',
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

  Future<void> _showCreateCatalogCardDialog() async {
    List<BankModel> banks = List.of(await ref.read(banksProvider.future));
    if (!mounted || banks.isEmpty) return;

    final nameController = TextEditingController();
    int selectedBankId = _selectedBankId ?? banks.first.bankId;
    String selectedColor = '#1E1E2E';
    const palette = ['#1E1E2E', '#0F4C81', '#1D6F72', '#6A1B4D', '#232F3E'];

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        bool isSubmitting = false;
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final selectedBank = banks.firstWhere(
              (b) => b.bankId == selectedBankId,
              orElse: () => banks.first,
            );
            final previewName = nameController.text.trim().isEmpty
                ? 'Your New Card'
                : nameController.text.trim();

            return Dialog(
              backgroundColor: AppTheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppTheme.border),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Add New Card to Catalog',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Deduplicated via DB fuzzy match & Gemini AI before creation.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      CreditCardVisual(
                        bankName: selectedBank.bankName,
                        bankLogoUrl: selectedBank.bankLogoUrl,
                        cardName: previewName,
                        themeHex: selectedColor,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: selectedBank.bankId,
                              isExpanded: true,
                              dropdownColor: AppTheme.surfaceElevated,
                              decoration: const InputDecoration(
                                labelText: 'Issuing Bank',
                              ),
                              items: banks
                                  .map((b) => DropdownMenuItem(
                                        value: b.bankId,
                                        child: Text(
                                          b.bankName,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setDialogState(() => selectedBankId = val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final addedBank = await _showCreateBankDialog();
                                if (addedBank != null && ctx.mounted) {
                                  setDialogState(() {
                                    banks = [
                                      ...banks.where(
                                        (b) => b.bankId != addedBank.bankId,
                                      ),
                                      addedBank,
                                    ]..sort(
                                        (a, b) =>
                                            a.bankName.compareTo(b.bankName),
                                      );
                                    selectedBankId = addedBank.bankId;
                                  });
                                }
                              },
                              icon: const Icon(Icons.add_business_rounded,
                                  size: 16),
                              label: const Text('Bank'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: nameController,
                        onChanged: (_) => setDialogState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Card Name',
                          hintText: 'e.g. Slice Bank RuPay Credit Card',
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Theme Color',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: palette.map((hex) {
                          final active = hex == selectedColor;
                          return GestureDetector(
                            onTap: () =>
                                setDialogState(() => selectedColor = hex),
                            child: Container(
                              width: 32,
                              height: 32,
                              margin: const EdgeInsets.only(right: 10),
                              decoration: BoxDecoration(
                                color: AppTheme.parseHexColor(hex),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: active
                                      ? AppTheme.accentEmerald
                                      : AppTheme.border,
                                  width: active ? 2.5 : 1,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 22),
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
                                      CardModel created;
                                      if (ref.read(demoModeProvider)) {
                                        final store =
                                            ref.read(demoStoreProvider);
                                        final exists = store.catalogCards.any(
                                          (c) =>
                                              c.bankId == selectedBankId &&
                                              c.cardName.toLowerCase() ==
                                                  name.toLowerCase(),
                                        );
                                        if (exists) {
                                          throw const ApiException(
                                            'A matching card already exists.',
                                            statusCode: 409,
                                          );
                                        }
                                        created = CardModel(
                                          cardId: store.catalogCards.length + 1,
                                          cardName: name,
                                          bankId: selectedBankId,
                                          bankName: selectedBank.bankName,
                                          bankLogoUrl: selectedBank.bankLogoUrl,
                                          cardThemeColor: selectedColor,
                                        );
                                        store.catalogCards.add(created);
                                      } else {
                                        created = await ref
                                            .read(apiServiceProvider)
                                            .createCard(
                                              cardName: name,
                                              bankId: selectedBankId,
                                              cardThemeColor: selectedColor,
                                            );
                                      }

                                      if (ctx.mounted) {
                                        Navigator.pop(ctx);
                                      }
                                      if (!mounted) return;
                                      await _runSearch();
                                      await _promptAddUserCard(created);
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
                              isSubmitting ? 'Validating...' : 'Create Card',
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
    final banksAsync = ref.watch(banksProvider);
    final userCards = ref.watch(userCardsProvider).valueOrNull ?? const [];
    final ownedIds = userCards.map((c) => c.cardId).toSet();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.accentEmerald,
        foregroundColor: const Color(0xFF042F2E),
        onPressed: _showCreateCatalogCardDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Card'),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Add / Search Cards',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Tap a card to add it to your wallet, or add a missing bank/card.',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final added = await _showCreateBankDialog();
                          if (added != null && mounted) {
                            setState(() => _selectedBankId = added.bankId);
                            _runSearch();
                          }
                        },
                        icon: const Icon(Icons.add_business_rounded, size: 17),
                        label: const Text('Add Bank'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => _runSearch(),
                    decoration: InputDecoration(
                      hintText: 'Search cards or issuing banks...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _runSearch();
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                banksAsync.when(
                  data: (banks) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All Banks'),
                        selected: _selectedBankId == null,
                        onSelected: (_) {
                          setState(() => _selectedBankId = null);
                          _runSearch();
                        },
                      ),
                      ...banks.map(
                        (bank) => ChoiceChip(
                          avatar: bank.bankLogoUrl != null &&
                                  bank.bankLogoUrl!.isNotEmpty
                              ? BrandLogoAvatar(
                                  imageUrl: bank.bankLogoUrl,
                                  size: 20,
                                  borderRadius: 10,
                                )
                              : null,
                          label: Text(bank.bankName),
                          selected: _selectedBankId == bank.bankId,
                          onSelected: (_) {
                            setState(() => _selectedBankId = bank.bankId);
                            _runSearch();
                          },
                        ),
                      ),
                      if (screen == ScreenSize.mobile)
                        ActionChip(
                          avatar: const Icon(Icons.add_business_rounded, size: 16),
                          label: const Text('Add Bank'),
                          onPressed: () async {
                            final added = await _showCreateBankDialog();
                            if (added != null && mounted) {
                              setState(() => _selectedBankId = added.bankId);
                              _runSearch();
                            }
                          },
                        ),
                    ],
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 20),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: ServiceErrorView(
                      error: _error!,
                      onRetry: () {
                        ref.invalidate(banksProvider);
                        _runSearch();
                      },
                    ),
                  )
                else if (_searchResults.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        'No cards match your filter. Use + New Card to add one.',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                  )
                else
                  ResponsiveGrid(
                    maxColumns: 3,
                    minTileWidth: 275,
                    spacing: 14,
                    children: _searchResults.map((card) {
                      final isOwned = ownedIds.contains(card.cardId);
                      return CreditCardVisual(
                        bankName: card.bankName,
                        bankLogoUrl: card.bankLogoUrl,
                        cardName: card.cardName,
                        themeHex: card.cardThemeColor,
                        onTap: isOwned
                            ? () => ref
                                .read(userCardsProvider.notifier)
                                .removeCard(card.cardId)
                            : () => _promptAddUserCard(card),
                        trailingAction: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isOwned
                                ? AppTheme.accentEmerald.withOpacity(0.25)
                                : Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isOwned
                                    ? Icons.check_circle_rounded
                                    : Icons.add_rounded,
                                size: 14,
                                color: isOwned
                                    ? AppTheme.accentEmerald
                                    : Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isOwned ? 'Owned' : 'Add',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isOwned
                                      ? AppTheme.accentEmerald
                                      : Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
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
