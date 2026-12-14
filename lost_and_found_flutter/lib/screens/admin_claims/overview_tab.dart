part of '../admin_claims_page.dart';

class _OverviewTab extends StatefulWidget {
  const _OverviewTab({required this.onOpen});

  /// Shows tab [tab] with [filter], for a count tapped here.
  final void Function(int tab, String filter) onOpen;

  @override
  State<_OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<_OverviewTab>
    with RefreshOnNotice, AutomaticKeepAliveClientMixin {
  // Kept while another tab shows: switching back doesn't reload it or lose
  // its place.
  @override
  bool get wantKeepAlive => true;

  @override
  bool wantsNotice(NoticeView notice) => staffNotices.contains(notice.kind);

  @override
  void reloadForNotice() => _reload();

  // What the desk does itself (a release, a rejection, a hand-over, a
  // detail added) changes these counts, and no notice says so: count again
  // on coming back to Today, from another tab or a page opened over it.
  TabController? _tabs;
  bool _covered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tabs = DefaultTabController.maybeOf(context);
    if (tabs != _tabs) {
      _tabs?.removeListener(_onTab);
      _tabs = tabs?..addListener(_onTab);
    }
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) {
      _covered = true;
    } else if (_covered) {
      _covered = false;
      _reload();
    }
  }

  void _onTab() {
    final tabs = _tabs!;
    if (!tabs.indexIsChanging && tabs.index == 0 && tabs.previousIndex != 0) {
      _reload();
    }
  }

  @override
  void dispose() {
    _tabs?.removeListener(_onTab);
    super.dispose();
  }

  late Future<AdminOverview> _overview = _fetch();

  Future<AdminOverview> _fetch() => ApiService().adminOverview();

  Future<void> _export() async {
    try {
      final csv = await ApiService().exportItemsCsv();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Items export'),
          content: const Text(
            'Only the export list’s columns are included: no vision '
            'detail, no photos.',
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: csv));
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Copy CSV'),
            ),
          ],
        ),
      );
    } catch (_) {
      if (mounted) showMessage(context, 'Export failed', error: true);
    }
  }

  Future<void> _retention() async {
    try {
      final r = await ApiService().runRetention();
      if (!mounted) return;
      showMessage(
        context,
        'Purged ${r.itemsPurged} items and ${r.reportsPurged} reports',
      );
      setState(() {
        _overview = _fetch();
      });
    } catch (_) {
      if (mounted) showMessage(context, 'Retention run failed', error: true);
    }
  }

  void _open(int tab, String filter) {
    widget.onOpen(tab, filter);
    DefaultTabController.of(context).animateTo(tab);
  }

  void _reload() => setState(() {
    _overview = _fetch();
  });

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<AdminOverview>(
      future: _overview,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Only staff can see this.'));
        }
        final o = snapshot.data;
        if (o == null) return const Center(child: CircularProgressIndicator());
        final text = Theme.of(context).textTheme;
        final today = [
          _Count(
            'Confirm details',
            o.detailsToCheck,
            'The AI couldn’t confirm them in the photos',
            ai: true,
            onTap: () => _open(_itemsTab, 'check'),
          ),
          _Count(
            'Claims waiting for you',
            o.claimsInReview + o.claimsNotVerified,
            'Answered: decide each one',
            onTap: () => _open(_claimsTab, 'todo'),
          ),
          _Count(
            'Ready for pickup',
            o.readyForPickup,
            o.pickupOverdue > 0
                ? '${o.pickupOverdue} past the collect-by date'
                : 'Waiting for their owners',
            warn: o.pickupOverdue > 0,
            onTap: () => _open(_claimsTab, 'pickup'),
          ),
          _Count(
            'Not listed yet',
            o.receivedNotListed,
            'Photos still being read, or stuck',
            onTap: () => _open(_itemsTab, 'received'),
          ),
          _Count(
            'Due for disposal',
            o.dueForDisposal,
            'Held longer than 90 days',
            onTap: () => _open(_itemsTab, 'disposal'),
          ),
        ];
        final more = [
          (
            'Claims waiting for the claimant’s answers',
            o.claimsChallenged,
            () => _open(_claimsTab, 'todo'),
          ),
          (
            'Personal details in photos',
            o.personalDetailsFlagged,
            () => _open(_itemsTab, 'flagged'),
          ),
          (
            'Can’t be verified by questions',
            o.unverifiable,
            () => _open(_itemsTab, 'flagged'),
          ),
          (
            'Loss reports matched to your items',
            o.openReports,
            () => _open(_reportsTab, ''),
          ),
          (
            'Reports with new possible matches',
            o.reportsWithNewMatches,
            () => _open(_reportsTab, ''),
          ),
          ('Released, all time', o.claimsReleased, null),
          ('Rejected, all time', o.claimsRejected, null),
        ];
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: SmoothScroll(
            builder: (context, scroll) => ListView(
              controller: scroll,
              padding: AppTheme.pagePadding(
                context,
              ).copyWith(top: AppTheme.spaceLG, bottom: AppTheme.space3XL),
              children: [
                Text(
                  'Today at your desk',
                  style: text.titleLarge,
                ),
                const SizedBox(height: AppTheme.spaceMD),
                LayoutBuilder(
                  builder: (context, box) {
                    final columns = box.maxWidth >= 900
                        ? 5
                        : box.maxWidth >= 560
                        ? 3
                        : 2;
                    final width =
                        (box.maxWidth - (columns - 1) * AppTheme.spaceSM) /
                        columns;
                    return Wrap(
                      spacing: AppTheme.spaceSM,
                      runSpacing: AppTheme.spaceSM,
                      children: [
                        for (final c in today)
                          SizedBox(width: width, child: _CountTile(c)),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppTheme.spaceLG),
                _HandOverCard(onDone: _reload),
                const SizedBox(height: AppTheme.spaceLG),
                const AiNote(
                  title: 'How AI helps at this desk',
                  points: [
                    'Reads each item’s photos and writes its record: brand, '
                        'colour, marks and writing.',
                    'Looks again, up close, at every mark, piece of writing '
                        'and brand. Anything it can’t confirm waits for you '
                        'under Confirm details, and is never asked about until '
                        'you do.',
                    'Grades each claim’s answers against the record. A '
                        'suggestion only: you decide every release, and the '
                        'owner’s pickup code is checked at hand-over.',
                  ],
                ),
                const SizedBox(height: AppTheme.spaceLG),
                Text('Everything else', style: text.titleMedium),
                for (final (label, count, onTap) in more)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(label),
                    trailing: Text('$count'),
                    onTap: onTap,
                  ),
                const SizedBox(height: AppTheme.spaceMD),
                Wrap(
                  spacing: AppTheme.spaceSM,
                  children: [
                    OutlinedButton(
                      onPressed: _export,
                      child: const Text('Export items'),
                    ),
                    OutlinedButton(
                      onPressed: _retention,
                      child: const Text('Run retention now'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A count on Today, and where tapping it goes.
class _Count {
  _Count(
    this.label,
    this.count,
    this.hint, {
    required this.onTap,
    this.ai = false,
    this.warn = false,
  });

  final String label;
  final int count;
  final String hint;
  final VoidCallback onTap;

  /// The AI raised these.
  final bool ai;

  /// Some are overdue.
  final bool warn;
}

class _CountTile extends StatelessWidget {
  const _CountTile(this.count);

  final _Count count;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = count;
    final color = c.warn
        ? AppTheme.errorColor
        : c.count > 0
        ? AppTheme.accentColor
        : AppTheme.textLight;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        side: BorderSide(color: color.withValues(alpha: 0.4)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        onTap: c.onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      c.label,
                      style: text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (c.ai) ...[
                    const SizedBox(width: AppTheme.spaceXS),
                    const AiTag(),
                  ],
                ],
              ),
              const SizedBox(height: AppTheme.spaceXS),
              Text(
                '${c.count}',
                style: text.headlineMedium?.copyWith(
                  color: c.count > 0 ? color : AppTheme.textLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                c.hint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(
                  color: c.warn ? AppTheme.errorColor : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
