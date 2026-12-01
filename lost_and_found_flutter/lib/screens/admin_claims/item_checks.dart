part of '../admin_claims_page.dart';

/// How the photo analysis read an item, what came from the finder, and
/// what is stored for search: so staff can check the AI's work.
class _AnalysisPanel extends StatelessWidget {
  const _AnalysisPanel({required this.analysis});

  final ItemAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final a = analysis;
    final muted = text.bodySmall?.copyWith(color: AppTheme.textSecondary);
    Widget section(String title, List<String> lines) => lines.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: AppTheme.spaceSM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleSmall),
                for (final l in lines) Text('• $l'),
              ],
            ),
          );
    final looks = [
      ...a.category,
      ...a.colours,
      ?a.brand,
      ?a.material,
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('What the AI read', style: text.titleMedium),
            Text(
              [
                '${a.photos} photo${a.photos == 1 ? '' : 's'}',
                ?a.model,
                ?a.skill,
              ].join(' · '),
              style: muted,
            ),
            if (looks.isNotEmpty) ...[
              const SizedBox(height: AppTheme.spaceSM),
              Text('Looks like: ${looks.join(', ')}'),
            ],
            section('Seen in the photos', [
              for (final d in a.seen)
                [
                  d.detail,
                  if (d.photo != null)
                    '(photo ${d.photo}'
                        '${d.visibility == 'partial' ? ', partly visible' : ''})',
                ].join(' '),
            ]),
            section('Writing it read', a.writing),
            section('Seen inside', a.contentsSeen),
            section('From what the finder told the desk', a.fromFinder),
            section('Couldn’t check from the photos', a.uncertain),
            const SizedBox(height: AppTheme.spaceMD),
            Text('Stored for search', style: text.titleSmall),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: AppTheme.spaceXS),
              padding: const EdgeInsets.all(AppTheme.spaceSM),
              color: AppTheme.surfaceColor,
              child: SelectableText(
                a.searchText,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
            Text(
              'Turned into a list of numbers by ${a.searchModel ?? 'the '
                      'embedding model'}'
              '${a.photoSearch ? ', and photo 1 is searchable too' : ''}. '
              'A student’s words are turned into numbers the same way and '
              'compared. The numbers stay on the server.',
              style: muted,
            ),
            const SizedBox(height: AppTheme.spaceMD),
            Text('Who sees what', style: text.titleSmall),
            Text(
              'Students: the category, the date it was found, a blurred '
              'photo and the desk holding it. Staff: everything on this page. '
              'The sharp photos never leave the server.',
              style: muted,
            ),
          ],
        ),
      ),
    );
  }
}

/// What the intake check could not confirm, for staff to look at on the
/// item itself: kept for questions only if staff say it is there.
class _ChecksPanel extends StatelessWidget {
  const _ChecksPanel({
    required this.checks,
    required this.canChange,
    required this.onDecide,
    required this.onRecheck,
  });

  final List<DetailCheck> checks;
  final bool canChange;
  final void Function(DetailCheck check, bool present) onDecide;
  final VoidCallback onRecheck;

  static bool _waiting(DetailCheck c) =>
      c.staff == null && c.verdict != DetailVerdict.confirmed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppTheme.textSecondary);
    final waiting = [
      for (final c in checks)
        if (_waiting(c)) c,
    ];
    final decided = [
      for (final c in checks)
        if (c.staff != null) c,
    ];
    final confirmed = checks
        .where((c) => c.staff == null && c.verdict == DetailVerdict.confirmed)
        .length;
    return Card(
      color: waiting.isEmpty ? null : Colors.amber.shade50,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Intake check', style: text.titleMedium),
            Text(
              checks.isEmpty
                  ? 'Not checked yet.'
                  : 'A second AI looked again at each detail in the photos. '
                        '$confirmed confirmed'
                        '${waiting.isEmpty ? '.' : ', ${waiting.length} to check on the item.'}',
              style: muted,
            ),
            for (final c in waiting)
              Padding(
                padding: const EdgeInsets.only(top: AppTheme.spaceSM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.detail, style: text.bodyLarge),
                    Text(
                      c.verdict == DetailVerdict.notVisible
                          ? 'No photo shows this. Not asked about until you '
                                'confirm it.'
                          : 'The photos don’t settle this'
                                '${c.zoomed ? ', even close up' : ''}. Not '
                                'asked about until you confirm it.',
                      style: muted,
                    ),
                    if (canChange)
                      Wrap(
                        spacing: AppTheme.spaceSM,
                        children: [
                          OutlinedButton(
                            onPressed: () => onDecide(c, true),
                            child: const Text('It’s there'),
                          ),
                          OutlinedButton(
                            onPressed: () => onDecide(c, false),
                            child: const Text('Not there'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            for (final c in decided)
              Text(
                '${c.detail}: ${c.staff == 'confirmed' ? 'confirmed' : 'removed'}'
                ' by ${c.decidedBy ?? 'staff'}',
                style: muted,
              ),
            if (canChange) ...[
              const SizedBox(height: AppTheme.spaceSM),
              TextButton(
                onPressed: onRecheck,
                child: const Text('Check the details again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
