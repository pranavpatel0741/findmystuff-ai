part of '../admin_claims_page.dart';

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
      showMessage(context, done);
      Navigator.of(context).pop();
    } on ClaimRejected catch (e) {
      if (mounted) showMessage(context, e.reason, error: true);
    } catch (_) {
      if (mounted) {
        showMessage(context, 'That didn’t work. Try again.', error: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
                            semanticLabel: 'Photo of item #${item.id}',
                          );
                        }
                        return switch (item.blurredImageUrl) {
                          final url? => Image.network(
                            url,
                            fit: BoxFit.cover,
                            cacheWidth: decodeWidth(context, 88),
                            gaplessPlayback: true,
                            semanticLabel: 'Blurred photo of item #${item.id}',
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
