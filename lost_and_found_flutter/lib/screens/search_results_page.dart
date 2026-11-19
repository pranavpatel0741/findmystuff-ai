import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../config/theme.dart';
import '../services/api_service.dart';
import '../utils/dates.dart';
import '../widgets/ai_tag.dart';

/// Why a seeker sees what they see, shown with every list of results.
const _why = [
  'Your description was compared with every item at every desk, by meaning, '
      'not exact words. These stood out from the rest.',
  'Newest first, with no scores or ranking: you’ll know your own item when '
      'you see it.',
  'Photos are blurred on purpose. You’ll recognise yours; nobody else can '
      'read its details.',
];

/// What a seeker sees after describing their item: found items at every
/// desk that could be it, newest first. Only blurred photos, category, date
/// and the desk holding each, and no scores or ranking: you'll know your own
/// item when you see it.
class SearchResultsPage extends StatefulWidget {
  const SearchResultsPage({super.key, required this.result});

  final LossReportResult result;

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  late LossReportResult _result = widget.result;
  bool _searching = false;

  Future<void> _searchAgain() async {
    setState(() => _searching = true);
    try {
      final result = await ApiService().searchAgain(_result.reportId);
      if (mounted) setState(() => _result = result);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Couldn’t search. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _result.items;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Could one of these be yours?'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
        ),
        actions: [
          IconButton(
            tooltip: 'Search again',
            onPressed: _searching ? null : _searchAgain,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: AppTheme.getResponsivePadding(context),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 72,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: AppTheme.spaceMD),
                    Text(
                      'Nothing like it has been handed in yet',
                      style: text.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    Text(
                      'Your report is saved. Search again from My reports '
                      'whenever you like.',
                      style: text.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppTheme.spaceLG),
                    const AiNote(
                      title: 'Why nothing showed up',
                      points: [
                        'Your description was compared with every item at '
                            'every desk. None stood out enough to show you.',
                        'Items are handed in every day: we keep checking '
                            'new ones against your report.',
                      ],
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: AppTheme.getResponsivePadding(context).copyWith(
                top: AppTheme.spaceLG,
                bottom: AppTheme.space2XL,
              ),
              children: [
                const AiNote(
                  title: 'Why these results?',
                  points: _why,
                ),
                const SizedBox(height: AppTheme.spaceLG),
                for (final item in items)
                  _ResultCard(item: item, reportId: _result.reportId),
              ],
            ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.item, required this.reportId});

  final ItemSummary item;
  final int reportId;

  Future<void> _claim(BuildContext context) async {
    try {
      final challenge = await ApiService().openClaim(reportId, item.id);
      if (context.mounted) context.push('/claim', extra: challenge);
    } on ClaimRejected catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.reason)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Couldn’t start a claim. Try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = item.dateLostFound.toLocal();
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMD),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: item.imageUrl == null
                ? Container(
                    color: AppTheme.surfaceColor,
                    child: const Icon(Icons.image_outlined, size: 48),
                  )
                : Image.network(item.imageUrl!, fit: BoxFit.cover),
          ),
          ListTile(
            title: Text(item.category),
            trailing: item.type == ItemType.found
                ? TextButton(
                    onPressed: () => _claim(context),
                    child: const Text('This is mine'),
                  )
                : null,
            subtitle: Text(
              [
                '${item.type == ItemType.found ? 'Found' : 'Lost'} '
                    '${shortDate(date)}',
                if (item.heldAt != null) 'At ${item.heldAt}',
              ].join(' · '),
            ),
          ),
        ],
      ),
    );
  }
}
