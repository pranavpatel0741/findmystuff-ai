import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../config/theme.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../utils/dates.dart';
import '../widgets/agent_access_panel.dart';

/// Desk staff's home: what needs attention, claims to decide, and items at
/// the desk. Every release is signed here by a person (I4); staff see
/// sealed text but never the sharp photos, which stay on the server (I5).
/// Staff see their own desk unless they switch to every desk.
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
  bool _allDesks = false;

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
            FutureBuilder<StaffDesks?>(
              future: _desks,
              builder: (context, snapshot) {
                final mine = snapshot.data?.mine;
                // Staff at no desk see every desk anyway.
                if (mine == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(right: AppTheme.spaceSM),
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      const ButtonSegment(value: false, label: Text('My desk')),
                      const ButtonSegment(
                        value: true,
                        label: Text('All desks'),
                      ),
                    ],
                    selected: {_allDesks},
                    onSelectionChanged: (s) =>
                        setState(() => _allDesks = s.single),
                  ),
                );
              },
            ),
            IconButton(
              tooltip: 'Profile',
              icon: const Icon(Icons.person_outline),
              onPressed: () => context.go('/profile'),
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
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Claims'),
              Tab(text: 'Reports'),
              Tab(text: 'Items'),
              Tab(text: 'Assistants'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Keyed by the switch, so each tab loads again when it changes.
            _OverviewTab(
              key: ValueKey('overview $_allDesks'),
              allDesks: _allDesks,
            ),
            _ClaimsTab(key: ValueKey('claims $_allDesks'), allDesks: _allDesks),
            const _ReportsTab(),
            _ItemsTab(key: ValueKey('items $_allDesks'), allDesks: _allDesks),
            const AgentAccessPanel(kind: AgentKind.staff),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.go('/report-found'),
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const Text('Log a found item'),
        ),
      ),
    );
  }
}

void _show(BuildContext context, String message, {bool error = false}) =>
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : null,
      ),
    );

class _OverviewTab extends StatefulWidget {
  const _OverviewTab({super.key, required this.allDesks});

  final bool allDesks;

  @override
  State<_OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<_OverviewTab> {
  late Future<AdminOverview> _overview = _fetch();

  Future<AdminOverview> _fetch() =>
      ApiService().adminOverview(allDesks: widget.allDesks);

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
      setState(() => _overview = _fetch());
    } catch (_) {
      if (mounted) _show(context, 'Retention run failed', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AdminOverview>(
      future: _overview,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Only staff can see this.'));
        }
        final o = snapshot.data;
        if (o == null) return const Center(child: CircularProgressIndicator());
        final counts = {
          'Handed in, not listed yet': o.receivedNotListed,
          'Details to check on the item': o.detailsToCheck,
          'Personal details in photos': o.personalDetailsFlagged,
          'Can’t be verified by questions': o.unverifiable,
          'Due for disposal': o.dueForDisposal,
          'Claims needing a decision': o.claimsInReview,
          'Claims waiting for answers': o.claimsChallenged,
          'Claims not verified': o.claimsNotVerified,
          'Released': o.claimsReleased,
          'Rejected': o.claimsRejected,
          'Open loss reports': o.openReports,
          'Reports with new possible matches': o.reportsWithNewMatches,
        };
        return ListView(
          padding: AppTheme.getResponsivePadding(context),
          children: [
            for (final e in counts.entries)
              ListTile(title: Text(e.key), trailing: Text('${e.value}')),
            const SizedBox(height: AppTheme.spaceLG),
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
        );
      },
    );
  }
}

class _ClaimsTab extends StatefulWidget {
  const _ClaimsTab({super.key, required this.allDesks});

  final bool allDesks;

  @override
  State<_ClaimsTab> createState() => _ClaimsTabState();
}

class _ClaimsTabState extends State<_ClaimsTab> {
  late Future<List<ClaimQueueEntry>> _queue = _fetch();

  Future<List<ClaimQueueEntry>> _fetch() =>
      ApiService().claimQueue(allDesks: widget.allDesks);

  void _reload() => setState(() => _queue = _fetch());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ClaimQueueEntry>>(
      future: _queue,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Only staff can review claims.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final claims = snapshot.data!;
        if (claims.isEmpty) {
          return const Center(child: Text('No claims yet'));
        }
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: ListView(
            padding: AppTheme.getResponsivePadding(context),
            children: [
              for (final c in claims)
                Card(
                  child: ListTile(
                    title: Text('${c.category} · claim #${c.claimId}'),
                    subtitle: Text(_statusLabel(c.status)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _PacketPage(claimId: c.claimId),
                        ),
                      );
                      _reload();
                    },
                  ),
                ),
            ],
          ),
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

