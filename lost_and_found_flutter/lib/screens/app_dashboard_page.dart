import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import '../config/theme.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/notice_bell.dart';
import '../widgets/refresh_on_notice.dart';
import '../utils/dates.dart';
import '../widgets/ai_tag.dart';
import '../widgets/claim_tracker.dart';
import '../widgets/desk_card.dart';
import '../widgets/desk_invite_card.dart';
import '../widgets/smooth_scroll.dart';

/// A student's home: search every desk, follow each claim to pickup, and
/// see the reports still being watched. Desk staff have their own home.
class AppDashboardPage extends StatefulWidget {
  const AppDashboardPage({super.key});

  @override
  State<AppDashboardPage> createState() => _AppDashboardPageState();
}

class _AppDashboardPageState extends State<AppDashboardPage>
    with RefreshOnNotice {
  @override
  void reloadForNotice() => setState(_load);

  int _selectedIndex = 0;
  late Future<List<ClaimView>> _claims;
  late Future<List<LossReport>> _reports;
  late Future<List<DeskInviteView>> _invites;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _claims = ApiService().myClaims();
    _reports = ApiService().myLossReports();
    _invites = ApiService().deskInvites().catchError(
      (_) => <DeskInviteView>[],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          onTap: () => context.go('/'),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                child: Image.asset(
                  'assets/images/logo.png',
                  height: 40,
                  width: 40,
                ),
              ),
              const SizedBox(width: AppTheme.spaceSM),
              Text(
                'FindMyStuff AI',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ),
        actions: [
          const NoticeBell(),
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              context.push('/profile');
            },
          ),
          const SizedBox(width: AppTheme.spaceSM),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await client.auth.signOutDevice(); // clears local auth + tokens
              if (!context.mounted) return;
              context.go('/'); // back to landing
            },
          ),
          const SizedBox(width: AppTheme.spaceSM),
        ],
      ),
      body: Row(
        children: [
          if (!isMobile)
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                });
                _navigateToPage(index);
              },
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: Text('Dashboard'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.search_outlined),
                  selectedIcon: Icon(Icons.search),
                  label: Text('Search'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.add_circle_outline),
                  selectedIcon: Icon(Icons.add_circle),
                  label: Text('Report Lost'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.history_outlined),
                  selectedIcon: Icon(Icons.history),
                  label: Text('My Reports'),
                ),
              ],
            ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: _buildDashboardContent(context),
          ),
        ],
      ),
      bottomNavigationBar: isMobile
          ? NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                });
                _navigateToPage(index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search_outlined),
                  selectedIcon: Icon(Icons.search),
                  label: 'Search',
                ),
                NavigationDestination(
                  icon: Icon(Icons.add_circle_outline),
                  selectedIcon: Icon(Icons.add_circle),
                  label: 'Report',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history_outlined),
                  selectedIcon: Icon(Icons.history),
                  label: 'History',
                ),
              ],
            )
          : null,
    );
  }

  void _navigateToPage(int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.push('/search');
        break;
      case 2:
        context.push('/report-lost');
        break;
      case 3:
        context.push('/my-reports');
        break;
    }
  }

  Widget _buildDashboardContent(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return RefreshIndicator(
      onRefresh: () async => setState(_load),
      child: SmoothScroll(
        builder: (context, scroll) => SingleChildScrollView(
          controller: scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppTheme.pagePadding(
            context,
          ).copyWith(top: AppTheme.spaceXL, bottom: AppTheme.space3XL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Lost something?',
                style: text.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppTheme.spaceXS),
              Text(
                'Search every lost-and-found desk on campus at once.',
                style: text.bodyLarge?.copyWith(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: AppTheme.spaceLG),
              _buildInvites(context),
              LayoutBuilder(
                builder: (context, box) {
                  final cards = [
                    _buildActionCard(
                      context,
                      icon: Icons.add_circle,
                      title: 'Report a lost item',
                      description:
                          'Describe it once. We search every desk and keep '
                          'watching for it.',
                      color: AppTheme.primaryColor,
                      onTap: () => context.push('/report-lost'),
                    ),
                    _buildActionCard(
                      context,
                      icon: Icons.search,
                      title: 'Quick search',
                      description: 'A few words, or a photo of one like it',
                      color: AppTheme.secondaryColor,
                      onTap: () => context.push('/search'),
                    ),
                  ];
                  if (box.maxWidth < 640) {
                    return Column(
                      children: [
                        cards[0],
                        const SizedBox(height: AppTheme.spaceMD),
                        cards[1],
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: cards[0]),
                      const SizedBox(width: AppTheme.spaceLG),
                      Expanded(child: cards[1]),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppTheme.space2XL),
              _buildClaims(context),
              const SizedBox(height: AppTheme.spaceXL),
              _buildReports(context),
              const SizedBox(height: AppTheme.spaceXL),
              _buildDesks(context),
              const SizedBox(height: AppTheme.spaceXL),
              const AiNote(
                title: 'How AI helps you find it',
                points: [
                  'Your description is compared with every item at every desk, '
                      'by meaning, not exact words.',
                  'You see only the items that stand out for your description, '
                      'with blurred photos and no scores, so nobody can work '
                      'out an item’s hidden details.',
                  'To claim, you answer questions only the owner would know. AI '
                      'grades the answers; desk staff make the decision.',
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(BuildContext context, String title, {Widget? action}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      ?action,
    ],
  );

  Widget _quiet(BuildContext context, String message) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppTheme.spaceLG),
    decoration: BoxDecoration(
      color: Colors.grey[100],
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
    ),
    child: Text(
      message,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
    ),
  );

  /// Your claims, each with where it stands: ready for pickup first, then
  /// those waiting on you or on staff, then the finished ones.
  Widget _buildClaims(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _section(
        context,
        'Your claims',
        action: TextButton(
          onPressed: () => context.push('/my-reports'),
          child: const Text('View all'),
        ),
      ),
      const SizedBox(height: AppTheme.spaceMD),
      FutureBuilder<(List<ClaimView>, List<DeskInfo>)>(
        future: Future.wait([
          _claims,
          ApiService().deskList().catchError((_) => <DeskInfo>[]),
        ]).then((r) => (r[0] as List<ClaimView>, r[1] as List<DeskInfo>)),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _quiet(context, 'Couldn’t load your claims.');
          }
          final data = snapshot.data;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final (claims, desks) = data;
          if (claims.isEmpty) {
            return _quiet(
              context,
              'When you claim an item, you’ll follow it here step by step, '
              'up to collecting it from the desk.',
            );
          }
          int order(ClaimView c) => ClaimTracker.stopped(c)
              ? 4
              : switch (ClaimTracker.stepsDone(c)) {
                  3 => 0,
                  0 => 1,
                  1 => 2,
                  _ => 3,
                };
          final shown = [...claims]
            ..sort((a, b) => order(a).compareTo(order(b)));
          return Column(
            children: [
              for (final c in shown.take(3))
                ClaimTracker(
                  claim: c,
                  desk: desks.where((d) => d.name == c.heldAt).firstOrNull,
                  onAnswer: () => _answer(c.claimId),
                ),
            ],
          );
        },
      ),
    ],
  );

  Future<void> _answer(int claimId) async {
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

  /// Desks that think they may have your item, first: nothing to show when
  /// none do.
  Widget _buildInvites(BuildContext context) =>
      FutureBuilder<List<DeskInviteView>>(
        future: _invites,
        builder: (context, snapshot) => Column(
          children: [
            for (final invite in snapshot.data ?? const <DeskInviteView>[])
              Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spaceLG),
                child: DeskInviteCard(
                  invite: invite,
                  onClaim: () => _claim(invite.reportId, invite.item.id),
                  onReport: () => context.push('/reports/${invite.reportId}'),
                ),
              ),
          ],
        ),
      );

  Future<void> _claim(int reportId, int itemId) async {
    try {
      // A desk may ask about an item listed since their last search: search
      // again first, so the claim is on what their report now shows.
      await ApiService().searchAgain(reportId);
      final challenge = await ApiService().openClaim(reportId, itemId);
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
          const SnackBar(content: Text('Couldn’t start a claim. Try again.')),
        );
      }
    }
  }

  /// The three newest loss reports, and whether new items may match.
  Widget _buildReports(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _section(
        context,
        'Your reports',
        action: TextButton(
          onPressed: () => context.push('/my-reports'),
          child: const Text('View all'),
        ),
      ),
      const SizedBox(height: AppTheme.spaceMD),
      FutureBuilder<List<LossReport>>(
        future: _reports,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _quiet(context, 'Couldn’t load your reports.');
          }
          final reports = snapshot.data;
          if (reports == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (reports.isEmpty) {
            return _quiet(
              context,
              'Report what you lost and we’ll keep checking new items '
              'against it, at every desk.',
            );
          }
          return Column(
            children: [
              for (final r in reports.take(3))
                Card(
                  margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
                  child: ListTile(
                    leading: Icon(
                      r.alertedAt != null
                          ? Icons.notifications_active_outlined
                          : Icons.search,
                      color: r.alertedAt != null
                          ? AppTheme.primaryColor
                          : AppTheme.textSecondary,
                    ),
                    title: Text(
                      _reportTitle(r),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      [
                        'Reported ${shortDate(r.filedAt.toLocal())}',
                        if (r.state == LossReportState.closed)
                          'closed'
                        else if (r.alertedAt != null)
                          'new items may match: search again'
                        else
                          'still watching',
                      ].join(' · '),
                    ),
                    onTap: () => context.push('/my-reports'),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );

  /// Where to take something found, and where to collect what's yours.
  Widget _buildDesks(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _section(
        context,
        'Found something?',
        action: TextButton(
          onPressed: () => context.go('/desks'),
          child: const Text('All desks'),
        ),
      ),
      const SizedBox(height: AppTheme.spaceXS),
      Text(
        'Take it to any desk below. Staff photograph it and list it, so its '
        'owner can find it.',
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
      ),
      const SizedBox(height: AppTheme.spaceMD),
      FutureBuilder<List<DeskInfo>>(
        future: ApiService().deskList(),
        builder: (context, snapshot) {
          final desks = snapshot.data;
          if (snapshot.hasError) {
            return _quiet(context, 'Couldn’t load the desks.');
          }
          if (desks == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return Wrap(
            spacing: AppTheme.spaceSM,
            runSpacing: AppTheme.spaceSM,
            children: [for (final d in desks) DeskCard(desk: d)],
          );
        },
      ),
    ],
  );

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spaceLG),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              child: Icon(icon, color: Colors.white, size: 32),
            ),
            const SizedBox(width: AppTheme.spaceMD),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: color),
          ],
        ),
      ),
    );
  }

  /// A loss report in a few words: the seeker's own, or what they filled in.
  static String _reportTitle(LossReport r) {
    if (r.text.trim().isNotEmpty) return r.text.trim();
    final values = [for (final f in r.fields) f.value];
    return values.isEmpty ? 'Lost-item report' : values.join(', ');
  }
}
