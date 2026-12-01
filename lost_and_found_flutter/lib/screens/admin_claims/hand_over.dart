part of '../admin_claims_page.dart';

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
      if (mounted) showMessage(context, e.reason, error: true);
    } catch (_) {
      if (mounted) {
        showMessage(context, 'That didn’t work. Try again.', error: true);
      }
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
      showMessage(context, 'No item is waiting for that code.', error: true);
    }
    setState(() => _found = found);
  });

  Future<void> _handOver() => _run(() async {
    final done = await ApiService().handOver(_code.text.trim());
    if (!mounted) return;
    showMessage(
      context,
      'Handed over: ${done.category}, item #${done.itemId}.',
    );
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
      showMessage(context, 'Handed over to ${_name.text.trim()}');
      Navigator.of(context).pop(true);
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