class _ReportsTabState extends State<_ReportsTab> {
  late Future<List<ReportView>> _reports = ApiService().openReports();

  void _reload() => setState(() => _reports = ApiService().openReports());

  @override
  Widget build(BuildContext context) {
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
          return const Center(child: Text('No open loss reports'));
        }
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: ListView(
            padding: AppTheme.getResponsivePadding(context),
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
        );
      },
    );
  }
}

/// One loss report: the seeker's words and details, then each item it was
/// shown with match notes. The notes are for staff: told to a seeker,
/// they would say which answers the record bears out.
class _ReportPage extends StatelessWidget {
  const _ReportPage({required this.reportId});

  final int reportId;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text('Report #$reportId')),
      body: FutureBuilder<ReportMatches>(
        future: ApiService().reportMatches(reportId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Couldn’t load this report.'));
          }
          final data = snapshot.data;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final r = data.report;
          return ListView(
            padding: AppTheme.getResponsivePadding(
              context,
            ).copyWith(top: AppTheme.spaceLG, bottom: AppTheme.space2XL),
            children: [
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
                        '${f.field.name}: ${f.value}'
                        '${f.sure ? '' : ' (not sure)'}',
                      ),
                    ),
                ],
              ),
              const Divider(height: AppTheme.space2XL),
              Text('Items it was shown', style: text.titleMedium),
              Text(
                'Closest match in the latest search first. Match notes are '
                'word matches against each record, not a decision. Staff '
                'only: never tell the seeker.',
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
                                ),
                              ),
                              const SizedBox(width: AppTheme.spaceMD),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${m.category} · #${m.itemId}',
                                    style: text.titleSmall,
                                  ),
                                  Text(
                                    [
                                      'found at ${m.location}',
                                      if (m.heldAt != null) 'at ${m.heldAt}',
                                      shortDate(m.intakeDate),
                                      m.status.name,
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
                        if (m.notes.isEmpty)
                          const Text('The report gave no details to compare.'),
                        for (final n in m.notes) _MatchNoteRow(n),
                        Wrap(
                          spacing: AppTheme.spaceSM,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => _ItemPage(itemId: m.itemId),
                                ),
                              ),
                              child: const Text('Open item'),
                            ),
                            if (m.claimId case final claimId?)
                              TextButton(
                                onPressed: () => Navigator.of(context).push(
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
          );
        },
      ),
    );
  }
}

/// One match note: what the seeker said, and whether the record agrees.
class _MatchNoteRow extends StatelessWidget {
  const _MatchNoteRow(this.note);

  final MatchNote note;

