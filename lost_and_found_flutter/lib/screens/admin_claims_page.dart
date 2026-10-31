import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../config/theme.dart';
import '../services/api_service.dart';

/// Staff claim review. Every release is signed here by a person (I4):
/// nothing in the system releases an item on its own.
class AdminClaimsPage extends StatefulWidget {
  const AdminClaimsPage({super.key});

  @override
  State<AdminClaimsPage> createState() => _AdminClaimsPageState();
}

class _AdminClaimsPageState extends State<AdminClaimsPage> {
  late Future<List<ClaimQueueEntry>> _queue = ApiService().claimQueue();

  void _reload() => setState(() => _queue = ApiService().claimQueue());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Claims to review'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
        ),
        actions: [
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: FutureBuilder<List<ClaimQueueEntry>>(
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
          return ListView(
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
