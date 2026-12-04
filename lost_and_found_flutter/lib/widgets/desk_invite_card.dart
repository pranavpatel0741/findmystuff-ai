import 'package:flutter/material.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import 'base64_image.dart';
import '../config/theme.dart';

/// A desk thinks it may have the student's item: the item as their search
/// showed it, where the desk is and when it is open, and the two ways to
/// get it back.
class DeskInviteCard extends StatelessWidget {
  const DeskInviteCard({
    super.key,
    required this.invite,
    required this.onClaim,
    required this.onReport,
  });

  final DeskInviteView invite;
  final VoidCallback onClaim;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final item = invite.item;
    final desk = invite.desk;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        side: const BorderSide(color: AppTheme.primaryColor, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  child: SizedBox.square(
                    dimension: 64,
                    child: switch (item.imageUrl) {
                      final url? => Image.network(
                        url,
                        fit: BoxFit.cover,
                        cacheWidth: decodeWidth(context, 64),
                        gaplessPlayback: true,
                        semanticLabel: 'Blurred photo of the found item',
                        errorBuilder: (_, _, _) => const _NoPhoto(),
                      ),
                      null => const _NoPhoto(),
                    },
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMD),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${desk.name} may have your item',
                        style: text.titleMedium,
                      ),
                      Text(
                        '${item.category} · #${item.id}',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceSM),
            const Text(
              'Claim it here and answer a few questions about it. Once the '
              'desk approves, collect it there with your pickup code and '
              'student ID.',
            ),
            if (desk.location case final location?)
              _Line(icon: Icons.place_outlined, text: location),
            if (desk.hours case final hours?)
              _Line(icon: Icons.schedule, text: hours),
            const SizedBox(height: AppTheme.spaceSM),
            Wrap(
              spacing: AppTheme.spaceSM,
              children: [
                FilledButton(onPressed: onClaim, child: const Text('Claim it')),
                TextButton(
                  onPressed: onReport,
                  child: const Text('See your report'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppTheme.spaceXS),
    child: Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.textSecondary),
        const SizedBox(width: AppTheme.spaceXS),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _NoPhoto extends StatelessWidget {
  const _NoPhoto();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: AppTheme.backgroundColor,
    child: Icon(Icons.inventory_2_outlined),
  );
}
