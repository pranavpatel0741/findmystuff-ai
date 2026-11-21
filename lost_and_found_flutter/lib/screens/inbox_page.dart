import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../config/theme.dart';
import '../services/notice_center.dart';
import '../utils/dates.dart';
import '../widgets/refresh_on_notice.dart';
import 'admin_claims_page.dart';
import '../widgets/page_bar.dart';
import '../widgets/smooth_scroll.dart';

/// Notices about desk work: they open the staff pages.
const staffNotices = {
  NoticeKind.claimOpened,
  NoticeKind.claimAnswered,
  NoticeKind.itemListed,
  NoticeKind.listingFailed,
  NoticeKind.reportMayMatch,
  NoticeKind.pickupOverdue,
};

/// Your notices, newest first. Opening one marks it read and goes where it
/// points: a claim, an item or a report.
class InboxPage extends StatefulWidget {
  const InboxPage({super.key, this.center});

  /// Tests give their own; the app's inbox otherwise.
  final NoticeCenter? center;

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> with RefreshOnNotice {
  @override
  NoticeCenter get noticeCenter => widget.center ?? NoticeCenter.instance;

  late Future<List<NoticeView>> _notices = noticeCenter.latest();

  @override
  void reloadForNotice() => setState(() {
    _notices = noticeCenter.latest();
  });

  Future<void> _open(NoticeView n) async {
    if (!n.read) {
      await noticeCenter.markRead([n.id]);
      reloadForNotice();
    }
    if (!mounted) return;
    final staffPage = !staffNotices.contains(n.kind)
        ? null
        : n.claimId != null
        ? staffClaimPage(n.claimId!)
        : n.reportId != null && n.kind == NoticeKind.reportMayMatch
        ? staffReportPage(n.reportId!)
        : n.itemId != null
        ? staffItemPage(n.itemId!)
        : null;
    if (staffPage != null) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => staffPage));
    } else if (n.kind == NoticeKind.newMatch && n.reportId != null) {
      await context.push('/reports/${n.reportId}');
    } else {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: PageBar(
        title: const Text('Inbox'),
        bell: false,
        actions: [
          TextButton(
            onPressed: () async {
              await noticeCenter.markAllRead();
              reloadForNotice();
            },
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: FutureBuilder<List<NoticeView>>(
        future: _notices,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Couldn’t load your inbox.'));
          }
          final notices = snapshot.data;
          if (notices == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (notices.isEmpty) {
            return Center(
              child: Padding(
                padding: AppTheme.pagePadding(context, maxWidth: 720),
                child: Text(
                  'Nothing yet. Notices about your reports and claims show '
                  'up here as they happen.',
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => reloadForNotice(),
            child: SmoothScroll(
              builder: (context, scroll) => ListView.separated(
                controller: scroll,
                padding: AppTheme.pagePadding(context, maxWidth: 720),
                itemCount: notices.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final n = notices[i];
                  return ListTile(
                    leading: Icon(
                      _icon(n.kind),
                      color: n.read ? AppTheme.textLight : AppTheme.accentColor,
                    ),
                    title: Text(
                      n.title,
                      style: n.read
                          ? null
                          : const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('${n.body}\n${shortDate(n.at.toLocal())}'),
                    isThreeLine: true,
                    onTap: () => _open(n),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  static IconData _icon(NoticeKind kind) => switch (kind) {
    NoticeKind.newMatch || NoticeKind.reportMayMatch => Icons.search,
    NoticeKind.deskInvite => Icons.storefront_outlined,
    NoticeKind.claimApproved => Icons.check_circle_outline,
    NoticeKind.claimNotApproved || NoticeKind.claimEnded => Icons.info_outline,
    NoticeKind.backOnShelf || NoticeKind.pickupOverdue => Icons.inventory_2,
    NoticeKind.pickupReminder => Icons.schedule,
    NoticeKind.claimOpened || NoticeKind.claimAnswered => Icons.how_to_reg,
    NoticeKind.itemListed => Icons.check,
    NoticeKind.listingFailed => Icons.error_outline,
  };
}
