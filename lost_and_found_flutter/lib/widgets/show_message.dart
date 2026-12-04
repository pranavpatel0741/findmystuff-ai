import 'package:flutter/material.dart';

/// Shows [message] in a snackbar: red for an [error], otherwise [color] or
/// the theme's. With [replace], one still showing goes at once, instead of
/// this one waiting behind it. The one way pages tell the user something
/// briefly, so they all look and behave the same.
void showMessage(
  BuildContext context,
  String message, {
  bool error = false,
  Color? color,
  bool replace = false,
}) {
  final messenger = ScaffoldMessenger.of(context);
  if (replace) messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? Colors.red : color,
    ),
  );
}