  @override
  Widget build(BuildContext context) {
    final (icon, colour, label) = switch (note.outcome) {
      MatchOutcome.agrees => (
        Icons.check_circle_outline,
        Colors.green,
        'agrees',
      ),
      MatchOutcome.differs => (Icons.error_outline, Colors.orange, 'differs'),
      MatchOutcome.notOnRecord => (
        Icons.remove_circle_outline,
        Colors.grey,
        'not on record',
      ),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceXS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colour, size: 20),
          const SizedBox(width: AppTheme.spaceSM),
          Expanded(
            child: Text(
              '${note.field}: “${note.said}”'
              '${note.sure ? '' : ' (not sure)'} — $label'
              '${note.onRecord == null ? '' : '. On record: ${note.onRecord}'}',
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemsTab extends StatefulWidget {
  const _ItemsTab({super.key, required this.allDesks});

  final bool allDesks;

  @override
  State<_ItemsTab> createState() => _ItemsTabState();
}

class _ItemsTabState extends State<_ItemsTab> {
  static const _filters = {
    'received': 'Not listed yet',
    'check': 'Needs a check',
    'flagged': 'Flagged',
    'disposal': 'Due for disposal',
    'all': 'All',
  };
  String _filter = 'received';
  late Future<List<AdminItemView>> _items = _fetch(_filter);

  Future<List<AdminItemView>> _fetch(String filter) =>
      ApiService().adminItems(filter, allDesks: widget.allDesks);

  void _load(String filter) => setState(() {
    _filter = filter;
    _items = _fetch(filter);
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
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
        Expanded(
          child: FutureBuilder<List<AdminItemView>>(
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
              return ListView(
                padding: AppTheme.getResponsivePadding(context),
                children: [
                  for (final item in items)
                    Card(
                      child: ListTile(
                        title: Text('${item.category} · #${item.id}'),
                        subtitle: Text(
                          [
                            item.status.name,
                            if (item.heldAt != null) item.heldAt!,
                            if (item.bin != null) 'bin ${item.bin}',
                            if (item.personalDetailsInFrames.isNotEmpty)
                              'personal details in photos',
                            if (item.unverifiable) 'unverifiable',
                            if (item.dueForDisposal) 'due for disposal',
                          ].join(' · '),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => _ItemPage(itemId: item.id),
                            ),
                          );
                          _load(_filter);
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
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

class _ItemPageState extends State<_ItemPage> {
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
      setState(() => _item = ApiService().adminItem(widget.itemId));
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
      appBar: AppBar(title: Text('Item #${widget.itemId}')),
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
          return ListView(
            padding: AppTheme.getResponsivePadding(
              context,
            ).copyWith(top: AppTheme.spaceLG, bottom: AppTheme.space2XL),
            children: [
              if (item.blurredImageUrl != null)
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.network(
                    item.blurredImageUrl!,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(height: AppTheme.spaceMD),
              Text(
                '${item.category} · ${item.status.name}',
                style: text.titleLarge,
              ),
              Text('Found at ${item.location}'),
              Text(
                item.heldAt == null
                    ? 'Not at a desk yet: any desk can take it in.'
                    : 'At ${item.heldAt}',
                style: text.titleSmall,
              ),
              if (!canChange)
                Text(
                  'Only staff at ${item.heldAt} can change, move or release '
                  'it.',
                  style: text.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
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
                    present ? 'Kept for questions' : 'Removed from questions',
                  ),
                  onRecheck: () => _do(
                    () => ApiService().recheckDetails(item.id),
                    'Checking again: refresh in a minute',
                  ),
                ),
              ],
              if (item.analysis != null) ...[
                const SizedBox(height: AppTheme.spaceMD),
                _AnalysisPanel(analysis: item.analysis!),
              ],
              const SizedBox(height: AppTheme.spaceMD),
              Text('Questions can be built from', style: text.titleMedium),
              for (final f in item.features) Text('• $f'),
              if (item.contentsInside.isNotEmpty)
                Text('Inside: ${item.contentsInside.join(', ')}'),
              if (item.finderNote != null) ...[
                const SizedBox(height: AppTheme.spaceMD),
                Text('What the finder told the desk', style: text.titleMedium),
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
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) => setState(() => _detailKind = v ?? 'damage'),
                ),
                const SizedBox(height: AppTheme.spaceSM),
                TextField(
                  controller: _detail,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    labelText: 'A detail only the owner would know',
                    hintText: 'Scratch across the base, left of the logo',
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
              const Divider(height: AppTheme.space2XL),
              if (canChange && active)
                FutureBuilder<StaffDesks?>(
                  future: _desks,
                  builder: (context, snapshot) {
                    final others = [
                      for (final d in snapshot.data?.desks ?? <DeskView>[])
                        if (d.id != item.deskId) d,
                    ];
                    if (others.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppTheme.spaceLG),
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
                              onChanged: (v) => setState(() => _moveTo = v),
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
                        decoration: const InputDecoration(labelText: 'Bin'),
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
          );
        },
      ),
    );
  }
}

String _statusLabel(ClaimStatus status) => switch (status) {
  ClaimStatus.challenged => 'Waiting for the claimant’s answers',
  ClaimStatus.inReview => 'Needs a decision',
  ClaimStatus.notVerified => 'Challenge not passed',
  ClaimStatus.released => 'Released',
  ClaimStatus.rejected => 'Rejected',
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
      appBar: AppBar(title: Text('Claim #${widget.claimId}')),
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
          return ListView(
            padding: AppTheme.getResponsivePadding(
              context,
            ).copyWith(top: AppTheme.spaceLG, bottom: AppTheme.space2XL),
            children: [
              Text(
                '${p.category} · ${_statusLabel(p.status)}',
                style: text.titleLarge,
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
                        _row('Graded', a.result.name),
                      ],
                    ),
                  ),
                ),
              if (p.photoCheck case final check?) ...[
                const Divider(height: AppTheme.space2XL),
                Text('The claimant’s own photo', style: text.titleMedium),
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
              if (p.matchNotes.isNotEmpty) ...[
                const Divider(height: AppTheme.space2XL),
                Text(
                  'Their loss report against the record',
                  style: text.titleMedium,
                ),
                Text(
                  'Word match, not a decision.',
                  style: text.bodySmall,
                ),
                const SizedBox(height: AppTheme.spaceSM),
                for (final n in p.matchNotes) _MatchNoteRow(n),
              ],
              if (decidable) ...[
                const SizedBox(height: AppTheme.spaceLG),
                CheckboxListTile(
                  value: _possession,
                  onChanged: (v) => setState(() => _possession = v ?? false),
                  title: const Text('Proved it in person'),
                  subtitle: const Text(
                    'The device unlocked, or the serial matched a receipt',
                  ),
                ),
                TextField(
                  controller: _reason,
                  decoration: const InputDecoration(
                    labelText: 'Reason (needed to release on weak evidence)',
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
