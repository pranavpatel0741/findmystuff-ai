import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../config/theme.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/base64_image.dart';
import '../widgets/notice_bell.dart';
import 'inbox_page.dart' show staffNotices;
import '../widgets/refresh_on_notice.dart';
import '../widgets/responsive.dart';
import '../utils/dates.dart';
import '../widgets/agent_access_panel.dart';
import '../widgets/ai_tag.dart';
import '../widgets/page_bar.dart';
import '../widgets/smooth_scroll.dart';

/// Desk staff's home: what needs attention, claims to decide, and items at
/// the desk. Every release is signed here by a person (I4). A desk sees its
/// own items in full, sharp photos included, and what claimants sent;
/// seekers and assistants only ever get the blurred image (I5).
/// Each desk sees its own items and claims; staff at no desk see every
/// desk's.
class AdminClaimsPage extends StatefulWidget {
  const AdminClaimsPage({super.key});

  @override
  State<AdminClaimsPage> createState() => _AdminClaimsPageState();
}

class _AdminClaimsPageState extends State<AdminClaimsPage> {
  final Future<StaffDesks?> _desks = ApiService()
      .desks()
      .then<StaffDesks?>((d) => d)
      .catchError((_) => null);

  // What the Claims and Items tabs show when a count on Today opens them.
  String _claimsFilter = 'todo';
  String _itemsFilter = 'received';
  int _opened = 0;

  void _open(int tab, String filter) => setState(() {
    if (tab == _claimsTab) _claimsFilter = filter;
    if (tab == _itemsTab) _itemsFilter = filter;
    _opened++;
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: FutureBuilder<StaffDesks?>(
            future: _desks,
            builder: (context, snapshot) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(snapshot.data?.mine?.name ?? 'Lost and found'),
                Text(
                  'Desk staff',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            const NoticeBell(),
            IconButton(
              tooltip: 'Profile',
              icon: const Icon(Icons.person_outline),
              onPressed: () => context.push('/profile'),
            ),
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await client.auth.signOutDevice();
                if (context.mounted) context.go('/');
              },
            ),
            const SizedBox(width: AppTheme.spaceSM),
          ],
          // Five tabs don't fit a phone: there they scroll.
          bottom: TabBar(
            isScrollable: AppTheme.isMobile(context),
            tabAlignment: AppTheme.isMobile(context)
                ? TabAlignment.start
                : null,
            tabs: const [
              Tab(text: 'Today'),
              Tab(text: 'Claims'),
              Tab(text: 'Reports'),
              Tab(text: 'Items'),
              Tab(text: 'Assistants'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OverviewTab(onOpen: _open),
            // Keyed by what Today opened, so they show it.
            _ClaimsTab(
              key: ValueKey('claims $_opened'),
              initialFilter: _claimsFilter,
            ),
            const _ReportsTab(),
            _ItemsTab(
              key: ValueKey('items $_opened'),
              initialFilter: _itemsFilter,
            ),
            const AgentAccessPanel(kind: AgentKind.staff),
          ],
        ),
        // On a phone the wide button would cover the page: just the camera.
        floatingActionButton: AppTheme.isMobile(context)
            ? FloatingActionButton(
                tooltip: 'Log a found item',
                onPressed: () => context.push('/report-found'),
                child: const Icon(Icons.add_a_photo_outlined),
              )
            : FloatingActionButton.extended(
                onPressed: () => context.push('/report-found'),
                icon: const Icon(Icons.add_a_photo_outlined),
                label: const Text('Log a found item'),
              ),
      ),
    );
  }
}

// The tabs a count on Today can open.
const _claimsTab = 1;
const _reportsTab = 2;
const _itemsTab = 3;

