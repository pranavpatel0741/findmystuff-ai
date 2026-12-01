part of '../admin_claims_page.dart';

/// One match note: what the seeker said, and what the desk's record has.
class _MatchNoteRow extends StatelessWidget {
  const _MatchNoteRow(this.note);

  final MatchNote note;

  static const _fields = {
    'category': 'Kind',
    'colour': 'Colour',
    'brand': 'Brand',
    'material': 'Material',
    'marks': 'Mark',
    'place': 'Where lost',
    'date': 'When',
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (icon, colour, label) = _outcome(note.outcome);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceSM),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colour, size: 20),
          const SizedBox(width: AppTheme.spaceSM),
          SizedBox(
            width: 84,
            child: Text(
              _fields[note.field] ?? note.field,
              style: text.labelLarge,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'They said “${note.said}”'
                  '${note.sure ? '' : ' (not sure)'}',
                ),
                Text(
                  note.onRecord == null
                      ? 'Not in your record: check it on the item'
                      : 'Your record: ${note.onRecord}',
                  style: text.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTheme.spaceSM),
          Text(label, style: text.labelMedium?.copyWith(color: colour)),
        ],
      ),
    );
  }
}

(IconData, Color, String) _outcome(MatchOutcome outcome) => switch (outcome) {
  MatchOutcome.agrees => (Icons.check_circle_outline, Colors.green, 'Same'),
  MatchOutcome.differs => (Icons.error_outline, Colors.orange, 'Different'),
  MatchOutcome.notOnRecord => (
    Icons.help_outline,
    Colors.blueGrey,
    'Check',
  ),
};

/// How a loss report compares with an item's record, in one line, then
/// thing by thing.
class _Comparison extends StatelessWidget {
  const _Comparison({required this.notes});

  final List<MatchNote> notes;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (notes.isEmpty) {
      return Text(
        'Nothing in their words to compare with your record. Read what '
        'they sent against the item.',
        style: text.bodySmall,
      );
    }
    int count(MatchOutcome o) => notes.where((n) => n.outcome == o).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppTheme.spaceSM,
          runSpacing: AppTheme.spaceXS,
          children: [
            for (final (o, word) in const [
              (MatchOutcome.agrees, 'same'),
              (MatchOutcome.differs, 'different'),
              (MatchOutcome.notOnRecord, 'to check'),
            ])
              if (count(o) > 0)
                Chip(
                  avatar: Icon(_outcome(o).$1, color: _outcome(o).$2, size: 18),
                  label: Text('${count(o)} $word'),
                  visualDensity: VisualDensity.compact,
                ),
          ],
        ),
        Text(
          'Their words against your record, word by word. Not a decision.',
          style: text.bodySmall,
        ),
        const SizedBox(height: AppTheme.spaceSM),
        for (final n in notes) _MatchNoteRow(n),
      ],
    );
  }
}
