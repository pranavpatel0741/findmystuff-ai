import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../config/theme.dart';
import '../services/api_service.dart';
import 'search_results_page.dart';

/// The page for report [id], keyed by it: following a link to another
/// report must load that one, not show the last one's results again.
Widget reportResultsFor(
  int id, {
  Future<LossReportResult> Function(int reportId)? load,
}) => ReportResultsPage(key: ValueKey(id), reportId: id, load: load);

/// One of the signed-in student's loss reports, searched again: where a
/// campus agent's "open in the app" link lands, so the student can see the
/// items and claim one. Someone else's report shows nothing.
class ReportResultsPage extends StatefulWidget {
  const ReportResultsPage({super.key, required this.reportId, this.load});

  final int reportId;

  /// How the report is searched; the app's API by default.
  final Future<LossReportResult> Function(int reportId)? load;

  @override
  State<ReportResultsPage> createState() => _ReportResultsPageState();
}

class _ReportResultsPageState extends State<ReportResultsPage> {
  late final Future<LossReportResult> _result =
      (widget.load ?? ApiService().searchAgain)(widget.reportId);

  @override
  Widget build(BuildContext context) => FutureBuilder<LossReportResult>(
    future: _result,
    builder: (context, snapshot) {
      if (snapshot.hasData) return SearchResultsPage(result: snapshot.data!);
      final error = snapshot.error;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Your report'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/my-reports'),
          ),
        ),
        body: Center(
          child: Padding(
            padding: AppTheme.getResponsivePadding(context),
            child: error == null
                ? const CircularProgressIndicator()
                : Text(
                    error is LossReportRejected
                        ? error.reason
                        : 'Couldn’t open this report. Try again from My '
                              'reports.',
                    textAlign: TextAlign.center,
                  ),
          ),
        ),
      );
    },
  );
}
