import 'package:flutter/material.dart';
import '../config/theme.dart';
import 'surface_card.dart';

/// Reusable feature card component
class FeatureCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final color = iconColor ?? AppTheme.primaryColor;
    return _LiftOnHover(
      builder: (raised) => SurfaceCard(
        raised: raised,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(height: AppTheme.spaceLG),
            _CardText(title: title, description: description),
          ],
        ),
      ),
    );
  }
}

/// Emoji-based feature card (alternative style)
class EmojiFeatureCard extends StatelessWidget {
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
  Widget build(BuildContext context) => _LiftOnHover(
    builder: (raised) => SurfaceCard(
      raised: raised,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: AppTheme.spaceLG),
          _CardText(title: title, description: description),
        ],
      ),
    ),
  );
}

class _CardText extends StatelessWidget {
  const _CardText({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppTheme.spaceSM),
        Text(
          description,
          style: text.bodyMedium?.copyWith(
            color: AppTheme.textSecondary,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

/// Lifts a card a little under the pointer, on its own layer, so the lift
/// repaints only the card.
class _LiftOnHover extends StatefulWidget {
  const _LiftOnHover({required this.builder});

  final Widget Function(bool raised) builder;

  @override
  State<_LiftOnHover> createState() => _LiftOnHoverState();
}

class _LiftOnHoverState extends State<_LiftOnHover> {
  bool _raised = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _raised = true),
    onExit: (_) => setState(() => _raised = false),
    child: RepaintBoundary(
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        offset: Offset(0, _raised ? -0.03 : 0),
        child: widget.builder(_raised),
      ),
    ),
  );
}
