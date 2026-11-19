import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'match.dart';
import 'match_notes.dart' show seekerKinds;
import 'notify.dart';

/// After [itemId] is published, flags every open loss report whose search
/// would now show it, so its seeker knows to search again. The flag (and
/// the optional email) says nothing about which item or how close: the
/// seeker sees the item the normal way, among their results. Which item
/// flagged which report is kept for the desk holding the item, so it can
/// see who may be looking for it.
///
/// Returns the ids of the reports flagged.
Future<List<int>> rematchNewItem(
  Session session,
  int itemId, {
  required String model,
}) async {
  final (pool, _) = await matchCandidates(session, model: model);
  final candidate = pool.where((c) => c.itemId == itemId).firstOrNull;
  if (candidate == null) return [];

  final hits = [
    for (final r in await openReportsFor(session, model: model))
      if ((r.textVector != null || r.imageVector != null) &&
          wouldShow(
            MatchQuery(
              text: r.textVector,
              image: r.imageVector,
              kinds: seekerKinds(r.text, r.fields),
            ),
            candidate,
            pool,
          ))
        r,
  ];
  if (hits.isEmpty) return [];

  await recordAlerts(session, itemId, hits);
  for (final report in await markAlerted(session, hits)) {
    await _tellSeeker(session, report);
  }
  return [for (final r in hits) r.id!];
}

/// Best-effort email: the in-app flag is the record, this is a courtesy.
Future<void> _tellSeeker(Session session, LossReport report) => tellStudent(
  session,
  report.userId,
  kind: NoticeKind.newMatch,
  // The report only: the notice never says which item.
  reportId: report.id,
  subject: 'Something that might be yours was handed in',
  text:
      'An item that could match your lost-item report was just handed in. '
      'Open the app and choose Search again in My reports to take a look.',
);
