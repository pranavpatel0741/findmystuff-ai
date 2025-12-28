import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import '../config/theme.dart';
import '../main.dart';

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
            Tab(text: 'Found Items', icon: Icon(Icons.check_circle)),
          ],
        ),
      ),
      body: FutureBuilder<List<Item>>(
        future: client.items.getMyReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final allItems = snapshot.data ?? [];
          final lostItems = allItems.where((i) => i.type == ItemType.lost).toList();
          final foundItems = allItems.where((i) => i.type == ItemType.found).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildItemsList(lostItems, true),
              _buildItemsList(foundItems, false),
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
            color: (item.type == ItemType.lost ? Colors.red : Colors.green).withOpacity(0.1),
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
