part of '../admin_claims_page.dart';

/// Open loss reports. Each one shows what the seeker said and every item
/// it was shown, with match notes.
class _ReportsTab extends StatefulWidget {
  const _ReportsTab();

  @override
  State<_ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<_ReportsTab>
    with RefreshOnNotice, AutomaticKeepAliveClientMixin {
  // Kept while another tab shows: switching back doesn't reload it or lose
  // its place.
  @override
  bool get wantKeepAlive => true;

  @override
  bool wantsNotice(NoticeView notice) =>
      notice.kind == NoticeKind.reportMayMatch ||
      notice.kind == NoticeKind.itemListed;

  @override
  void reloadForNotice() => _reload();

  late Future<List<ReportView>> _reports = ApiService().openReports();

  void _reload() => setState(() {
    _reports = ApiService().openReports();
  });

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<List<ReportView>>(
      future: _reports,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Couldn’t load reports.'));
        }
        final reports = snapshot.data;
        if (reports == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (reports.isEmpty) {
          return const Center(
            child: Text('No open loss reports matched to your items'),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: SmoothScroll(
            builder: (context, scroll) => ListView(
              controller: scroll,
              padding: AppTheme.pagePadding(context),
              children: [
                for (final r in reports)
                  Card(
                    child: ListTile(
                      title: Text(
                        r.text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        [
                          'Filed ${shortDate(r.filedAt)} by ${r.seeker}',
                          'shown ${r.shown} '
                              '${r.shown == 1 ? 'item' : 'items'}',
                          if (r.alerted) 'new possible matches',
                        ].join(' · '),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => _ReportPage(reportId: r.reportId),
                          ),
                        );
                        _reload();
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
