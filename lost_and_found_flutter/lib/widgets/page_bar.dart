import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'notice_bell.dart';
import 'responsive.dart';

/// The top bar of every signed-in page: Back to where you came from, Home,
/// and the inbox.
///
/// Back goes to the page you came from when there is one; opened from a
/// link or after a reload there is none, and it goes to [parent], the
/// page this one belongs under. Home is the signed-in home: the desk's for
/// staff, the student's otherwise.
class PageBar extends StatelessWidget implements PreferredSizeWidget {
  const PageBar({
    super.key,
    required this.title,
    this.parent = '/dashboard',
    this.actions = const [],
    this.bottom,
    this.bell = true,
  });

  final Widget title;
  final String parent;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;

  /// Off where no one is signed in yet.
  final bool bell;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  /// Back: the previous page, or [parent] when there is none.
  static void back(BuildContext context, {String parent = '/dashboard'}) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      context.go(parent);
    }
  }

  /// Home, closing every page opened on top of it.
  static void home(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.settings is Page);
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) => AppBar(
    // A phone has room for a short title beside Back, the inbox and Home.
    titleTextStyle: MediaQuery.sizeOf(context).width < phoneWidth
        ? Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          )
        : null,
    titleSpacing: 0,
    leading: IconButton(
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back),
      onPressed: () => back(context, parent: parent),
    ),
    title: title,
    actions: [
      ...actions,
      if (bell) const NoticeBell(),
      IconButton(
        tooltip: 'Home',
        icon: const Icon(Icons.home_outlined),
        onPressed: () => home(context),
      ),
      const SizedBox(width: 4),
    ],
    bottom: bottom,
  );
}
