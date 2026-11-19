import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../services/notice_center.dart';

/// A page that reloads itself when a notice says what it shows changed, so
/// nobody has to pull to refresh. Several notices close together make one
/// reload.
mixin RefreshOnNotice<T extends StatefulWidget> on State<T> {
  StreamSubscription<NoticeView?>? _notices;
  Timer? _settle;

  /// The inbox this page listens to. Tests give their own.
  NoticeCenter get noticeCenter => NoticeCenter.instance;

  /// Whether [notice] is about something this page shows. Every notice by
  /// default.
  bool wantsNotice(NoticeView notice) => true;

  /// Loads the page's data again.
  void reloadForNotice();

  @override
  void initState() {
    super.initState();
    _notices = noticeCenter.changes.listen((notice) {
      // Null: the app was away and may have missed some.
      if (notice != null && !wantsNotice(notice)) return;
      _settle?.cancel();
      _settle = Timer(const Duration(milliseconds: 300), () {
        if (mounted) reloadForNotice();
      });
    });
  }

  @override
  void dispose() {
    _settle?.cancel();
    _notices?.cancel();
    super.dispose();
  }
}
