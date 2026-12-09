import 'package:flutter/material.dart';

enum ScreenSize { mobile, tablet, desktop }

class ResponsiveBreakpoints {
  ResponsiveBreakpoints._();

  static const double tabletMin = 640;
  static const double desktopMin = 1040;
  static const double maxContentWidth = 1180;

  static ScreenSize of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= desktopMin) return ScreenSize.desktop;
    if (width >= tabletMin) return ScreenSize.tablet;
    return ScreenSize.mobile;
  }

  static int gridColumns(
    double availableWidth, {
    int maxColumns = 3,
    double minTileWidth = 260,
    double spacing = 14,
  }) {
    if (availableWidth <= minTileWidth) return 1;
    final fit = ((availableWidth + spacing) / (minTileWidth + spacing)).floor();
    return fit.clamp(1, maxColumns);
  }
}

/// Constrains page content on wide displays (Web / Windows) so cards and forms
/// maintain balanced proportions instead of stretching across the viewport.
class MaxWidthContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  const MaxWidthContainer({
    super.key,
    required this.child,
    this.maxWidth = ResponsiveBreakpoints.maxContentWidth,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// Renders children in a fluid grid computed from available width and `minTileWidth`
/// so cards never become squished or over-stretched as the viewport resizes.
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final int maxColumns;
  final double minTileWidth;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.spacing = 14,
    this.maxColumns = 3,
    this.minTileWidth = 260,
  });

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = ResponsiveBreakpoints.gridColumns(
          constraints.maxWidth,
          maxColumns: maxColumns,
          minTileWidth: minTileWidth,
          spacing: spacing,
        );
        if (cols <= 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1) SizedBox(height: spacing),
              ],
            ],
          );
        }

        final itemWidth =
            (constraints.maxWidth - (spacing * (cols - 1))) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: children
              .map((child) => SizedBox(width: itemWidth, child: child))
              .toList(),
        );
      },
    );
  }
}
