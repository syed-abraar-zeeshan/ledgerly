import 'package:flutter/material.dart';

import 'package:ledgerly/app/theme/app_radius.dart';
import 'package:ledgerly/app/theme/app_spacing.dart';

class BaseCard extends StatelessWidget {
  const BaseCard({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
    this.borderRadius,
    this.onTap,
    this.border,
  });

  // Card content
  final Widget child;

  // Optional customization
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final double? borderRadius;
  final VoidCallback? onTap;
  final BorderSide? border;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Use the default radius when no custom radius is provided.
    final radius = borderRadius ?? AppRadius.md;

    // Card container
    final card = Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(radius),
        border: border == null ? null : Border.fromBorderSide(border!),
      ),
      child: child,
    );

    // Return a non-clickable card when onTap is not provided.
    if (onTap == null) {
      return card;
    }

    // Make the card interactive when onTap is provided.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: card,
    );
  }
}
