import 'dart:ui';

import 'package:flutter/material.dart';
import '../config/theme.dart';

/// Reusable feature card component
class FeatureCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color? iconColor;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.iconColor,
  });

  @override
  State<FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<FeatureCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = _isHovered
        ? AppTheme.primaryColor.withOpacity(0.25)
        : AppTheme.textLight.withOpacity(0.25);
    final shadowColor = _isHovered
        ? AppTheme.primaryColor.withOpacity(0.08)
        : Colors.black.withOpacity(0.05);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..translate(0.0, _isHovered ? -8.0 : 0.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: _isHovered ? 16 : 12,
              sigmaY: _isHovered ? 16 : 12,
            ),
            child: Container(
              padding: const EdgeInsets.all(AppTheme.spaceXL),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(_isHovered ? 0.78 : 0.72),
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                border: Border.all(
                  color: borderColor,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: shadowColor,
                    blurRadius: _isHovered ? 22 : 14,
                    offset: Offset(0, _isHovered ? 10 : 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          widget.iconColor ?? AppTheme.primaryColor,
                          (widget.iconColor ?? AppTheme.primaryColor)
                              .withOpacity(0.7),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    ),
                    child: Icon(
                      widget.icon,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceLG),
                  // Title
                  Text(
                    widget.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceSM),
                  // Description
                  Text(
                    widget.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Emoji-based feature card (alternative style)
class EmojiFeatureCard extends StatefulWidget {
  final String emoji;
  final String title;
  final String description;

  const EmojiFeatureCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.description,
  });

  @override
  State<EmojiFeatureCard> createState() => _EmojiFeatureCardState();
}

class _EmojiFeatureCardState extends State<EmojiFeatureCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = _isHovered
        ? AppTheme.primaryColor.withOpacity(0.25)
        : AppTheme.textLight.withOpacity(0.25);
    final shadowColor = _isHovered
        ? AppTheme.primaryColor.withOpacity(0.08)
        : Colors.black.withOpacity(0.05);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..translate(0.0, _isHovered ? -8.0 : 0.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: _isHovered ? 16 : 12,
              sigmaY: _isHovered ? 16 : 12,
            ),
            child: Container(
              padding: const EdgeInsets.all(AppTheme.spaceXL),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(_isHovered ? 0.78 : 0.72),
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                border: Border.all(
                  color: borderColor,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: shadowColor,
                    blurRadius: _isHovered ? 22 : 14,
                    offset: Offset(0, _isHovered ? 10 : 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Emoji
                  Text(
                    widget.emoji,
                    style: const TextStyle(fontSize: 48),
                  ),
                  const SizedBox(height: AppTheme.spaceLG),
                  // Title
                  Text(
                    widget.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceSM),
                  // Description
                  Text(
                    widget.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
