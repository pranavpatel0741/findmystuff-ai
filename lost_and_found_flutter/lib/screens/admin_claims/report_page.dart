part of '../admin_claims_page.dart';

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
      showMessage(context, 'Sent. They’ll see it on their home page.');
    } on ClaimRejected catch (e) {
      if (mounted) showMessage(context, e.reason, error: true);
    } catch (_) {
      if (mounted) {
        showMessage(context, 'Couldn’t send it. Try again.', error: true);
      }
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
                                        semanticLabel:
                                            'Blurred photo of item #${m.itemId}',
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
