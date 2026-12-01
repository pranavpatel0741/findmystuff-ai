import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../config/theme.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/base64_image.dart';
import '../widgets/notice_bell.dart';
import 'inbox_page.dart' show staffNotices;
import '../widgets/refresh_on_notice.dart';
import '../widgets/responsive.dart';
import '../widgets/show_message.dart';
import '../utils/dates.dart';
import '../widgets/agent_access_panel.dart';
import '../widgets/ai_tag.dart';
import '../widgets/page_bar.dart';
import '../widgets/smooth_scroll.dart';

// The console, a file for each tab or page. Parts, not libraries: they
// share these imports and the private widgets and labels below.
part 'admin_claims/overview_tab.dart';
part 'admin_claims/hand_over.dart';
part 'admin_claims/claims_tab.dart';
part 'admin_claims/claim_page.dart';
part 'admin_claims/reports_tab.dart';
part 'admin_claims/report_page.dart';
part 'admin_claims/match_notes.dart';
part 'admin_claims/items_tab.dart';
part 'admin_claims/item_page.dart';
part 'admin_claims/item_checks.dart';
part 'admin_claims/photos.dart';

/// Desk staff's home: what needs attention, claims to decide, and items at
/// the desk. Every release is signed here by a person (I4). A desk sees its
/// own items in full, sharp photos included, and what claimants sent;
/// seekers and assistants only ever get the blurred image (I5).
/// Each desk sees its own items and claims; staff at no desk see every
/// desk's.
class AdminClaimsPage extends StatefulWidget {
  const AdminClaimsPage({super.key});

  @override
  State<AdminClaimsPage> createState() => _AdminClaimsPageState();
}

class _AdminClaimsPageState extends State<AdminClaimsPage> {
  final Future<StaffDesks?> _desks = ApiService()
      .desks()
      .then<StaffDesks?>((d) => d)
      .catchError((_) => null);

  // What the Claims and Items tabs show when a count on Today opens them.
  String _claimsFilter = 'todo';
  String _itemsFilter = 'received';
  int _opened = 0;

  void _open(int tab, String filter) => setState(() {
    if (tab == _claimsTab) _claimsFilter = filter;
    if (tab == _itemsTab) _itemsFilter = filter;
    _opened++;
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: FutureBuilder<StaffDesks?>(
            future: _desks,
            builder: (context, snapshot) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(snapshot.data?.mine?.name ?? 'Lost and found'),
                Text(
                  'Desk staff',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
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
              onPressed: () => context.push('/profile'),
            ),
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await client.auth.signOutDevice();
                if (context.mounted) context.go('/');
              },
            ),
            const SizedBox(width: AppTheme.spaceSM),
          ],
          // Five tabs don't fit a phone: there they scroll.
          bottom: TabBar(
            isScrollable: AppTheme.isMobile(context),
            tabAlignment: AppTheme.isMobile(context)
                ? TabAlignment.start
                : null,
            tabs: const [
              Tab(text: 'Today'),
              Tab(text: 'Claims'),
              Tab(text: 'Reports'),
              Tab(text: 'Items'),
              Tab(text: 'Assistants'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OverviewTab(onOpen: _open),
            // Keyed by what Today opened, so they show it.
            _ClaimsTab(
              key: ValueKey('claims $_opened'),
              initialFilter: _claimsFilter,
            ),
            const _ReportsTab(),
            _ItemsTab(
              key: ValueKey('items $_opened'),
              initialFilter: _itemsFilter,
            ),
            const AgentAccessPanel(kind: AgentKind.staff),
          ],
        ),
        // On a phone the wide button would cover the page: just the camera.
        floatingActionButton: AppTheme.isMobile(context)
            ? FloatingActionButton(
                tooltip: 'Log a found item',
                onPressed: () => context.push('/report-found'),
                child: const Icon(Icons.add_a_photo_outlined),
              )
            : FloatingActionButton.extended(
                onPressed: () => context.push('/report-found'),
                icon: const Icon(Icons.add_a_photo_outlined),
                label: const Text('Log a found item'),
              ),
      ),
    );
  }
}

// The tabs a count on Today can open.
const _claimsTab = 1;
const _reportsTab = 2;
const _itemsTab = 3;

/// Where a claim stands for staff; once released, where its pickup stands.
String _claimLabel(
  ClaimStatus status, {
  DateTime? collectBy,
  DateTime? collectedAt,
}) => switch (status) {
  ClaimStatus.challenged => 'Waiting for the claimant’s answers',
  ClaimStatus.inReview => 'Needs a decision',
  ClaimStatus.notVerified => 'Challenge not passed',
  ClaimStatus.released when collectedAt != null =>
    'Collected ${shortDate(collectedAt.toLocal())}',
  ClaimStatus.released when collectBy != null =>
    'Ready for pickup, collect by ${shortDate(collectBy.toLocal())}'
        '${collectBy.isBefore(DateTime.now()) ? ' (overdue)' : ''}',
  // Released before pickup codes.
  ClaimStatus.released => 'Released',
  ClaimStatus.rejected => 'Rejected',
};

/// How staff read each field of a loss report.
const _fieldLabels = {
  LossFieldType.category: 'What it is',
  LossFieldType.colour: 'Colour',
  LossFieldType.brand: 'Brand',
  LossFieldType.material: 'Material',
  LossFieldType.marks: 'Marks',
  LossFieldType.place: 'Where they lost it',
};

/// An item's state in the words staff use.
String _itemStatusLabel(ItemStatus status) => switch (status) {
  ItemStatus.received => 'Not listed yet',
  ItemStatus.active => 'Listed',
  ItemStatus.claimed => 'Ready for pickup',
  ItemStatus.matched => 'Matched',
  ItemStatus.closed => 'Collected',
  ItemStatus.disposed => 'Disposed of',
};

/// The Items tab on its own. [browse] and [search] default to the server.
Widget itemsTabFor({
  String filter = 'all',
  Future<List<AdminItemView>> Function(String filter)? browse,
  Future<InventorySearch> Function(String text, XFile? photo)? search,
}) => _ItemsTab(initialFilter: filter, browse: browse, search: search);

/// The staff pages a notice in the inbox opens.
Widget staffClaimPage(int claimId) => _PacketPage(claimId: claimId);
Widget staffItemPage(int itemId) => _ItemPage(itemId: itemId);
Widget staffReportPage(int reportId) => _ReportPage(reportId: reportId);
