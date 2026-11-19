import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/notice_center.dart';

/// The inbox bell, with how many notices are unread.
class NoticeBell extends StatelessWidget {
  const NoticeBell({super.key, this.center});

  /// Tests give their own; the app's inbox otherwise.
  final NoticeCenter? center;

  @override
  Widget build(BuildContext context) {
    final inbox = center ?? NoticeCenter.instance;
    return ListenableBuilder(
      listenable: inbox,
      builder: (context, _) {
        final unread = inbox.unread;
        return IconButton(
          tooltip: unread == 0 ? 'Inbox' : 'Inbox, $unread unread',
          onPressed: () => context.push('/inbox'),
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text(unread > 99 ? '99+' : '$unread'),
            child: Icon(
              unread > 0
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_none_outlined,
            ),
          ),
        );
      },
    );
  }
}
