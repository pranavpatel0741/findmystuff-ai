import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import '../config/theme.dart';
import '../main.dart';
import '../services/api_service.dart';

/// Main app dashboard/home page after authentication
class AppDashboardPage extends StatefulWidget {
  const AppDashboardPage({super.key});

  @override
  State<AppDashboardPage> createState() => _AppDashboardPageState();
}

class _AppDashboardPageState extends State<AppDashboardPage> {
  int _selectedIndex = 0;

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
          // Only staff on the admin list see this.
          FutureBuilder<bool>(
            future: ApiService().isAdmin(),
            builder: (context, snapshot) => snapshot.data == true
                ? IconButton(
                    tooltip: 'Review claims',
                    icon: const Icon(Icons.fact_check_outlined),
                    onPressed: () => context.go('/admin'),
                  )
                : const SizedBox.shrink(),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              context.go('/profile');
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
                  icon: Icon(Icons.add_box_outlined),
                  selectedIcon: Icon(Icons.add_box),
                  label: Text('Report Found'),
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
        context.go('/search');
        break;
      case 2:
        context.go('/report-lost');
        break;
      case 3:
        if (AppTheme.isMobile(context)) {
          // Show modal to choose lost or found
          _showReportTypeDialog();
        } else {
          context.go('/report-found');
        }
        break;
      case 4:
        context.go('/my-reports');
        break;
    }
  }

  void _showReportTypeDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.add_circle,
                color: AppTheme.primaryColor,
              ),
              title: const Text('Report Lost Item'),
              subtitle: const Text('I lost something'),
              onTap: () {
                Navigator.pop(context);
                context.go('/report-lost');
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_box, color: AppTheme.accentColor),
              title: const Text('Report Found Item'),
              subtitle: const Text('I found something'),
              onTap: () {
                Navigator.pop(context);
                context.go('/report-found');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardContent(BuildContext context) {
    return SingleChildScrollView(
      padding: AppTheme.getResponsivePadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppTheme.spaceXL),
          Text(
            'Dashboard',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spaceXL),
          _buildQuickActions(context),
          const SizedBox(height: AppTheme.space2XL),
          _buildRecentActivity(context),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    // Three cards side by side need room for their text; decide from the
    // space they actually get (the side menu takes some), not the screen.
    return LayoutBuilder(
      builder: (context, constraints) =>
          _quickActions(context, stacked: constraints.maxWidth < 840),
    );
  }

  Widget _quickActions(BuildContext context, {required bool stacked}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppTheme.spaceLG),
        if (stacked)
          Column(
            children: [
              _buildActionCard(
                context,
                icon: Icons.add_circle,
                title: 'Report Lost Item',
                description: 'I lost something',
                color: AppTheme.primaryColor,
                onTap: () => context.go('/report-lost'),
              ),
              const SizedBox(height: AppTheme.spaceMD),
              _buildActionCard(
                context,
                icon: Icons.add_box,
                title: 'Report Found Item',
                description: 'I found something',
                color: AppTheme.accentColor,
                onTap: () => context.go('/report-found'),
              ),
              const SizedBox(height: AppTheme.spaceMD),
              _buildActionCard(
                context,
                icon: Icons.search,
                title: 'Search Lost Items',
                description: 'Find what you\'re looking for',
                color: AppTheme.secondaryColor,
                onTap: () => context.go('/search'),
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: _buildActionCard(
                  context,
                  icon: Icons.add_circle,
                  title: 'Report Lost Item',
                  description: 'I lost something',
                  color: AppTheme.primaryColor,
                  onTap: () => context.go('/report-lost'),
                ),
              ),
              const SizedBox(width: AppTheme.spaceLG),
              Expanded(
                child: _buildActionCard(
                  context,
                  icon: Icons.add_box,
                  title: 'Report Found Item',
                  description: 'I found something',
                  color: AppTheme.accentColor,
                  onTap: () => context.go('/report-found'),
                ),
              ),
              const SizedBox(width: AppTheme.spaceLG),
              Expanded(
                child: _buildActionCard(
                  context,
                  icon: Icons.search,
                  title: 'Search Lost Items',
                  description: 'Find what you\'re looking for',
                  color: AppTheme.secondaryColor,
                  onTap: () => context.go('/search'),
                ),
              ),
            ],
          ),
      ],
    );
  }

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
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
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

  Widget _buildRecentActivity(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activity',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => context.go('/my-reports'),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceLG),
        FutureBuilder(
          future: client.items.getMyReports(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Container(
                padding: const EdgeInsets.all(AppTheme.spaceMD),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                ),
                child: Text('Error: ${snapshot.error}'),
              );
            }

            final items = snapshot.data;
            if (items == null || items.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(AppTheme.space2XL),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: AppTheme.spaceMD),
                      Text(
                        'No recent activity',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                      const SizedBox(height: AppTheme.spaceSM),
                      Text(
                        'Your reports will appear here',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Show top 3 recent items
            return Column(
              children: items
                  .take(3)
                  .map(
                    (item) => Card(
                      margin: const EdgeInsets.only(bottom: AppTheme.spaceMD),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color:
                                (item.type == ItemType.lost
                                        ? Colors.red
                                        : Colors.green)
                                    .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            item.type == ItemType.lost
                                ? Icons.search
                                : Icons.check_circle,
                            color: item.type == ItemType.lost
                                ? Colors.red
                                : Colors.green,
                          ),
                        ),
                        title: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${item.category} • ${item.location}\n${item.dateLostFound.toString().split(' ')[0]}',
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            item.status.name.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
