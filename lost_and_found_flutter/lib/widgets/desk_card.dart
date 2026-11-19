import 'package:flutter/material.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../config/theme.dart';

/// A lost-and-found desk: its name, where it is and when it is open.
class DeskCard extends StatelessWidget {
  const DeskCard({super.key, required this.desk, this.width = 260});

  final DeskInfo desk;
  final double width;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppTheme.textSecondary);
    return SizedBox(
      width: width,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.storefront_outlined,
                    size: 18,
                    color: AppTheme.accentColor,
                  ),
                  const SizedBox(width: AppTheme.spaceSM),
                  Expanded(child: Text(desk.name, style: text.titleSmall)),
                ],
              ),
              const SizedBox(height: AppTheme.spaceXS),
              Text(
                desk.location ?? 'Ask at the building’s front desk',
                style: muted,
              ),
              if (desk.hours case final hours?)
                Text('Open $hours', style: muted),
            ],
          ),
        ),
      ),
    );
  }
}
