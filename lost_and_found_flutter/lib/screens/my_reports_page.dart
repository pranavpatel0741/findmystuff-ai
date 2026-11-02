import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import '../config/theme.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../utils/dates.dart';

/// My Reports Page - History of user's reports
class MyReportsPage extends StatefulWidget {
  const MyReportsPage({super.key});

  @override
  State<MyReportsPage> createState() => _MyReportsPageState();
}

class _MyReportsPageState extends State<MyReportsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              child: Image.asset(
                'assets/images/logo.png',
                width: 30,
                height: 30,
              ),
            ),
            const SizedBox(width: AppTheme.spaceSM),
            const Text('My Reports'),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Lost Items', icon: Icon(Icons.search)),
            Tab(text: 'Found Items', icon: Icon(Icons.check_circle)),
            Tab(text: 'Claims', icon: Icon(Icons.verified_outlined)),
          ],
        ),
      ),
      body: FutureBuilder<(List<Item>, List<LossReport>)>(
        future: _load(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final (allItems, lossReports) =
              snapshot.data ?? (<Item>[], <LossReport>[]);
          // Lost items filed before loss reports existed are still shown.
          final lostItems = allItems
              .where((i) => i.type == ItemType.lost)
              .toList();
          final foundItems = allItems
              .where((i) => i.type == ItemType.found)
              .toList();

          return TabBarView(
            controller: _tabController,
            children: [
              lossReports.isEmpty
                  ? _buildItemsList(lostItems, true)
                  : ListView(
                      padding: AppTheme.getResponsivePadding(context),
                      children: [
                        for (final r in lossReports) _buildLossReportCard(r),
                        for (final i in lostItems) _buildItemCard(i),
                      ],
                    ),
              _buildItemsList(foundItems, false),
              _buildClaimsList(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildItemsList(List<Item> items, bool isLost) {
    if (items.isEmpty) {
      if (isLost) {
        return _buildEmptyState(
          icon: Icons.search_off,
          title: 'No lost items reported',
          message: 'Items you report as lost will appear here',
          actionLabel: 'Report Lost Item',
          onAction: () => context.go('/report-lost'),
        );
      } else {
        return _buildEmptyState(
          icon: Icons.inbox_outlined,
          title: 'No found items reported',
          message: 'Items you report as found will appear here',
          actionLabel: 'Report Found Item',
          onAction: () => context.go('/report-found'),
        );
      }
    }

    return ListView.builder(
      padding: AppTheme.getResponsivePadding(context),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildItemCard(item);
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Center(
      child: Padding(
        padding: AppTheme.getResponsivePadding(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: AppTheme.spaceLG),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spaceSM),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textLight,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spaceXL),
            ElevatedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.add),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }

  Future<(List<Item>, List<LossReport>)> _load() async =>
      (await client.items.getMyReports(), await ApiService().myLossReports());

  /// One of your loss reports. Searching again checks it against everything
  /// handed in since.
  Widget _buildLossReportCard(LossReport report) {
    final filed = report.filedAt.toLocal();
    final summary = report.text.isNotEmpty
        ? report.text
        : report.fields.map((f) => f.value).join(', ');
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMD),
      child: ListTile(
        leading: const Icon(Icons.search, color: Colors.red),
        title: Text(
          summary.isEmpty ? 'Photo search' : summary,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          [
            'Reported ${shortDate(filed)}',
            if (report.state == LossReportState.closed) 'closed',
            if (report.alertedAt != null) 'New items may match',
          ].join(' · '),
          style: report.alertedAt != null
              ? const TextStyle(fontWeight: FontWeight.w600)
              : null,
        ),
        onLongPress: report.state == LossReportState.closed
            ? null
            : () async {
                final close = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Close this report?'),
                    content: const Text(
                      'We’ll stop checking new items against it.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Keep it open'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Close it'),
                      ),
                    ],
                  ),
                );
                if (close == true) {
                  await ApiService().closeLossReport(report.id!);
                  if (mounted) setState(() {});
                }
              },
        trailing: TextButton(
          onPressed: () async {
            try {
              final result = await ApiService().searchAgain(report.id!);
              if (mounted) context.push('/results', extra: result);
            } catch (_) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Couldn’t search. Try again.')),
                );
              }
            }
          },
          child: const Text('Search again'),
        ),
      ),
    );
  }

  /// Your claims, in plain words: never which answers were right.
  Widget _buildClaimsList() => FutureBuilder<List<ClaimView>>(
    future: ApiService().myClaims(),
    builder: (context, snapshot) {
      final claims = snapshot.data;
      if (claims == null) {
        return const Center(child: CircularProgressIndicator());
      }
      if (claims.isEmpty) {
        return const Center(child: Text('You haven’t claimed anything yet'));
      }
      return ListView(
        padding: AppTheme.getResponsivePadding(context),
        children: [
          for (final c in claims)
            Card(
              child: ListTile(
                leading: const Icon(Icons.verified_outlined),
                title: Text(c.category),
                subtitle: Text(c.message),
                // Unanswered: pick the questions up where they were left.
                trailing: c.status == ClaimStatus.challenged
                    ? const Icon(Icons.chevron_right)
                    : null,
                onTap: c.status == ClaimStatus.challenged
                    ? () => _resumeClaim(c.claimId)
                    : null,
              ),
            ),
        ],
      );
    },
  );

  Future<void> _resumeClaim(int claimId) async {
    try {
      final challenge = await ApiService().myChallenge(claimId);
      if (mounted) context.push('/claim', extra: challenge);
    } on ClaimRejected catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.reason)));
        setState(() {});
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Couldn’t open the claim. Try again.')),
        );
      }
    }
  }

  Widget _buildItemCard(Item item) {
    Color statusColor = AppTheme.accentColor;
    if (item.status == ItemStatus.claimed) statusColor = Colors.green;
    if (item.status == ItemStatus.closed) statusColor = Colors.grey;

    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMD),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: (item.type == ItemType.lost ? Colors.red : Colors.green)
                .withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
          ),
          child: Icon(
            item.type == ItemType.lost ? Icons.search : Icons.check_circle,
            color: item.type == ItemType.lost ? Colors.red : Colors.green,
          ),
        ),
        title: Text(
          item.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${item.category} • ${item.location}'),
            const SizedBox(height: 2),
            Text(
              item.dateLostFound.toString().split(' ')[0],
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spaceSM,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
          ),
          child: Text(
            item.status.name.toUpperCase(),
            style: TextStyle(
              color: statusColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        onTap: () {
          // TODO: Navigate to item details
        },
      ),
    );
  }
}
