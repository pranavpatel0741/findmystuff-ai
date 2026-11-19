import 'package:flutter/material.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../config/theme.dart';
import '../utils/dates.dart';

/// A claim as its claimant follows it: four steps from answering to
/// collecting, and once approved, the pickup code and where to take it.
/// Never which answers were right.
class ClaimTracker extends StatelessWidget {
  const ClaimTracker({
    super.key,
    required this.claim,
    this.desk,
    this.onAnswer,
  });

  final ClaimView claim;

  /// The desk holding the item, for its location and hours.
  final DeskInfo? desk;

  /// Opens the questions of a claim still waiting for answers.
  final VoidCallback? onAnswer;

  static const steps = [
    'Answered',
    'Staff check',
    'Ready for pickup',
    'Collected',
  ];

  /// How many of [steps] [claim] has done.
  static int stepsDone(ClaimView claim) => switch (claim.status) {
    ClaimStatus.challenged => 0,
    ClaimStatus.inReview ||
    ClaimStatus.notVerified ||
    ClaimStatus.rejected => 1,
    ClaimStatus.released when claim.collectedAt != null => 4,
    ClaimStatus.released => 3,
  };

  /// The claim went no further: a failed challenge and a no read the same.
  static bool stopped(ClaimView claim) =>
      claim.status == ClaimStatus.notVerified ||
      claim.status == ClaimStatus.rejected;

  /// Where it stands, in a few words.
  static String label(ClaimView claim) => switch (claim.status) {
    ClaimStatus.challenged => 'Questions to answer',
    ClaimStatus.inReview => 'Staff checking',
    ClaimStatus.notVerified || ClaimStatus.rejected => 'Not verified',
    ClaimStatus.released when claim.collectedAt != null => 'Collected',
    ClaimStatus.released => 'Ready for pickup',
  };

  /// [code] split in two, as it is read out at the counter.
  static String formatCode(String code) =>
      code.length == 6 ? '${code.substring(0, 3)}-${code.substring(3)}' : code;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final done = stepsDone(claim);
    final stop = stopped(claim);
    final color = stop
        ? AppTheme.textSecondary
        : done >= 3
        ? AppTheme.successColor
        : AppTheme.primaryColor;
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMD),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(claim.category, style: text.titleMedium)),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceSM,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Text(
                    label(claim),
                    style: text.labelMedium?.copyWith(color: color),
                  ),
                ),
              ],
            ),
            if (claim.heldAt != null)
              Text(
                'At ${claim.heldAt}',
                style: text.bodySmall?.copyWith(color: AppTheme.textSecondary),
              ),
            const SizedBox(height: AppTheme.spaceMD),
            _Steps(done: done, stopped: stop),
            const SizedBox(height: AppTheme.spaceMD),
            Text(claim.message),
            if (stop && claim.heldAt != null)
              Text(
                'Ask at ${claim.heldAt} if you’d like another try.',
                style: text.bodySmall?.copyWith(color: AppTheme.textSecondary),
              ),
            if (claim.status == ClaimStatus.challenged && onAnswer != null) ...[
              const SizedBox(height: AppTheme.spaceSM),
              ElevatedButton(
                onPressed: onAnswer,
                child: const Text('Answer the questions'),
              ),
            ],
            if (claim.pickupCode case final code?)
              _PickupPanel(claim: claim, code: code, desk: desk),
          ],
        ),
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.done, required this.stopped});

  final int done;
  final bool stopped;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, step) in ClaimTracker.steps.indexed)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: i < ClaimTracker.steps.length - 1 ? 4 : 0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < done
                          ? AppTheme.successColor
                          : stopped && i == done
                          ? AppTheme.errorColor.withValues(alpha: 0.5)
                          : i == done
                          ? AppTheme.primaryColor.withValues(alpha: 0.5)
                          : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXS),
                  Text(
                    stopped && i == done ? 'Not verified' : step,
                    style: text.labelSmall?.copyWith(
                      color: i < done || i == done
                          ? AppTheme.textPrimary
                          : AppTheme.textLight,
                      fontWeight: i == done ? FontWeight.w600 : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// What the owner shows at the desk, and where and when to go.
class _PickupPanel extends StatelessWidget {
  const _PickupPanel({required this.claim, required this.code, this.desk});

  final ClaimView claim;
  final String code;
  final DeskInfo? desk;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final collectBy = claim.collectBy?.toLocal();
    final overdue = collectBy != null && collectBy.isBefore(DateTime.now());
    return Container(
      margin: const EdgeInsets.only(top: AppTheme.spaceMD),
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: AppTheme.successColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(
          color: AppTheme.successColor.withValues(alpha: 0.3),
        ),
      ),
      child: Wrap(
        spacing: AppTheme.spaceXL,
        runSpacing: AppTheme.spaceMD,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Your pickup code', style: text.bodySmall),
              SelectableText(
                ClaimTracker.formatCode(code),
                style: text.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
              Text('Show it with your student ID', style: text.bodySmall),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                desk?.name ?? claim.heldAt ?? 'The lost-and-found desk',
                style: text.titleSmall,
              ),
              if (desk?.location case final where?) Text(where),
              if (desk?.hours case final hours?) Text('Open $hours'),
              if (collectBy != null)
                Text(
                  'Collect by ${shortDate(collectBy)}'
                  '${overdue ? ': overdue, go soon' : ''}',
                  style: overdue
                      ? const TextStyle(color: AppTheme.errorColor)
                      : null,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
