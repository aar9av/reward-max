import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';

/// Displays a bank or merchant logo from `imageUrl`, routing through the backend
/// CORS-safe logo proxy on Flutter Web and falling back cleanly to `fallbackIcon`.
class BrandLogoAvatar extends StatelessWidget {
  final String? imageUrl;
  final IconData fallbackIcon;
  final double size;
  final double borderRadius;
  final Color? backgroundColor;

  const BrandLogoAvatar({
    super.key,
    required this.imageUrl,
    this.fallbackIcon = Icons.account_balance_rounded,
    this.size = 32,
    this.borderRadius = 8,
    this.backgroundColor,
  });

  String? _resolveUrl() {
    final raw = imageUrl?.trim();
    if (raw == null || raw.isEmpty) return null;
    if (kIsWeb) {
      return '${AppConfig.apiBaseUrl}/api/logos/proxy?url=${Uri.encodeComponent(raw)}';
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final resolved = _resolveUrl();
    final bg = backgroundColor ?? Colors.white.withOpacity(0.92);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: resolved != null ? bg : AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppTheme.border.withOpacity(0.6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: resolved == null
          ? Icon(fallbackIcon, size: size * 0.56, color: AppTheme.accentEmerald)
          : Padding(
              padding: EdgeInsets.all(size * 0.14),
              child: Image.network(
                resolved,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  fallbackIcon,
                  size: size * 0.56,
                  color: AppTheme.accentEmerald,
                ),
              ),
            ),
    );
  }
}
