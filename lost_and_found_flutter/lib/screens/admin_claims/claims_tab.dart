part of '../admin_claims_page.dart';

class _ClaimsTab extends StatefulWidget {
  const _ClaimsTab({super.key, required this.initialFilter});

  final String initialFilter;

  @override
  State<_ClaimsTab> createState() => _ClaimsTabState();
}

class _ClaimsTabState extends State<_ClaimsTab>
    with RefreshOnNotice, AutomaticKeepAliveClientMixin {
  // Kept while another tab shows: switching back doesn't reload it or lose
  // its place.
  @override
  bool get wantKeepAlive => true;

  @override
  bool wantsNotice(NoticeView notice) => notice.claimId != null;

  @override
  void reloadForNotice() => _reload();

  late Future<List<ClaimQueueEntry>> _queue = _fetch();

  /// Claims a person still has to act on, first those needing a decision.
  static const _todo = [
    ClaimStatus.inReview,
    ClaimStatus.notVerified,
    ClaimStatus.challenged,
  ];
  static const _filters = {
    'todo': 'To do',
    'pickup': 'Ready for pickup',
    'done': 'Done',
    'all': 'All',
  };
  late String _filter = widget.initialFilter;

  /// Released with a pickup code, and still at the desk for its owner.
  /// Claims released before pickup codes have no date and stay done.
  static bool _waiting(ClaimQueueEntry c) =>
      c.status == ClaimStatus.released &&
      c.collectBy != null &&
      c.collectedAt == null;

  Future<List<ClaimQueueEntry>> _fetch() => ApiService().claimQueue();

  void _reload() => setState(() {
    _queue = _fetch();
  });

  List<ClaimQueueEntry> _shown(List<ClaimQueueEntry> claims) {
    final todo =
        [
          for (final c in claims)
            if (_todo.contains(c.status)) c,
        ]..sort((a, b) {
          final byStatus = _todo
              .indexOf(a.status)
              .compareTo(_todo.indexOf(b.status));
          return byStatus != 0 ? byStatus : b.openedAt.compareTo(a.openedAt);
        });
    // Soonest due first.
    final pickup =
        [
          for (final c in claims)
            if (_waiting(c)) c,
        ]..sort(
          (a, b) =>
              (a.collectBy ?? a.openedAt).compareTo(b.collectBy ?? b.openedAt),
        );
    final done = [
      for (final c in claims)
        if (!_todo.contains(c.status) && !_waiting(c)) c,
    ]..sort((a, b) => b.openedAt.compareTo(a.openedAt));
    return switch (_filter) {
      'todo' => todo,
      'pickup' => pickup,
      'done' => done,
      _ => [...todo, ...pickup, ...done],
    };
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<List<ClaimQueueEntry>>(
      future: _queue,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Only staff can review claims.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = snapshot.data!;
        final claims = _shown(all);
        final counts = {
          'todo': all.where((c) => _todo.contains(c.status)).length,
          'pickup': all.where(_waiting).length,
        };
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppTheme.spaceSM),
              child: Wrap(
                spacing: AppTheme.spaceSM,
                children: [
                  for (final e in _filters.entries)
                    ChoiceChip(
                      label: Text(
                        counts[e.key] == null
                            ? e.value
                            : '${e.value} (${counts[e.key]})',
                      ),
                      selected: _filter == e.key,
                      onSelected: (_) => setState(() => _filter = e.key),
                    ),
                ],
              ),
            ),
            Expanded(
              child: claims.isEmpty
                  ? Center(
                      child: Text(switch (_filter) {
                        'todo' => 'Nothing waiting for this desk.',
                        'pickup' => 'Nothing waiting to be collected.',
                        _ => 'No claims here.',
                      }),
                    )
                  : RefreshIndicator(
                      onRefresh: () async => _reload(),
                      child: SmoothScroll(
                        builder: (context, scroll) => ListView(
                          controller: scroll,
                          padding: AppTheme.pagePadding(context),
                          children: [
                            for (final c in claims)
                              Card(
                                child: ListTile(
                                  title: Text(
                                    '${c.category} · item #${c.itemId} · '
                                    'claim #${c.claimId}',
                                  ),
                                  subtitle: Text(
                                    [
                                      _claimLabel(
                                        c.status,
                                        collectBy: c.collectBy,
                                        collectedAt: c.collectedAt,
                                      ),
                                      ?c.claimant,
                                      'opened ${shortDate(c.openedAt.toLocal())}',
                                    ].join(' · '),
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () async {
                                    await Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            _PacketPage(claimId: c.claimId),
                                      ),
                                    );
                                    _reload();
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