void _show(BuildContext context, String message, {bool error = false}) =>
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : null,
      ),
    );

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
      if (mounted) _show(context, 'Export failed', error: true);
    }
  }

  Future<void> _retention() async {
    try {
      final r = await ApiService().runRetention();
      if (!mounted) return;
      _show(
        context,
        'Purged ${r.itemsPurged} items and ${r.reportsPurged} reports',
      );
      setState(() {
        _overview = _fetch();
      });
    } catch (_) {
      if (mounted) _show(context, 'Retention run failed', error: true);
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

/// Hands an item to its owner. They show the pickup code from their claim;
/// staff check the item and the owner's student ID, then hand it over. Staff
/// never see the code anywhere else.
class _HandOverCard extends StatefulWidget {
  const _HandOverCard({required this.onDone});

  final VoidCallback onDone;

  @override
  State<_HandOverCard> createState() => _HandOverCardState();
}

class _HandOverCardState extends State<_HandOverCard> {
  final _code = TextEditingController();
  PickupView? _found;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on ClaimRejected catch (e) {
      if (mounted) _show(context, e.reason, error: true);
    } catch (_) {
      if (mounted) _show(context, 'That didn’t work. Try again.', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _find() => _run(() async {
    final code = _code.text.trim();
    if (code.isEmpty) return;
    final found = await ApiService().pickup(code);
    if (!mounted) return;
    if (found == null) {
      _show(context, 'No item is waiting for that code.', error: true);
    }
    setState(() => _found = found);
  });

  Future<void> _handOver() => _run(() async {
    final done = await ApiService().handOver(_code.text.trim());
    if (!mounted) return;
    _show(context, 'Handed over: ${done.category}, item #${done.itemId}.');
    _code.clear();
    setState(() => _found = null);
    widget.onDone();
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final found = _found;
    final collectBy = found?.collectBy?.toLocal();
    final overdue = collectBy != null && collectBy.isBefore(DateTime.now());
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hand over an item', style: text.titleMedium),
            Text(
              'The owner shows the pickup code on their claim. Check their '
              'student ID too.',
              style: text.bodySmall,
            ),
            const SizedBox(height: AppTheme.spaceMD),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _code,
                    textCapitalization: TextCapitalization.characters,
                    style: const TextStyle(
                      letterSpacing: 3,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Pickup code',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (_) {
                      if (_found != null) setState(() => _found = null);
                    },
                    onSubmitted: (_) => _find(),
                  ),
                ),
                const SizedBox(width: AppTheme.spaceSM),
                OutlinedButton(
                  onPressed: _busy ? null : _find,
                  child: const Text('Find'),
                ),
              ],
            ),
            if (found != null) ...[
              const Divider(height: AppTheme.spaceLG),
              Text(
                '${found.category} · item #${found.itemId}',
                style: text.titleSmall,
              ),
              const SizedBox(height: AppTheme.spaceXS),
              Text(
                [
                  if (found.claimant != null) 'Claimed by ${found.claimant}',
                  if (found.heldAt != null) 'At ${found.heldAt}',
                  if (collectBy != null)
                    'Collect by ${shortDate(collectBy)}'
                        '${overdue ? ' (overdue)' : ''}',
                ].join('\n'),
              ),
              const SizedBox(height: AppTheme.spaceSM),
              ElevatedButton.icon(
                onPressed: _busy ? null : _handOver,
                icon: const Icon(Icons.check),
                label: const Text('Hand over'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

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

/// Open loss reports. Each one shows what the seeker said and every item
/// it was shown, with match notes.
class _ReportsTab extends StatefulWidget {
  const _ReportsTab();

  @override
  State<_ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<_ReportsTab>
    with RefreshOnNotice, AutomaticKeepAliveClientMixin {
  // Kept while another tab shows: switching back doesn't reload it or lose
  // its place.
  @override
  bool get wantKeepAlive => true;

  @override
  bool wantsNotice(NoticeView notice) =>
      notice.kind == NoticeKind.reportMayMatch ||
      notice.kind == NoticeKind.itemListed;

  @override
  void reloadForNotice() => _reload();

  late Future<List<ReportView>> _reports = ApiService().openReports();

  void _reload() => setState(() {
    _reports = ApiService().openReports();
  });

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<List<ReportView>>(
      future: _reports,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Couldn’t load reports.'));
        }
        final reports = snapshot.data;
        if (reports == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (reports.isEmpty) {
          return const Center(
            child: Text('No open loss reports matched to your items'),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: SmoothScroll(
            builder: (context, scroll) => ListView(
              controller: scroll,
              padding: AppTheme.pagePadding(context),
              children: [
                for (final r in reports)
                  Card(
                    child: ListTile(
                      title: Text(
                        r.text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        [
                          'Filed ${shortDate(r.filedAt)} by ${r.seeker}',
                          'shown ${r.shown} '
                              '${r.shown == 1 ? 'item' : 'items'}',
                          if (r.alerted) 'new possible matches',
                        ].join(' · '),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => _ReportPage(reportId: r.reportId),
                          ),
                        );
                        _reload();
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// One loss report: the seeker's words and details, then each item it was
/// shown with match notes. The notes are for staff: told to a seeker,
/// they would say which answers the record bears out.
class _ReportPage extends StatefulWidget {
  const _ReportPage({required this.reportId});

  final int reportId;

  @override
  State<_ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<_ReportPage> {
  late Future<ReportMatches> _matches = ApiService().reportMatches(reportId);

  /// The seeker's own photo, fetched once rather than on every rebuild.
  late final Future<String?> _photo = ApiService().reportPhoto(reportId);

  int get reportId => widget.reportId;

  /// Tells the seeker this desk may have [m], after staff confirm.
  Future<void> _invite(ReportMatch m, String seeker) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ask $seeker to come in?'),
        content: Text(
          'They see that your desk may have item #${m.itemId}, with your '
          'desk’s location and hours, and can claim it in the app: their '
          'answers and report come to you to decide. Nothing from your '
          'record is sent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Ask them in'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final updated = await ApiService().inviteToDesk(reportId, m.itemId);
      if (!mounted) return;
      setState(() {
        _matches = Future.value(updated);
      });
      _show(context, 'Sent. They’ll see it on their home page.');
    } on ClaimRejected catch (e) {
      if (mounted) _show(context, e.reason, error: true);
    } catch (_) {
      if (mounted) _show(context, 'Couldn’t send it. Try again.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: PageBar(title: Text('Report #$reportId')),
      body: FutureBuilder<ReportMatches>(
        future: _matches,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Couldn’t load this report.'));
          }
          final data = snapshot.data;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final r = data.report;
          return SmoothScroll(
            builder: (context, scroll) => ListView(
              controller: scroll,
              padding: AppTheme.pagePadding(
                context,
              ).copyWith(top: AppTheme.spaceLG, bottom: AppTheme.space2XL),
              children: [
                TwoPane(
                  start: [
                    Text('“${r.text}”', style: text.titleMedium),
                    const SizedBox(height: AppTheme.spaceSM),
                    Text(
                      'Filed ${shortDate(r.filedAt)} by ${r.seeker}'
                      '${r.lostAt == null ? '' : ' · lost ${shortDate(r.lostAt!)}'}',
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    Wrap(
                      spacing: AppTheme.spaceSM,
                      runSpacing: AppTheme.spaceXS,
                      children: [
                        for (final f in r.fields)
                          Chip(
                            label: Text(
                              '${_fieldLabels[f.field] ?? f.field.name}: ${f.value}'
                              '${f.sure ? '' : ' (not sure)'}',
                            ),
                          ),
                      ],
                    ),
                    if (r.hasPhoto)
                      FutureBuilder<String?>(
                        future: _photo,
                        builder: (context, snapshot) {
                          final photo = snapshot.data;
                          if (photo == null) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(
                              top: AppTheme.spaceSM,
                            ),
                            child: _PhotoStrip(
                              photos: [('Their photo', photo)],
                            ),
                          );
                        },
                      ),
                  ],
                  end: [
                    const Divider(height: AppTheme.space2XL),
                    Text('Items it was shown', style: text.titleMedium),
                    Text(
                      'Closest match in the latest search first. Your items are '
                      'set against your record. Staff only: never tell the seeker '
                      'what your record says.',
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    if (data.items.isEmpty) const Text('No items shown yet.'),
                    for (final m in data.items)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.spaceMD),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (m.blurredImageUrl != null) ...[
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMD,
                                      ),
                                      child: Image.network(
                                        m.blurredImageUrl!,
                                        width: 64,
                                        height: 64,
                                        fit: BoxFit.cover,
                                        cacheWidth: decodeWidth(context, 64),
                                        gaplessPlayback: true,
                                      ),
                                    ),
                                    const SizedBox(width: AppTheme.spaceMD),
                                  ],
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${m.category} · #${m.itemId}',
                                          style: text.titleSmall,
                                        ),
                                        Text(
                                          [
                                            'found at ${m.location}',
                                            if (m.heldAt != null)
                                              'at ${m.heldAt}',
                                            shortDate(m.intakeDate),
                                            _itemStatusLabel(m.status),
                                            if (m.claimId != null)
                                              'claim #${m.claimId}',
                                          ].join(' · '),
                                          style: text.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTheme.spaceSM),
                              if (m.atMyDesk || m.notes.isNotEmpty)
                                _Comparison(notes: m.notes)
                              else
                                Text(
                                  'At ${m.heldAt ?? 'another desk'}: staff there '
                                  'compare it with their record.',
                                  style: text.bodySmall,
                                ),
                              if (m.newSinceSearch)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppTheme.spaceSM,
                                  ),
                                  child: Text(
                                    'Listed after their last search. They were '
                                    'told something may match, not which item.',
                                    style: text.bodySmall?.copyWith(
                                      color: AppTheme.infoColor,
                                    ),
                                  ),
                                ),
                              if (m.invitedAt case final asked?)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppTheme.spaceSM,
                                  ),
                                  child: Text(
                                    'You asked them to come in on '
                                    '${shortDate(asked.toLocal())}.',
                                    style: text.bodySmall?.copyWith(
                                      color: AppTheme.successColor,
                                    ),
                                  ),
                                ),
                              Wrap(
                                spacing: AppTheme.spaceSM,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (m.atMyDesk &&
                                      m.claimId == null &&
                                      m.invitedAt == null &&
                                      m.status == ItemStatus.active)
                                    FilledButton.tonalIcon(
                                      onPressed: () => _invite(m, r.seeker),
                                      icon: const Icon(Icons.campaign_outlined),
                                      label: const Text('Ask them to come in'),
                                    ),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            _ItemPage(itemId: m.itemId),
                                      ),
                                    ),
                                    child: const Text('Open item'),
                                  ),
                                  if (m.claimId case final claimId?)
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  _PacketPage(claimId: claimId),
                                            ),
                                          ),
                                      child: const Text('Open claim'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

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

/// The item a claim is for, as the desk logged it: its photo, where it is
/// kept, and a way into its whole record.
class _ClaimedItem extends StatefulWidget {
  const _ClaimedItem({required this.itemId});

  final int itemId;

  @override
  State<_ClaimedItem> createState() => _ClaimedItemState();
}

class _ClaimedItemState extends State<_ClaimedItem> {
  late final Future<AdminItemView> _item = ApiService().adminItem(
    widget.itemId,
  );
  late final Future<ItemPhotos?> _photos = ApiService()
      .itemPhotos(widget.itemId)
      .then<ItemPhotos?>((p) => p)
      .catchError((_) => null);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: FutureBuilder<AdminItemView>(
          future: _item,
          builder: (context, snapshot) {
            final item = snapshot.data;
            if (item == null) {
              return snapshot.hasError
                  ? const Text('Couldn’t load the item.')
                  : const LinearProgressIndicator();
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  child: SizedBox.square(
                    dimension: 88,
                    child: FutureBuilder<ItemPhotos?>(
                      future: _photos,
                      builder: (context, photos) {
                        final first = photos.data?.photos.firstOrNull;
                        if (first != null) {
                          return Base64Image(
                            first,
                            fit: BoxFit.cover,
                            shownWidth: 88,
                          );
                        }
                        return switch (item.blurredImageUrl) {
                          final url? => Image.network(
                            url,
                            fit: BoxFit.cover,
                            cacheWidth: decodeWidth(context, 88),
                            gaplessPlayback: true,
                          ),
                          null => const ColoredBox(
                            color: AppTheme.backgroundColor,
                            child: Icon(Icons.inventory_2_outlined),
                          ),
                        };
                      },
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMD),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'For your item #${item.id} · ${item.category}',
                        style: text.titleMedium,
                      ),
                      Text(
                        [
                          _itemStatusLabel(item.status),
                          ?item.colour,
                          if (item.bin != null) 'bin ${item.bin}',
                          'logged ${shortDate(item.intakeDate.toLocal())}',
                          'found at ${item.location}',
                        ].join(' · '),
                        style: text.bodySmall,
                      ),
                      if (item.heldAt != null && !item.atMyDesk)
                        Text(
                          'At ${item.heldAt}',
                          style: text.bodySmall?.copyWith(
                            color: Colors.orange,
                          ),
                        ),
                      TextButton.icon(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => _ItemPage(itemId: item.id),
                          ),
                        ),
                        icon: const Icon(Icons.open_in_new, size: 18),
                        label: const Text('Open its record and photos'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The Items tab on its own. [browse] and [search] default to the server.
Widget itemsTabFor({
  String filter = 'all',
  Future<List<AdminItemView>> Function(String filter)? browse,
  Future<InventorySearch> Function(String text, XFile? photo)? search,
}) => _ItemsTab(initialFilter: filter, browse: browse, search: search);

class _ItemsTab extends StatefulWidget {
  const _ItemsTab({
    super.key,
    required this.initialFilter,
    this.browse,
    this.search,
  });

  final String initialFilter;
  final Future<List<AdminItemView>> Function(String filter)? browse;
  final Future<InventorySearch> Function(String text, XFile? photo)? search;

  @override
  State<_ItemsTab> createState() => _ItemsTabState();
}

/// The desk's items by what needs attention, and a search of every desk's
/// inventory by words (keys, black wallet, #12) or a photo, the way a desk
/// looks things up when someone asks. Word matches come first; the AI adds
/// what the words miss.
class _ItemsTabState extends State<_ItemsTab>
    with RefreshOnNotice, AutomaticKeepAliveClientMixin {
  // Kept while another tab shows: switching back doesn't reload it or lose
  // its place.
  @override
  bool get wantKeepAlive => true;

  @override
  bool wantsNotice(NoticeView notice) => notice.itemId != null;

  // Not while a search is showing: running it again could be a Gemini call.
  @override
  void reloadForNotice() {
    if (_search == null) _load(_filter);
  }

  static const _filters = {
    'received': 'Not listed yet',
    'check': 'Needs a check',
    'flagged': 'Flagged',
    'disposal': 'Due for disposal',
    'all': 'All',
  };
  late String _filter = widget.initialFilter;
  late Future<List<AdminItemView>> _items = _fetch(_filter);

  // Null while browsing this desk's items by filter.
  final _words = TextEditingController();
  XFile? _photo;
  Future<InventorySearch>? _search;

  Future<List<AdminItemView>> _fetch(String filter) =>
      (widget.browse ?? ApiService().adminItems)(filter);

  void _load(String filter) => setState(() {
    _filter = filter;
    _items = _fetch(filter);
  });

  Future<InventorySearch> _ask(String text, XFile? photo) =>
      widget.search?.call(text, photo) ??
      ApiService().searchInventory(text, photo: photo);

  void _find() {
    if (_words.text.trim().isEmpty && _photo == null) return _clear();
    final search = _ask(_words.text, _photo);
    setState(() {
      _search = search;
    });
  }

  Future<void> _pickPhoto() async {
    final photo = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (photo == null) return;
    _photo = photo;
    _find();
  }

  void _clear() => setState(() {
    _words.clear();
    _photo = null;
    _search = null;
  });

  Future<void> _openItem(int itemId) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => _ItemPage(itemId: itemId)),
    );
    // A search is not run again: each one with AI is a Gemini call.
    if (mounted && _search == null) _load(_filter);
  }

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final search = _search;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.spaceSM,
            AppTheme.spaceSM,
            AppTheme.spaceSM,
            0,
          ),
          child: TextField(
            controller: _words,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _find(),
            decoration: InputDecoration(
              hintText: 'Search every desk: keys, black wallet, #12',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Search by a photo of one like it',
                    icon: const Icon(Icons.image_search_outlined),
                    onPressed: _pickPhoto,
                  ),
                  if (search != null)
                    IconButton(
                      tooltip: 'Clear the search',
                      icon: const Icon(Icons.close),
                      onPressed: _clear,
                    ),
                ],
              ),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        if (_photo != null)
          Padding(
            padding: const EdgeInsets.only(top: AppTheme.spaceSM),
            child: InputChip(
              avatar: const Icon(Icons.image_outlined, size: 18),
              label: const Text('Searching by photo too'),
              onDeleted: () {
                _photo = null;
                _find();
              },
            ),
          ),
        if (search == null) ...[
          Padding(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            child: Wrap(
              spacing: AppTheme.spaceSM,
              children: [
                for (final e in _filters.entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: _filter == e.key,
                    onSelected: (_) => _load(e.key),
                  ),
              ],
            ),
          ),
          Expanded(child: _browse()),
        ] else
          Expanded(child: _found(search)),
      ],
    );
  }

  Widget _browse() => FutureBuilder<List<AdminItemView>>(
    future: _items,
    builder: (context, snapshot) {
      final items = snapshot.data;
      if (snapshot.hasError) {
        return const Center(child: Text('Couldn’t load items.'));
      }
      if (items == null) {
        return const Center(child: CircularProgressIndicator());
      }
      if (items.isEmpty) {
        return const Center(child: Text('Nothing here'));
      }
      // Built as they scroll in: the inventory keeps growing.
      return SmoothScroll(
        builder: (context, scroll) => ListView.builder(
          controller: scroll,
          padding: AppTheme.pagePadding(context),
          itemCount: items.length,
          itemBuilder: (context, i) =>
              _ItemTile(item: items[i], onTap: () => _openItem(items[i].id)),
        ),
      );
    },
  );

  Widget _found(
    Future<InventorySearch> search,
  ) => FutureBuilder<InventorySearch>(
    future: search,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        final e = snapshot.error;
        return Center(
          child: Text(e is ClaimRejected ? e.reason : 'Couldn’t search.'),
        );
      }
      final found = snapshot.data;
      if (found == null) {
        return const Center(child: CircularProgressIndicator());
      }
      final small = Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary);
      final byWords = [
        for (final i in found.items)
          if (!found.byAi.contains(i.id)) i,
      ];
      final byAi = [
        for (final i in found.items)
          if (found.byAi.contains(i.id)) i,
      ];
      Widget tile(AdminItemView item) => _ItemTile(
        item: item,
        byAi: found.byAi.contains(item.id),
        onTap: () => _openItem(item.id),
      );
      return SmoothScroll(
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: AppTheme.pagePadding(context),
          children: [
            Text(
              'Ask them to describe it before you show them any photo.',
              style: small,
            ),
            if (found.note case final note?) ...[
              const SizedBox(height: AppTheme.spaceXS),
              Text(note, style: small),
            ],
            const SizedBox(height: AppTheme.spaceSM),
            if (found.items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(AppTheme.spaceLG),
                child: Text(
                  'Nothing at any desk matches. Try other words or a photo.',
                  textAlign: TextAlign.center,
                ),
              ),
            for (final item in byWords) tile(item),
            // The AI's closest are guesses: folded away when the words
            // found something.
            if (byAi.isNotEmpty && byWords.isEmpty) ...[
              Row(
                children: [
                  const AiTag(),
                  const SizedBox(width: AppTheme.spaceSM),
                  Text('Closest by AI: check each one', style: small),
                ],
              ),
              const SizedBox(height: AppTheme.spaceXS),
              for (final item in byAi) tile(item),
            ] else if (byAi.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                leading: const AiTag(),
                title: Text('AI suggests ${byAi.length} more'),
                subtitle: Text(
                  'Close to what you searched, not every word',
                  style: small,
                ),
                children: [for (final item in byAi) tile(item)],
              ),
          ],
        ),
      );
    },
  );
}

/// One found item in a list: its public picture, what it is, and where.
class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.onTap, this.byAi = false});

  final AdminItemView item;
  final VoidCallback onTap;

  /// Found by the AI search, not by the words typed.
  final bool byAi;

  @override
  Widget build(BuildContext context) {
    const none = ColoredBox(
      color: AppTheme.backgroundColor,
      child: Icon(Icons.inventory_2_outlined),
    );
    return Card(
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
          child: SizedBox.square(
            dimension: 48,
            child: switch (item.blurredImageUrl) {
              final url? => Image.network(
                url,
                fit: BoxFit.cover,
                cacheWidth: decodeWidth(context, 48),
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => none,
              ),
              null => none,
            },
          ),
        ),
        title: Row(
          children: [
            Flexible(child: Text('${item.category} · #${item.id}')),
            if (byAi) ...[
              const SizedBox(width: AppTheme.spaceSM),
              const AiTag(label: 'AI suggests'),
            ],
          ],
        ),
        subtitle: Text(
          [
            _itemStatusLabel(item.status),
            ?item.colour,
            if (item.heldAt != null) item.heldAt!,
            if (item.bin != null) 'bin ${item.bin}',
            if (item.personalDetailsInFrames.isNotEmpty)
              'personal details in photos',
            if (item.unverifiable) 'unverifiable',
            if (item.dueForDisposal) 'due for disposal',
          ].join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

/// One item: its blurred public image, sealed text, bin, and actions.
class _ItemPage extends StatefulWidget {
  const _ItemPage({required this.itemId});

  final int itemId;

  @override
  State<_ItemPage> createState() => _ItemPageState();
}

/// The questions a private detail can answer, as the server names them.
const _detailKinds = {
  'contents': 'What was inside it',
  'marking': 'Stickers, labels or patches',
  'attachment': 'Keychain, charm or tag',
  'damage': 'Damage or wear',
  'writing': 'Writing, engraving or printing',
  'brand': 'Brand or logo',
  'other': 'Anything else that sets it apart',
};

class _ItemPageState extends State<_ItemPage> with RefreshOnNotice {
  @override
  bool wantsNotice(NoticeView notice) => notice.itemId == widget.itemId;

  @override
  void reloadForNotice() => setState(() {
    _item = ApiService().adminItem(widget.itemId);
  });

  late Future<AdminItemView> _item = ApiService().adminItem(widget.itemId);
  final _bin = TextEditingController();
  bool _binFilled = false;
  final _note = TextEditingController();
  final _detail = TextEditingController();
  String _detailKind = 'damage';
  final Future<StaffDesks?> _desks = ApiService()
      .desks()
      .then<StaffDesks?>((d) => d)
      .catchError((_) => null);
  int? _moveTo;

  @override
  void dispose() {
    _bin.dispose();
    _note.dispose();
    _detail.dispose();
    super.dispose();
  }

  Future<void> _do(Future<void> Function() action, String done) async {
    try {
      await action();
      if (!mounted) return;
      _show(context, done);
      setState(() {
        _item = ApiService().adminItem(widget.itemId);
      });
    } on ClaimRejected catch (e) {
      if (mounted) _show(context, e.reason, error: true);
    } catch (_) {
      if (mounted) _show(context, 'That didn’t work. Try again.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: PageBar(title: Text('Item #${widget.itemId}')),
      body: FutureBuilder<AdminItemView>(
        future: _item,
        builder: (context, snapshot) {
          final item = snapshot.data;
          if (snapshot.hasError) {
            return const Center(child: Text('Couldn’t load this item.'));
          }
          if (item == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!_binFilled) {
            _bin.text = item.bin ?? '';
            _binFilled = true;
          }
          final active =
              item.status == ItemStatus.received ||
              item.status == ItemStatus.active;
          // Only the desk holding it can change, move or release it.
          final canChange = item.atMyDesk;
          return SmoothScroll(
            builder: (context, scroll) => ListView(
              controller: scroll,
              padding: AppTheme.pagePadding(
                context,
              ).copyWith(top: AppTheme.spaceLG, bottom: AppTheme.space2XL),
              children: [
                TwoPane(
                  start: [
                    if (item.seesDetails && !item.purged)
                      _StaffPhotos(item: item)
                    else if (item.blurredImageUrl != null)
                      AspectRatio(
                        aspectRatio: 4 / 3,
                        child: Image.network(
                          item.blurredImageUrl!,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                        ),
                      ),
                    const SizedBox(height: AppTheme.spaceMD),
                    Text(
                      '${item.category} · ${_itemStatusLabel(item.status)}',
                      style: text.titleLarge,
                    ),
                    Text('Found at ${item.location}'),
                    Text(
                      item.heldAt == null
                          ? 'Not at a desk yet: any desk can take it in.'
                          : 'At ${item.heldAt}',
                      style: text.titleSmall,
                    ),
                    if (!item.seesDetails)
                      Text(
                        'Its photos, record and claims are with the staff at '
                        '${item.heldAt}.',
                        style: text.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      )
                    else if (!canChange)
                      Text(
                        'Only staff at ${item.heldAt} can change, move or release '
                        'it.',
                        style: text.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    if (item.handedOverInPerson case final handed?) ...[
                      const SizedBox(height: AppTheme.spaceSM),
                      Text('Handed over in person', style: text.titleSmall),
                      Text(handed),
                    ],
                    if (item.purged)
                      const Text('Photos and sealed detail have been deleted.'),
                    if (item.personalDetailsInFrames.isNotEmpty)
                      Text(
                        'Personal details in photo frames '
                        '${item.personalDetailsInFrames.join(', ')}: never published.',
                      ),
                    if (item.blurredImageUrl == null &&
                        item.status == ItemStatus.active &&
                        !item.purged)
                      const Text(
                        'Listed without a photo: every photo shows personal '
                        'details.',
                      ),
                    if (item.unverifiable)
                      const Text(
                        'Too little to ask about: add details from the item below, '
                        'or check claims in person.',
                      ),
                    // Another desk's item: where it is, nothing sealed.
                    if (item.seesDetails) ...[
                      const SizedBox(height: AppTheme.spaceMD),
                      _ItemReports(
                        key: ValueKey(_item),
                        itemId: item.id,
                        listed: item.status != ItemStatus.received,
                      ),
                      if (item.analysis != null) ...[
                        const SizedBox(height: AppTheme.spaceMD),
                        _AnalysisPanel(analysis: item.analysis!),
                      ],
                    ],
                  ],
                  end: [
                    if (item.seesDetails) ...[
                      if (item.checks.isNotEmpty || item.analysis != null) ...[
                        const SizedBox(height: AppTheme.spaceMD),
                        _ChecksPanel(
                          checks: item.checks,
                          canChange: canChange && active && !item.purged,
                          onDecide: (c, present) => _do(
                            () => ApiService().decideDetail(
                              item.id,
                              c.source,
                              c.index,
                              present: present,
                            ),
                            present
                                ? 'Kept for questions'
                                : 'Removed from questions',
                          ),
                          onRecheck: () => _do(
                            () => ApiService().recheckDetails(item.id),
                            'Checking again: refresh in a minute',
                          ),
                        ),
                      ],
                      const SizedBox(height: AppTheme.spaceMD),
                      Text(
                        'Questions can be built from',
                        style: text.titleMedium,
                      ),
                      for (final f in item.features) Text('• $f'),
                      if (item.contentsInside.isNotEmpty)
                        Text('Inside: ${item.contentsInside.join(', ')}'),
                      if (item.finderNote != null) ...[
                        const SizedBox(height: AppTheme.spaceMD),
                        Text(
                          'What the finder told the desk',
                          style: text.titleMedium,
                        ),
                        Text(item.finderNote!),
                      ],
                      if (item.finderEmail != null)
                        Text(
                          'Finder: ${item.finderEmail} (can’t claim it)',
                          style: text.bodySmall,
                        ),
                      const SizedBox(height: AppTheme.spaceMD),
                      Text('Details added by staff', style: text.titleMedium),
                      if (item.privateDetails.isEmpty)
                        Text(
                          'None yet.',
                          style: text.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      for (final d in item.privateDetails)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(d.detail),
                          subtitle: Text(
                            '${_detailKinds[d.kind] ?? d.kind} · ${d.addedBy}',
                          ),
                          trailing: active && !item.purged && canChange
                              ? IconButton(
                                  tooltip: 'Remove',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _do(
                                    () => ApiService().removePrivateDetail(
                                      item.id,
                                      d.id,
                                    ),
                                    'Detail removed',
                                  ),
                                )
                              : null,
                        ),
                      if (active && !item.purged && canChange) ...[
                        const SizedBox(height: AppTheme.spaceSM),
                        DropdownButtonFormField<String>(
                          initialValue: _detailKind,
                          decoration: const InputDecoration(
                            labelText: 'Which question it answers',
                          ),
                          items: [
                            for (final e in _detailKinds.entries)
                              DropdownMenuItem(
                                value: e.key,
                                child: Text(e.value),
                              ),
                          ],
                          onChanged: (v) =>
                              setState(() => _detailKind = v ?? 'damage'),
                        ),
                        const SizedBox(height: AppTheme.spaceSM),
                        TextField(
                          controller: _detail,
                          maxLength: 300,
                          decoration: const InputDecoration(
                            labelText: 'A detail only the owner would know',
                            hintText:
                                'Scratch across the base, left of the logo',
                            helperText:
                                'Write what you see on the item itself. Only staff '
                                'see this.',
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceSM),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton(
                            onPressed: () => _do(() async {
                              await ApiService().addPrivateDetail(
                                item.id,
                                _detailKind,
                                _detail.text,
                              );
                              _detail.clear();
                            }, 'Detail added'),
                            child: const Text('Add detail'),
                          ),
                        ),
                      ],
                    ],
                    const Divider(height: AppTheme.space2XL),
                    if (canChange && active)
                      FutureBuilder<StaffDesks?>(
                        future: _desks,
                        builder: (context, snapshot) {
                          final others = [
                            for (final d
                                in snapshot.data?.desks ?? <DeskView>[])
                              if (d.id != item.deskId) d,
                          ];
                          if (others.isEmpty) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppTheme.spaceLG,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<int>(
                                    initialValue: _moveTo,
                                    decoration: const InputDecoration(
                                      labelText: 'Move to desk',
                                    ),
                                    items: [
                                      for (final d in others)
                                        DropdownMenuItem(
                                          value: d.id,
                                          child: Text(d.name),
                                        ),
                                    ],
                                    onChanged: (v) =>
                                        setState(() => _moveTo = v),
                                  ),
                                ),
                                const SizedBox(width: AppTheme.spaceSM),
                                OutlinedButton(
                                  onPressed: _moveTo == null
                                      ? null
                                      : () => _do(() async {
                                          await ApiService().moveItem(
                                            item.id,
                                            _moveTo!,
                                          );
                                          _moveTo = null;
                                        }, 'Moved'),
                                  child: const Text('Move'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    if (canChange)
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _bin,
                              decoration: const InputDecoration(
                                labelText: 'Bin',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppTheme.spaceSM),
                          OutlinedButton(
                            onPressed: () => _do(
                              () => ApiService().setBin(item.id, _bin.text),
                              'Bin saved',
                            ),
                            child: const Text('Save'),
                          ),
                        ],
                      ),
                    const SizedBox(height: AppTheme.spaceLG),
                    if (item.status == ItemStatus.received && canChange)
                      OutlinedButton(
                        onPressed: () => _do(
                          () => ApiService().retryPipeline(item.id),
                          'Queued to be read and listed again',
                        ),
                        child: const Text('Try listing it again'),
                      ),
                    if (active && canChange) ...[
                      const SizedBox(height: AppTheme.spaceLG),
                      FilledButton.icon(
                        onPressed: () async {
                          final done = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(
                              builder: (_) => _CounterHandOver(item: item),
                            ),
                          );
                          if (done == true && mounted) {
                            setState(() {
                              _item = ApiService().adminItem(widget.itemId);
                            });
                          }
                        },
                        icon: const Icon(Icons.how_to_reg_outlined),
                        label: const Text('Hand over at the counter'),
                      ),
                      Text(
                        'For someone here in person with no claim in the app.',
                        style: text.bodySmall,
                      ),
                      const SizedBox(height: AppTheme.spaceLG),
                      TextField(
                        controller: _note,
                        decoration: const InputDecoration(
                          labelText: 'Disposal note (donated, recycled...)',
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceSM),
                      OutlinedButton(
                        onPressed: () => _do(
                          () => ApiService().disposeItem(
                            item.id,
                            note: _note.text.trim().isEmpty
                                ? null
                                : _note.text.trim(),
                          ),
                          'Recorded as disposed',
                        ),
                        child: const Text('Record as disposed'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Whether the desk has a match for what it logged: the open loss reports
/// that may be for the item, each opening the report and its notes.
class _ItemReports extends StatefulWidget {
  const _ItemReports({super.key, required this.itemId, required this.listed});

  final int itemId;

  /// Listed for seekers yet: until then no report can have seen it.
  final bool listed;

  @override
  State<_ItemReports> createState() => _ItemReportsState();
}

class _ItemReportsState extends State<_ItemReports> {
  late Future<List<ReportView>> _reports = ApiService().itemReports(
    widget.itemId,
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final small = text.bodySmall?.copyWith(color: AppTheme.textSecondary);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Open reports that may be for it', style: text.titleMedium),
            if (!widget.listed)
              Text(
                'Not listed yet. Once it is, every open report is checked '
                'against it, and you get a notice.',
                style: small,
              )
            else
              FutureBuilder<List<ReportView>>(
                future: _reports,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text('Couldn’t load reports.', style: small);
                  }
                  final reports = snapshot.data;
                  if (reports == null) return const LinearProgressIndicator();
                  if (reports.isEmpty) {
                    return Text(
                      'No open report matches it yet. New reports are checked '
                      'against it, and you get a notice if one does.',
                      style: small,
                    );
                  }
                  return Column(
                    children: [
                      for (final r in reports)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            r.alerted
                                ? Icons.notifications_active_outlined
                                : Icons.person_search_outlined,
                          ),
                          title: Text(
                            r.text.isEmpty ? '(details only)' : r.text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            [
                              'Report #${r.reportId} by ${r.seeker}',
                              'filed ${shortDate(r.filedAt)}',
                              if (r.alerted) 'not searched since it was listed',
                            ].join(' · '),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    _ReportPage(reportId: r.reportId),
                              ),
                            );
                            if (mounted) {
                              setState(() {
                                _reports = ApiService().itemReports(
                                  widget.itemId,
                                );
                              });
                            }
                          },
                        ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// Hands an item to someone at the counter who has no claim in the app,
/// the way desks do it: they describe it before you show it, you check
/// their photo ID, write down who took it, and sign by handing it over.
class _CounterHandOver extends StatefulWidget {
  const _CounterHandOver({required this.item});

  final AdminItemView item;

  @override
  State<_CounterHandOver> createState() => _CounterHandOverState();
}

class _CounterHandOverState extends State<_CounterHandOver> {
  final _described = TextEditingController();
  final _name = TextEditingController();
  final _contact = TextEditingController();
  bool _idChecked = false;
  bool _busy = false;
  Future<List<MatchNote>>? _notes;

  @override
  void dispose() {
    _described.dispose();
    _name.dispose();
    _contact.dispose();
    super.dispose();
  }

  bool get _ready =>
      _described.text.trim().isNotEmpty &&
      _name.text.trim().isNotEmpty &&
      _idChecked;

  void _compare() {
    final notes = ApiService().checkDescription(
      widget.item.id,
      _described.text,
    );
    setState(() {
      _notes = notes;
    });
  }

  Future<void> _handOver() async {
    setState(() => _busy = true);
    try {
      await ApiService().returnInPerson(
        widget.item.id,
        ownerName: _name.text.trim(),
        ownerContact: _contact.text.trim().isEmpty
            ? null
            : _contact.text.trim(),
        described: _described.text.trim(),
        idChecked: _idChecked,
      );
      if (!mounted) return;
      _show(context, 'Handed over to ${_name.text.trim()}');
      Navigator.of(context).pop(true);
    } on ClaimRejected catch (e) {
      if (mounted) _show(context, e.reason, error: true);
    } catch (_) {
      if (mounted) _show(context, 'That didn’t work. Try again.', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final item = widget.item;
    return Scaffold(
      appBar: PageBar(title: Text('Hand over #${item.id}')),
      body: SmoothScroll(
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: AppTheme.pagePadding(
            context,
          ).copyWith(top: AppTheme.spaceLG, bottom: AppTheme.space2XL),
          children: [
            Text(
              '${item.category}${item.bin == null ? '' : ' · bin ${item.bin}'}',
              style: text.titleLarge,
            ),
            const SizedBox(height: AppTheme.spaceLG),
            Text('1. Ask them to describe it', style: text.titleMedium),
            Text(
              'Before you show it: what it is, its colour, marks, what is '
              'inside, where they lost it.',
              style: text.bodySmall,
            ),
            const SizedBox(height: AppTheme.spaceSM),
            TextField(
              controller: _described,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'What they said',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: _described.text.trim().isEmpty ? null : _compare,
                child: const Text('Compare with your record'),
              ),
            ),
            if (_notes case final notes?)
              FutureBuilder<List<MatchNote>>(
                future: notes,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Couldn’t compare it. Check by eye.');
                  }
                  final found = snapshot.data;
                  if (found == null) return const LinearProgressIndicator();
                  return Padding(
                    padding: const EdgeInsets.only(top: AppTheme.spaceSM),
                    child: _Comparison(notes: found),
                  );
                },
              ),
            const Divider(height: AppTheme.space2XL),
            Text('2. Check their photo ID', style: text.titleMedium),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _idChecked,
              onChanged: (v) => setState(() => _idChecked = v ?? false),
              title: const Text('I checked their photo ID'),
              subtitle: const Text(
                'Student or government ID, with the name they give below.',
              ),
            ),
            const Divider(height: AppTheme.space2XL),
            Text('3. Who is taking it', style: text.titleMedium),
            const SizedBox(height: AppTheme.spaceSM),
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Name on their ID',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            TextField(
              controller: _contact,
              decoration: const InputDecoration(
                labelText: 'Email or phone (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppTheme.spaceLG),
            FilledButton(
              onPressed: _ready && !_busy ? _handOver : null,
              child: const Text('Hand it over'),
            ),
            const SizedBox(height: AppTheme.spaceXS),
            Text(
              'You sign for this hand-over. Anyone else’s open claim on it '
              'ends, and they are told.',
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Where a claim stands for staff; once released, where its pickup stands.
String _claimLabel(
  ClaimStatus status, {
  DateTime? collectBy,
  DateTime? collectedAt,
}) => switch (status) {
  ClaimStatus.challenged => 'Waiting for the claimant’s answers',
  ClaimStatus.inReview => 'Needs a decision',
  ClaimStatus.notVerified => 'Challenge not passed',
  ClaimStatus.released when collectedAt != null =>
    'Collected ${shortDate(collectedAt.toLocal())}',
  ClaimStatus.released when collectBy != null =>
    'Ready for pickup, collect by ${shortDate(collectBy.toLocal())}'
        '${collectBy.isBefore(DateTime.now()) ? ' (overdue)' : ''}',
  // Released before pickup codes.
  ClaimStatus.released => 'Released',
  ClaimStatus.rejected => 'Rejected',
};

/// How staff read each field of a loss report.
const _fieldLabels = {
  LossFieldType.category: 'What it is',
  LossFieldType.colour: 'Colour',
  LossFieldType.brand: 'Brand',
  LossFieldType.material: 'Material',
  LossFieldType.marks: 'Marks',
  LossFieldType.place: 'Where they lost it',
};

/// An item's state in the words staff use.
String _itemStatusLabel(ItemStatus status) => switch (status) {
  ItemStatus.received => 'Not listed yet',
  ItemStatus.active => 'Listed',
  ItemStatus.claimed => 'Ready for pickup',
  ItemStatus.matched => 'Matched',
  ItemStatus.closed => 'Collected',
  ItemStatus.disposed => 'Disposed of',
};

/// The evidence packet: itemised, computed by rule, nothing narrated.
class _PacketPage extends StatefulWidget {
  const _PacketPage({required this.claimId});

  final int claimId;

  @override
  State<_PacketPage> createState() => _PacketPageState();
}

class _PacketPageState extends State<_PacketPage> {
  late final Future<EvidencePacket> _packet = ApiService().evidencePacket(
    widget.claimId,
  );
  late final Future<ClaimPhotos?> _photos = ApiService()
      .claimPhotos(widget.claimId)
      .then<ClaimPhotos?>((p) => p)
      .catchError((_) => null);
  final _reason = TextEditingController();
  bool _possession = false;
  bool _busy = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _act(Future<void> Function() action, String done) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done)));
      Navigator.of(context).pop();
    } on ClaimRejected catch (e) {
      _show(e.reason);
    } catch (_) {
      _show('That didn’t work. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));

  String? get _why => _reason.text.trim().isEmpty ? null : _reason.text.trim();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: PageBar(title: Text('Claim #${widget.claimId}')),
      body: FutureBuilder<EvidencePacket>(
        future: _packet,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Couldn’t load this claim.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final p = snapshot.data!;
          final decidable =
              p.status == ClaimStatus.inReview ||
              p.status == ClaimStatus.notVerified;
          // Never answered: it can be closed, not released.
          final unanswered = p.status == ClaimStatus.challenged;
          return SmoothScroll(
            builder: (context, scroll) => ListView(
              controller: scroll,
              padding: AppTheme.pagePadding(
                context,
              ).copyWith(top: AppTheme.spaceLG, bottom: AppTheme.space2XL),
              children: [
                TwoPane(
                  start: [
                    Text(
                      '${p.category} · '
                      '${_claimLabel(p.status, collectBy: p.collectBy, collectedAt: p.collectedAt)}',
                      style: text.titleLarge,
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    _ClaimedItem(itemId: p.itemId),
                    const SizedBox(height: AppTheme.spaceMD),
                    Text(
                      'Their report against your record',
                      style: text.titleMedium,
                    ),
                    const SizedBox(height: AppTheme.spaceXS),
                    _Comparison(notes: p.matchNotes),
                    const Divider(height: AppTheme.space2XL),
                    Text('What they sent', style: text.titleMedium),
                    Text(
                      'Their loss report, answers and photos come to the desk '
                      'holding the item. Only staff here see them.',
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    _row(
                      'They reported',
                      p.reportText.isEmpty ? '(details only)' : p.reportText,
                    ),
                    for (final f in p.reportFields)
                      _row(
                        _fieldLabels[f.field] ?? f.field.name,
                        '${f.value}${f.sure ? '' : ' (not sure)'}',
                      ),
                    if (p.reportLostAt case final lost?)
                      _row('Lost on', shortDate(lost.toLocal())),
                    if (p.reportHasPhoto || p.photoCheck != null)
                      FutureBuilder<ClaimPhotos?>(
                        future: _photos,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const LinearProgressIndicator();
                          }
                          final sent = snapshot.data;
                          final photos = [
                            if (sent?.claimant case final c?)
                              ('Their own photo', c),
                            if (sent?.report case final r?)
                              ('On their report', r),
                          ];
                          return photos.isEmpty
                              ? const Text(
                                  'Their photo was deleted under retention.',
                                )
                              : _PhotoStrip(photos: photos);
                        },
                      ),
                  ],
                  end: [
                    const Divider(height: AppTheme.space2XL),
                    const Row(
                      children: [
                        AiTag(label: 'AI graded'),
                        SizedBox(width: AppTheme.spaceSM),
                        Expanded(
                          child: Text(
                            'Answers are graded by AI. A suggestion only: you decide.',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spaceMD),
                    _row('Evidence tier', '${p.tier}: ${p.tierReason}'),
                    _row(
                      'Challenge',
                      p.unverifiable
                          ? 'Not possible: too few features'
                          : '${p.consistent} of ${p.answers.length} consistent, '
                                '${p.required} needed: '
                                '${p.passed ? 'passed' : 'not passed'}',
                    ),
                    _row(
                      'Report timing',
                      p.reportPredatesListing
                          ? 'Reported lost before the item was listed'
                          : 'Reported after the item was listed',
                    ),
                    _row('Identity', p.identity),
                    const Divider(height: AppTheme.space2XL),
                    for (final a in p.answers)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.spaceMD),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.question, style: text.titleSmall),
                              const SizedBox(height: AppTheme.spaceSM),
                              _row('On record (${a.source})', a.sealedDetail),
                              _row('Claimant said', a.answer),
                              _row('Graded by AI', a.result.name),
                            ],
                          ),
                        ),
                      ),
                    if (p.photoCheck case final check?) ...[
                      const Divider(height: AppTheme.space2XL),
                      Row(
                        children: [
                          Text(
                            'Their photo against the record',
                            style: text.titleMedium,
                          ),
                          const SizedBox(width: AppTheme.spaceSM),
                          const AiTag(),
                        ],
                      ),
                      Text(
                        'Compared with the record by AI, detail by detail. Not a '
                        'decision, and not counted in the tier.',
                        style: text.bodySmall,
                      ),
                      const SizedBox(height: AppTheme.spaceSM),
                      _row('Status', _photoStatus(check)),
                      _row('Date', check.takenNote),
                      for (final r in check.rows)
                        _row(r.detail, switch (r.result) {
                          PhotoMatch.matches => 'Matches',
                          PhotoMatch.differs => 'Differs',
                          PhotoMatch.cantTell => 'Can’t tell',
                        }),
                    ],
                    if (decidable) ...[
                      const SizedBox(height: AppTheme.spaceLG),
                      CheckboxListTile(
                        value: _possession,
                        onChanged: (v) =>
                            setState(() => _possession = v ?? false),
                        title: const Text('Proved it in person'),
                        subtitle: const Text(
                          'The device unlocked, or the serial matched a receipt',
                        ),
                      ),
                      TextField(
                        controller: _reason,
                        decoration: const InputDecoration(
                          labelText:
                              'Reason (needed to release on weak evidence)',
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceLG),
                      Wrap(
                        spacing: AppTheme.spaceSM,
                        runSpacing: AppTheme.spaceSM,
                        children: [
                          ElevatedButton(
                            onPressed: _busy
                                ? null
                                : () => _act(
                                    () => ApiService().releaseClaim(
                                      widget.claimId,
                                      possessionProof: _possession,
                                      reason: _why,
                                    ),
                                    'Released',
                                  ),
                            child: const Text('Release'),
                          ),
                          OutlinedButton(
                            onPressed: _busy
                                ? null
                                : () => _act(
                                    () => ApiService().rejectClaim(
                                      widget.claimId,
                                      reason: _why,
                                    ),
                                    'Rejected',
                                  ),
                            child: const Text('Reject'),
                          ),
                        ],
                      ),
                    ],
                    if (unanswered) ...[
                      const SizedBox(height: AppTheme.spaceLG),
                      TextField(
                        controller: _reason,
                        decoration: const InputDecoration(labelText: 'Reason'),
                      ),
                      const SizedBox(height: AppTheme.spaceSM),
                      OutlinedButton(
                        onPressed: _busy
                            ? null
                            : () => _act(
                                () => ApiService().rejectClaim(
                                  widget.claimId,
                                  reason: _why,
                                ),
                                'Closed',
                              ),
                        child: const Text('Close unanswered claim'),
                      ),
                    ],
                    if (p.status == ClaimStatus.released &&
                        p.collectedAt == null &&
                        (p.collectBy?.isBefore(DateTime.now()) ?? false)) ...[
                      const SizedBox(height: AppTheme.spaceLG),
                      Text(
                        'Not collected by ${shortDate(p.collectBy!.toLocal())}.',
                        style: text.titleSmall,
                      ),
                      const Text(
                        'Put it back on the shelf: it is listed again, they are '
                        'told, and they can claim it again.',
                      ),
                      const SizedBox(height: AppTheme.spaceSM),
                      OutlinedButton(
                        onPressed: _busy
                            ? null
                            : () => _act(
                                () =>
                                    ApiService().putBackOnShelf(widget.claimId),
                                'Back on the shelf',
                              ),
                        child: const Text('Put it back on the shelf'),
                      ),
                    ],
                    if (p.status == ClaimStatus.notVerified ||
                        p.status == ClaimStatus.rejected)
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => _act(
                                () => ApiService().allowRetry(widget.claimId),
                                'They can try once more',
                              ),
                        child: const Text('Allow another try, in person'),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _photoStatus(PhotoCheckView check) => [
    switch (check.status) {
      PhotoCheckStatus.pending =>
        'Being checked. Open the claim again in a '
            'minute.',
      PhotoCheckStatus.done => 'Added ${shortDate(check.addedAt)}, checked.',
      PhotoCheckStatus.failed => 'Couldn’t be checked. Decide without it.',
    },
    if (check.purged)
      'The photo was deleted under retention; the results stay.',
  ].join(' ');

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: AppTheme.spaceSM),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value),
      ],
    ),
  );
}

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

/// The sharp photos the desk took of [item], with the one of what is
/// inside, and the blurred image seekers get. Only the desk holding it
/// loads them.
class _StaffPhotos extends StatefulWidget {
  const _StaffPhotos({required this.item});

  final AdminItemView item;

  @override
  State<_StaffPhotos> createState() => _StaffPhotosState();
}

class _StaffPhotosState extends State<_StaffPhotos> {
  late final Future<ItemPhotos?> _photos = ApiService()
      .itemPhotos(widget.item.id)
      .then<ItemPhotos?>((p) => p)
      .catchError((_) => null);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return FutureBuilder<ItemPhotos?>(
      future: _photos,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 160,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final p = snapshot.data;
        if (p == null) return const Text('Couldn’t load the photos.');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Photos (staff at this desk only)', style: text.titleSmall),
            const SizedBox(height: AppTheme.spaceXS),
            _PhotoStrip(
              photos: [
                for (final (i, b) in p.photos.indexed) ('Photo ${i + 1}', b),
                if (p.contents case final c?) ('Inside', c),
              ],
            ),
            if (widget.item.blurredImageUrl case final url?) ...[
              const SizedBox(height: AppTheme.spaceSM),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    child: Image.network(
                      url,
                      width: 56,
                      height: 42,
                      fit: BoxFit.cover,
                      cacheWidth: decodeWidth(context, 56),
                      gaplessPlayback: true,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceSM),
                  Expanded(
                    child: Text(
                      'What students see: blurred, with nothing personal.',
                      style: text.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Labelled photos side by side; tap one to see it full size.
class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({required this.photos});

  /// Each photo's label, and the photo as base64.
  final List<(String, String)> photos;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) return const Text('No photos.');
    return SizedBox(
      height: 160,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: photos.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppTheme.spaceSM),
        itemBuilder: (context, i) {
          final (label, bytes) = photos[i];
          return InkWell(
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => Dialog(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: InteractiveViewer(child: Base64Image(bytes)),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppTheme.spaceSM),
                      child: Text(label),
                    ),
                  ],
                ),
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    child: Base64Image(
                      bytes,
                      fit: BoxFit.cover,
                      width: 120,
                      shownWidth: 120,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(label, style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The staff pages a notice in the inbox opens.
Widget staffClaimPage(int claimId) => _PacketPage(claimId: claimId);
Widget staffItemPage(int itemId) => _ItemPage(itemId: itemId);
Widget staffReportPage(int reportId) => _ReportPage(reportId: reportId);
