import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'brand_logo_avatar.dart';

/// Sleek metallic credit card visual tile enforcing the real ISO/IEC 7810 ID-1
/// credit card aspect ratio (85.60mm / 53.98mm = 1.586:1) with proportional
/// internal scaling via LayoutBuilder so text and icons adapt cleanly at any size.
class CreditCardVisual extends StatefulWidget {
  static const double isoAspectRatio = 1.586;

  final String bankName;
  final String? bankLogoUrl;
  final String cardName;
  final String themeHex;
  final double? creditLimit;
  final VoidCallback? onTap;
  final Widget? trailingAction;

  const CreditCardVisual({
    super.key,
    required this.bankName,
    required this.cardName,
    required this.themeHex,
    this.bankLogoUrl,
    this.creditLimit,
    this.onTap,
    this.trailingAction,
  });

  @override
  State<CreditCardVisual> createState() => _CreditCardVisualState();
}

class _CreditCardVisualState extends State<CreditCardVisual> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final base = AppTheme.parseHexColor(widget.themeHex);
    final deeper = Color.lerp(base, AppTheme.background, 0.48)!;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AspectRatio(
          aspectRatio: CreditCardVisual.isoAspectRatio,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : 300.0;
              final s = (w / 300.0).clamp(0.74, 1.18);

              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                padding: EdgeInsets.all(16 * s),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [base, deeper],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18 * s),
                  border: Border.all(
                    color: _hovered
                        ? Colors.white.withOpacity(0.32)
                        : Colors.white.withOpacity(0.14),
                  ),
                  boxShadow: _hovered
                      ? [
                          BoxShadow(
                            color: base.withOpacity(0.38),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ]
                      : const [],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        if (widget.bankLogoUrl != null &&
                            widget.bankLogoUrl!.isNotEmpty) ...[
                          BrandLogoAvatar(
                            imageUrl: widget.bankLogoUrl,
                            size: 24 * s,
                            borderRadius: 6 * s,
                          ),
                          SizedBox(width: 8 * s),
                        ],
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8 * s,
                                vertical: 3.5 * s,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.28),
                                borderRadius: BorderRadius.circular(8 * s),
                              ),
                              child: Text(
                                widget.bankName.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10 * s,
                                  letterSpacing: 0.6,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withOpacity(0.88),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 8 * s),
                        if (widget.trailingAction != null)
                          widget.trailingAction!
                        else
                          Icon(
                            Icons.wifi_rounded,
                            size: 16 * s,
                            color: Colors.white.withOpacity(0.65),
                          ),
                      ],
                    ),
                    Row(
                      children: [
                        Container(
                          width: 30 * s,
                          height: 21 * s,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAB308).withOpacity(0.26),
                            borderRadius: BorderRadius.circular(5 * s),
                            border: Border.all(
                              color: const Color(0xFFFACC15).withOpacity(0.55),
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (widget.creditLimit != null)
                          Text(
                            'Limit ${_formatCompact(widget.creditLimit!)}',
                            style: TextStyle(
                              fontSize: 11 * s,
                              color: Colors.white.withOpacity(0.76),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                    Flexible(
                      child: Text(
                        widget.cardName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15.5 * s,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  static String _formatCompact(double value) {
    if (value >= 100000) {
      return '${(value / 100000).toStringAsFixed(1)}L';
    }
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }
}
