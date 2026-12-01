part of '../admin_claims_page.dart';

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
      showMessage(context, done);
      setState(() {
        _item = ApiService().adminItem(widget.itemId);
      });
    } on ClaimRejected catch (e) {
      if (mounted) showMessage(context, e.reason, error: true);
    } catch (_) {
      if (mounted) {
        showMessage(context, 'That didn’t work. Try again.', error: true);
      }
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
                  start: _about(item, text, canChange: canChange),
                  end: [
                    if (item.seesDetails)
                      ..._record(
                        item,
                        text,
                        active: active,
                        canChange: canChange,
                      ),
                    const Divider(height: AppTheme.space2XL),
                    if (canChange && active) _moveToDesk(item),
                    if (canChange) _binRow(item),
                    const SizedBox(height: AppTheme.spaceLG),
                    if (item.status == ItemStatus.received && canChange)
                      OutlinedButton(
                        onPressed: () => _do(
                          () => ApiService().retryPipeline(item.id),
                          'Queued to be read and listed again',
                        ),
                        child: const Text('Try listing it again'),
                      ),
                    if (active && canChange) ..._handOverOrDispose(item, text),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// What it is and where it is, what is known about it and, at its desk,
  /// the reports it may answer and how the AI read it.
  List<Widget> _about(
    AdminItemView item,
    TextTheme text, {
    required bool canChange,
  }) => [
    if (item.seesDetails && !item.purged)
      _StaffPhotos(item: item)
    else if (item.blurredImageUrl != null)
      AspectRatio(
        aspectRatio: 4 / 3,
        child: Image.network(
          item.blurredImageUrl!,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          semanticLabel: 'Blurred photo of the found item',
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
        style: text.bodySmall?.copyWith(color: AppTheme.textSecondary),
      )
    else if (!canChange)
      Text(
        'Only staff at ${item.heldAt} can change, move or release '
        'it.',
        style: text.bodySmall?.copyWith(color: AppTheme.textSecondary),
      ),
    if (item.handedOverInPerson case final handed?) ...[
      const SizedBox(height: AppTheme.spaceSM),
      Text('Handed over in person', style: text.titleSmall),
      Text(handed),
    ],
    if (item.purged) const Text('Photos and sealed detail have been deleted.'),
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
  ];

  /// What only the desk holding it sees: the intake check, what questions
  /// can be built from, and the details staff add.
  List<Widget> _record(
    AdminItemView item,
    TextTheme text, {
    required bool active,
    required bool canChange,
  }) => [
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
        style: text.bodySmall?.copyWith(color: AppTheme.textSecondary),
      ),
    for (final d in item.privateDetails)
      _privateDetail(
        item,
        d,
        removable: active && !item.purged && canChange,
      ),
    if (active && !item.purged && canChange) ..._detailForm(item),
  ];

  Widget _privateDetail(
    AdminItemView item,
    PrivateDetail d, {
    required bool removable,
  }) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(d.detail),
    subtitle: Text('${_detailKinds[d.kind] ?? d.kind} · ${d.addedBy}'),
    trailing: removable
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
  );

  /// Adds a detail only the owner would know, for the questions.
  List<Widget> _detailForm(AdminItemView item) => [
    const SizedBox(height: AppTheme.spaceSM),
    DropdownButtonFormField<String>(
      initialValue: _detailKind,
      decoration: const InputDecoration(labelText: 'Which question it answers'),
      items: [
        for (final e in _detailKinds.entries)
          DropdownMenuItem(
            value: e.key,
            child: Text(e.value),
          ),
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
  ];

  /// Moves it to another desk, when there is one.
  Widget _moveToDesk(AdminItemView item) => FutureBuilder<StaffDesks?>(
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
                decoration: const InputDecoration(labelText: 'Move to desk'),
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
  );

  Widget _binRow(AdminItemView item) => Row(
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
  );

  /// Hands it over at the counter, or records it as disposed of.
  List<Widget> _handOverOrDispose(AdminItemView item, TextTheme text) => [
    const SizedBox(height: AppTheme.spaceLG),
    FilledButton.icon(
      onPressed: () => _handOverAtCounter(item),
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
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        ),
        'Recorded as disposed',
      ),
      child: const Text('Record as disposed'),
    ),
  ];

  Future<void> _handOverAtCounter(AdminItemView item) async {
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => _CounterHandOver(item: item)),
    );
    if (done == true && mounted) {
      setState(() {
        _item = ApiService().adminItem(widget.itemId);
      });
    }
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
