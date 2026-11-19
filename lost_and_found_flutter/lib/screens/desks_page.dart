import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../config/theme.dart';
import '../services/api_service.dart';
import '../widgets/ai_tag.dart';
import '../widgets/desk_card.dart';
import '../widgets/footer.dart';
import '../widgets/landing_shell.dart';

/// For anyone, signed in or not: where the lost-and-found desks are, what
/// happens to something handed in, and what the AI does with it.
class DesksPage extends StatelessWidget {
  const DesksPage({super.key});

  static const _handIn = [
    (
      'Take it to any desk',
      'You don’t need an account. Staff may note your email: whoever hands '
          'an item in can’t claim it.',
    ),
    (
      'Staff photograph it',
      'The desk keeps the item. Sharp photos stay with staff; owners see a '
          'blurred one.',
    ),
    (
      'Its owner finds it',
      'They search every desk at once, see a blurred photo, and answer '
          'questions only the owner could.',
    ),
    (
      'Staff hand it back',
      'Staff decide each claim, and the owner shows a pickup code and their '
          'student ID to collect it.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LandingShell(
      childrenBuilder: (context, scrollController, isMobile) => [
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: AppTheme.getMaxContentWidth(context),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? AppTheme.spaceMD : AppTheme.space3XL,
                vertical: AppTheme.space2XL,
              ),
              child: _content(context),
            ),
          ),
        ),
        const LandingFooter(),
      ],
    );
  }

  Widget _content(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Lost-and-found desks',
          style: text.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppTheme.spaceSM),
        Text(
          'Found something? Take it to any of these. Lost something? Every '
          'desk is searched at once.',
          style: text.titleMedium?.copyWith(color: AppTheme.textSecondary),
        ),
        const SizedBox(height: AppTheme.spaceLG),
        FutureBuilder<List<DeskInfo>>(
          future: ApiService().deskList(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Couldn’t load the desks. Try again soon.');
            }
            final desks = snapshot.data;
            if (desks == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (desks.isEmpty) {
              return const Text('No desks are listed yet.');
            }
            return Wrap(
              spacing: AppTheme.spaceMD,
              runSpacing: AppTheme.spaceMD,
              children: [for (final d in desks) DeskCard(desk: d, width: 300)],
            );
          },
        ),
        const SizedBox(height: AppTheme.space2XL),
        Text('What happens when you hand something in', style: text.titleLarge),
        const SizedBox(height: AppTheme.spaceMD),
        Wrap(
          spacing: AppTheme.spaceMD,
          runSpacing: AppTheme.spaceMD,
          children: [
            for (final (i, (title, body)) in _handIn.indexed)
              SizedBox(
                width: 240,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AppTheme.accentColor,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    Text(title, style: text.titleSmall),
                    Text(
                      body,
                      style: text.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: AppTheme.space2XL),
        const AiNote(
          title: 'How AI is used here, and where it stops',
          points: [
            'It reads each item’s photos and writes a record staff can check. '
                'A second look confirms marks and writing; staff confirm what '
                'it can’t.',
            'It matches what an owner describes against every desk, by '
                'meaning. Owners see blurred photos only, and no scores.',
            'It grades an owner’s answers. That is a suggestion: a person '
                'at the desk decides every claim and hands every item over.',
          ],
        ),
        const SizedBox(height: AppTheme.spaceXL),
        Wrap(
          spacing: AppTheme.spaceMD,
          runSpacing: AppTheme.spaceSM,
          children: [
            ElevatedButton(
              onPressed: () => context.push('/report-lost'),
              child: const Text('I lost something'),
            ),
            OutlinedButton(
              onPressed: () => context.go('/how-it-works'),
              child: const Text('How it works'),
            ),
          ],
        ),
      ],
    );
  }
}
