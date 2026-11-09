import 'package:flutter/material.dart';

import '../services/api_service.dart';

/// Shows desk staff and students their own side of the app: [staff] to
/// accounts on the staff list, [student] to everyone else. The server checks
/// every call anyway; this keeps each from landing on the other's screens.
class RoleGate extends StatefulWidget {
  const RoleGate({super.key, required this.staff, required this.student});

  final Widget staff;
  final Widget student;

  @override
  State<RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<RoleGate> {
  final Future<bool> _isStaff = ApiService().isAdmin();

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _isStaff,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return snapshot.data == true ? widget.staff : widget.student;
    },
  );
}
