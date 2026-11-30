import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import '../config/theme.dart';
import '../services/api_service.dart';
import '../utils/dates.dart';
import '../widgets/claim_tracker.dart';
import '../widgets/refresh_on_notice.dart';
import '../widgets/page_bar.dart';
import '../widgets/smooth_scroll.dart';

/// My Reports: your lost-item reports and your claims.
class MyReportsPage extends StatefulWidget {
  const MyReportsPage({super.key});

  @override
  State<MyReportsPage> createState() => _MyReportsPageState();
}

class _MyReportsPageState extends State<MyReportsPage>
    with SingleTickerProviderStateMixin, RefreshOnNotice {
  @override
  void reloadForNotice() => setState(_load);

  late TabController _tabController;
  final _reportsScroll = SmoothScrollController();
  final _claimsScroll = SmoothScrollController();

  // Loaded here, not as the page builds: a rebuild no longer refetches, and
  // a reload keeps the lists on screen until the new ones arrive.
  late Future<List<LossReport>> _reports;
  late Future<(List<ClaimView>, List<DeskInfo>)> _claims;

  void _load() {
    _reports = ApiService().myLossReports();
    _claims =
        Future.wait([
          ApiService().myClaims(),
          ApiService().deskList().catchError((_) => <DeskInfo>[]),
        ]).then(
          (r) => (r[0] as List<ClaimView>, r[1] as List<DeskInfo>),
        );
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _reportsScroll.dispose();
    _claimsScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PageBar(
        title: const Text('My reports'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Lost Items', icon: Icon(Icons.search)),
            Tab(text: 'Claims', icon: Icon(Icons.verified_outlined)),
          ],
        ),
      ),
      body: FutureBuilder<List<LossReport>>(
        future: _reports,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Couldn’t load your reports.'));
          }
          final lossReports = snapshot.data;
          if (lossReports == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return TabBarView(
            controller: _tabController,
            children: [
              lossReports.isEmpty
                  ? _buildEmptyState(
                      icon: Icons.search_off,
                      title: 'No lost items reported',
                      message: 'Items you report as lost will appear here',
                      actionLabel: 'Report Lost Item',
                      onAction: () => context.push('/report-lost'),
                    )
                  : ListView(
                      controller: _reportsScroll,
                      padding: AppTheme.pagePadding(context, maxWidth: 900),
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
        padding: AppTheme.pagePadding(context, maxWidth: 900),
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
                if (close != true) return;
                try {
                  await ApiService().closeLossReport(report.id!);
                  if (mounted) setState(_load);
                } catch (_) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Couldn’t close it. Try again.'),
                      ),
                    );
                  }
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

  /// Your claims, each with where it stands: never which answers were
  /// right.
  Widget _buildClaimsList() => FutureBuilder<(List<ClaimView>, List<DeskInfo>)>(
    future: _claims,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Center(child: Text('Couldn’t load your claims.'));
      }
      final data = snapshot.data;
      if (data == null) {
        return const Center(child: CircularProgressIndicator());
      }
      final (claims, desks) = data;
      if (claims.isEmpty) {
        return const Center(child: Text('You haven’t claimed anything yet'));
      }
      return ListView(
        controller: _claimsScroll,
        padding: AppTheme.pagePadding(
          context,
          maxWidth: 900,
        ).copyWith(top: AppTheme.spaceMD),
        children: [
          for (final c in claims)
            ClaimTracker(
              claim: c,
              desk: desks.where((d) => d.name == c.heldAt).firstOrNull,
              // Unanswered: pick the questions up where they were left.
              onAnswer: () => _resumeClaim(c.claimId),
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
        setState(_load);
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
