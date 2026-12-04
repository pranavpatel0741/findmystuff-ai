import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../config/theme.dart';
import '../services/api_service.dart';
import 'show_message.dart';
import 'smooth_scroll.dart';

/// Connecting an AI assistant: create a token for it (shown once), see the
/// ones you have, revoke one. [kind] is staff (an MCP assistant for the
/// staff console's work) or search (a student's campus agent).
class AgentAccessPanel extends StatefulWidget {
  const AgentAccessPanel({super.key, required this.kind});

  final AgentKind kind;

  @override
  State<AgentAccessPanel> createState() => _AgentAccessPanelState();
}

class _AgentAccessPanelState extends State<AgentAccessPanel>
    with AutomaticKeepAliveClientMixin {
  // Kept while another tab shows: switching back doesn't reload it or lose
  // its place.
  @override
  bool get wantKeepAlive => true;

  late Future<List<AgentToken>> _tokens = ApiService().myAgentTokens();

  /// The name field of the connect dialog.
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _staff => widget.kind == AgentKind.staff;

  void _reload() => setState(() {
    _tokens = ApiService().myAgentTokens();
  });

  Future<void> _create() async {
    _name.text = _staff ? 'Claude Desktop' : 'Campus assistant';
    var days = 7;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: const Text('Connect an assistant'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _name,
                maxLength: 40,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              DropdownButtonFormField<int>(
                initialValue: days,
                decoration: const InputDecoration(labelText: 'Works for'),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1 day')),
                  DropdownMenuItem(value: 7, child: Text('7 days')),
                  DropdownMenuItem(value: 30, child: Text('30 days')),
                ],
                onChanged: (v) => setDialog(() => days = v ?? 7),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final created = await ApiService().createAgentToken(
        widget.kind,
        _name.text,
        days,
      );
      if (!mounted) return;
      _reload();
      await _showOnce(created.token);
    } on AgentNotAllowed catch (e) {
      if (mounted) showMessage(context, e.reason, error: true);
    } catch (_) {
      if (mounted) {
        showMessage(context, 'Couldn’t create it. Try again.', error: true);
      }
    }
  }

  Future<void> _showOnce(String token) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: const Text('Copy it now'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This is the only time it’s shown. Paste it into the assistant; '
            'anyone with it can act as your assistant until it expires or '
            'you revoke it.',
          ),
          const SizedBox(height: AppTheme.spaceMD),
          SelectableText(
            token,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          Text(
            _staff
                ? 'For Claude Desktop and similar apps, set it as '
                      'FINDMYSTUFF_TOKEN for the FindMyStuff MCP server '
                      '(see findmystuff_agents/README.md).'
                : 'Give it to your campus assistant when it asks to '
                      'connect to FindMyStuff.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      // Copying and closing are separate: a browser can refuse or stall a
      // clipboard write, and that must never trap the dialog open.
      actions: [
        TextButton(
          onPressed: () async {
            var copied = true;
            try {
              await Clipboard.setData(
                ClipboardData(text: token),
              ).timeout(const Duration(seconds: 2));
            } catch (_) {
              copied = false;
            }
            // Through the page: this `context` is the dialog's.
            if (mounted) {
              showMessage(
                this.context,
                copied ? 'Copied' : 'Select the token and copy it',
              );
            }
          },
          child: const Text('Copy'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    ),
  );

  Future<void> _revoke(AgentToken token) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Revoke “${token.label}”?'),
        content: const Text('It stops working straight away.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Revoke'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    try {
      await ApiService().revokeAgentToken(token.id);
      _reload();
    } catch (_) {
      if (mounted) {
        showMessage(context, 'Couldn’t revoke it. Try again.', error: true);
      }
    }
  }

  static String _date(DateTime d) {
    final l = d.toLocal();
    return '${l.year}-${l.month.toString().padLeft(2, '0')}-'
        '${l.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final text = Theme.of(context).textTheme;
    return FutureBuilder<List<AgentToken>>(
      future: _tokens,
      builder: (context, snapshot) {
        final tokens = [
          for (final t in snapshot.data ?? const <AgentToken>[])
            if (t.kind == widget.kind) t,
        ];
        return SmoothScroll(
          builder: (context, scroll) => ListView(
            controller: scroll,
            padding: AppTheme.getResponsivePadding(
              context,
            ).copyWith(top: AppTheme.spaceLG, bottom: AppTheme.space2XL),
            children: [
              Text(
                _staff ? 'AI assistant for staff' : 'Campus assistant',
                style: text.titleLarge,
              ),
              const SizedBox(height: AppTheme.spaceSM),
              Text(
                _staff
                    ? 'Connect an AI assistant (Claude Desktop, ChatGPT and '
                          'others that speak MCP) to read the queue, items and '
                          'claims, set bins, retry listing and close unanswered '
                          'claims. It can never release an item, dispose of '
                          'one or export data, and every change is recorded '
                          'as you.'
                    : 'Let a campus assistant search handed-in items for you. '
                          'It can only search as you; claiming stays in this '
                          'app.',
                style: text.bodyMedium,
              ),
              const SizedBox(height: AppTheme.spaceLG),
              FilledButton.icon(
                onPressed: _create,
                icon: const Icon(Icons.add_link),
                label: const Text('Connect an assistant'),
              ),
              const SizedBox(height: AppTheme.spaceLG),
              if (snapshot.hasError)
                const Text('Couldn’t load your assistants.')
              else if (!snapshot.hasData)
                const Center(child: CircularProgressIndicator())
              else if (tokens.isEmpty)
                const Text('No assistants connected.')
              else
                for (final t in tokens)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.smart_toy_outlined),
                      title: Text(t.label),
                      subtitle: Text(
                        'Last used ${_date(t.lastUsed)}'
                        '${t.expiresAt == null ? '' : ' · expires ${_date(t.expiresAt!)}'}',
                      ),
                      trailing: TextButton(
                        onPressed: () => _revoke(t),
                        child: const Text('Revoke'),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}
