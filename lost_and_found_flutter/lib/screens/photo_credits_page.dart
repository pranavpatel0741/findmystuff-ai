import 'package:flutter/material.dart';

import '../config/theme.dart';
import '../widgets/footer.dart';
import '../widgets/landing_shell.dart';

/// Credits for the demo photos that aren't the project's own. The same list
/// is docs/PHOTO-CREDITS.md; a test keeps the two equal.
class PhotoCreditsPage extends StatelessWidget {
  const PhotoCreditsPage({super.key});

  @override
  Widget build(BuildContext context) => LandingShell(
    childrenBuilder: (context, scrollController, isMobile) => [
      // The moving background would run through the credit lines.
      ColoredBox(
        color: AppTheme.backgroundColor.withValues(alpha: 0.9),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: AppTheme.getMaxContentWidth(context),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? AppTheme.spaceMD : AppTheme.space3XL,
                vertical: AppTheme.space2XL,
              ),
              child: const PhotoCredits(),
            ),
          ),
        ),
      ),
      const LandingFooter(),
    ],
  );
}

class PhotoCredits extends StatelessWidget {
  const PhotoCredits({super.key});

  static const licence = 'CC BY-SA 4.0';
  static const licenceUrl = 'https://creativecommons.org/licenses/by-sa/4.0/';

  /// (demo item, Wikimedia Commons file name, author)
  static const photos = [
    ('Umbrella', 'Folding umbrella 01.jpg', 'Kritzolina'),
    ('Umbrella', 'Folding umbrella 02.jpg', 'Kritzolina'),
    ('Umbrella', 'Folding umbrella 03.jpg', 'Kritzolina'),
    ('Umbrella', 'Folding umbrella 04.jpg', 'Kritzolina'),
    (
      'Scientific calculator',
      'Poundland £1 scientific calculator (front).jpg',
      'Multicherry',
    ),
    (
      'Scientific calculator',
      'Poundland £1 scientific calculator (rear).jpg',
      'Multicherry',
    ),
    (
      'Scientific calculator',
      'Poundland £1 scientific calculator (cover in place).jpg',
      'Multicherry',
    ),
  ];

  /// The photo's page on Wikimedia Commons.
  static String pageUrl(String file) =>
      'https://commons.wikimedia.org/wiki/File:'
      '${Uri.encodeComponent(file.replaceAll(' ', '_'))}';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppTheme.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Photo credits',
          style: text.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppTheme.spaceSM),
        Text(
          'Most found items in this demo were photographed for the project. '
          'Two use photos from Wikimedia Commons, shared under $licence.',
          style: text.titleMedium?.copyWith(color: AppTheme.textSecondary),
        ),
        const SizedBox(height: AppTheme.spaceLG),
        for (final (item, file, author) in photos)
          Padding(
            padding: const EdgeInsets.only(bottom: AppTheme.spaceMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  '$item: “${file.replaceAll('.jpg', '')}” by $author, '
                  '$licence',
                  style: text.bodyLarge,
                ),
                SelectableText(pageUrl(file), style: muted),
              ],
            ),
          ),
        const SizedBox(height: AppTheme.spaceMD),
        Text('What was changed', style: text.titleLarge),
        const SizedBox(height: AppTheme.spaceSM),
        Text(
          'Each photo was scaled down and its metadata removed. The app then '
          'makes the only public copy of an item: smaller and blurred. These '
          'changed copies are shared under $licence too.',
          style: text.bodyMedium,
        ),
        const SizedBox(height: AppTheme.spaceSM),
        SelectableText('Licence: $licenceUrl', style: muted),
      ],
    );
  }
}
