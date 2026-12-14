import 'package:flutter/material.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../config/theme.dart';
import '../services/api_service.dart';
import '../widgets/page_bar.dart';
import '../widgets/smooth_scroll.dart';

/// People & desks, for staff: every open desk with its staff, and every
/// student account. Read-only: accounts and roles are set in the server's
/// settings by whoever runs it, so nobody can make themselves staff here.
class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key});

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  late Future<PeopleView> _people = ApiService().people();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const PageBar(title: Text('People & desks'), parent: '/profile'),
    body: FutureBuilder<PeopleView>(
      future: _people,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final people = snapshot.data;
        if (people == null) return _failed(context);
        return _list(context, people);
      },
    ),
  );

  Widget _failed(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Couldn’t load the people. Try again.'),
        const SizedBox(height: AppTheme.spaceSM),
        OutlinedButton(
          onPressed: () => setState(() {
            _people = ApiService().people();
          }),
          child: const Text('Retry'),
        ),
      ],
    ),
  );

  Widget _list(BuildContext context, PeopleView people) {
    final theme = Theme.of(context);
    final staffAt = <String, List<PersonView>>{};
    final noDesk = <PersonView>[];
    final students = <PersonView>[];
    for (final p in people.accounts) {
      if (!p.staff) {
        students.add(p);
      } else if (p.desk case final desk?) {
        staffAt.putIfAbsent(desk, () => []).add(p);
      } else {
        noDesk.add(p);
      }
    }
    return SmoothScroll(
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: AppTheme.pagePadding(context, maxWidth: 820).copyWith(
          top: AppTheme.spaceLG,
          bottom: AppTheme.space2XL,
        ),
        children: [
          Text(
            'Who can sign in, and what they may do. Accounts and roles are '
            'set in the server’s settings by whoever runs it, so nobody can '
            'make themselves staff from the app.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: AppTheme.spaceLG),
          _heading(context, 'Desks', people.desks.length),
          for (final desk in people.desks)
            _deskCard(context, desk, staffAt[desk.name] ?? const []),
          if (noDesk.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spaceLG),
            _heading(context, 'Staff with no desk', noDesk.length),
            for (final p in noDesk) _person(context, p),
          ],
          const SizedBox(height: AppTheme.spaceLG),
          _heading(context, 'Students', students.length),
          if (students.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppTheme.spaceSM),
              child: Text('No student accounts yet.'),
            ),
          for (final p in students) _person(context, p),
          if (people.more)
            Padding(
              padding: const EdgeInsets.only(top: AppTheme.spaceMD),
              child: Text(
                'Only the first ${people.accounts.length} accounts are shown.',
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }

  Widget _heading(BuildContext context, String title, int count) => Padding(
    padding: const EdgeInsets.only(bottom: AppTheme.spaceSM),
    child: Text(
      '$title ($count)',
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),
  );

  Widget _deskCard(
    BuildContext context,
    DeskInfo desk,
    List<PersonView> staff,
  ) {
    final where = [desk.location, desk.hours].whereType<String>().join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(desk.name, style: Theme.of(context).textTheme.titleSmall),
            if (where.isNotEmpty)
              Text(
                where,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            const SizedBox(height: AppTheme.spaceSM),
            if (staff.isEmpty) const Text('No staff yet.'),
            for (final p in staff) _person(context, p, dense: true),
          ],
        ),
      ),
    );
  }

  Widget _person(BuildContext context, PersonView p, {bool dense = false}) =>
      ListTile(
        dense: dense,
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          p.staff ? Icons.badge_outlined : Icons.person_outline,
          color: AppTheme.textSecondary,
        ),
        title: Text(p.name ?? p.email),
        subtitle: p.name == null ? null : Text(p.email),
      );
}
