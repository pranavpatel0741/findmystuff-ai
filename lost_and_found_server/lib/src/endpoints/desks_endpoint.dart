import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/desks.dart';

/// The lost-and-found desks, for anyone: where to hand in something found
/// and where to collect it. Open without signing in, like a sign on the
/// wall; it holds nothing about items or people.
class DesksEndpoint extends Endpoint {
  Future<List<DeskInfo>> list(Session session) => deskList(session);
}
