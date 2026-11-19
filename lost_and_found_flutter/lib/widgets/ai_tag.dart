import 'package:flutter/material.dart';

import '../config/theme.dart';

/// Marks what the AI did, so nobody takes it for a person's decision.
class AiTag extends StatelessWidget {
  const AiTag({super.key, this.label = 'AI'});

  final String label;

  /// The one colour used for AI work, on every page.
  static const color = Color(0xFF5B4FC4);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// A short card on what the AI does on a page and where it stops.
class AiNote extends StatelessWidget {
  const AiNote({super.key, required this.title, required this.points});

  final String title;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: AiTag.color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AiTag.color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AiTag(),
              const SizedBox(width: AppTheme.spaceSM),
              Expanded(child: Text(title, style: text.titleSmall)),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSM),
          for (final p in points)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTheme.spaceXS),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(child: Text(p, style: text.bodySmall)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
