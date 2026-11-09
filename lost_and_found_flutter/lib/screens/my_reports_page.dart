import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import '../config/theme.dart';
import '../services/api_service.dart';
import '../utils/dates.dart';

/// My Reports: your lost-item reports and your claims.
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
    _tabController = TabController(length: 2, vsync: this);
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
            Tab(text: 'Claims', icon: Icon(Icons.verified_outlined)),
          ],
        ),
      ),
      body: FutureBuilder<List<LossReport>>(
        future: ApiService().myLossReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Couldn’t load your reports.'));
          }

          final lossReports = snapshot.data ?? const <LossReport>[];
          return TabBarView(
            controller: _tabController,
            children: [
              lossReports.isEmpty
                  ? _buildEmptyState(
                      icon: Icons.search_off,
                      title: 'No lost items reported',
                      message: 'Items you report as lost will appear here',
                      actionLabel: 'Report Lost Item',
                      onAction: () => context.go('/report-lost'),
                    )
                  : ListView(
                      padding: AppTheme.getResponsivePadding(context),
                      children: [
                        for (final r in lossReports) _buildLossReportCard(r),
                      ],
                    ),
              _buildClaimsList(),
            ],
          );
        },
      ),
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
                subtitle: Text(
                  [
                    c.message,
                    // Released says where to collect it already.
                    if (c.heldAt != null && c.status != ClaimStatus.released)
                      'At ${c.heldAt}',
                  ].join('\n'),
                ),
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
}
