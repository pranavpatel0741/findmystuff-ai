import 'package:flutter/material.dart';

import '../config/theme.dart';

/// A card on the landing and sign-in pages: nearly opaque white with a
/// hairline border and one soft shadow. Over the moving background it reads
/// like the frosted glass it replaces, without blurring what's behind it on
/// every frame (the reason those pages didn't scroll smoothly).
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppTheme.spaceXL),
    this.radius = AppTheme.radiusLG,
    this.constraints,
    this.raised = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final BoxConstraints? constraints;

  /// Lifted, as under a pointer: a warmer border and a deeper shadow.
  final bool raised;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    constraints: constraints,
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: raised
            ? AppTheme.primaryColor.withValues(alpha: 0.25)
            : AppTheme.textLight.withValues(alpha: 0.25),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: raised
              ? AppTheme.primaryColor.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.05),
          blurRadius: raised ? 22 : 14,
          offset: Offset(0, raised ? 10 : 6),
        ),
      ],
    ),
    child: child,
  );
}
