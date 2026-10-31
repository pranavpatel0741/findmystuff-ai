import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../config/theme.dart';
import '../services/api_service.dart';

/// The claimant's questions. Open-ended, answered once. Afterwards the
/// claimant learns only "submitted" or "could not be verified", never which
/// answers were right.
class ChallengePage extends StatefulWidget {
  const ChallengePage({super.key, required this.challenge});

  final ChallengeView challenge;

  @override
  State<ChallengePage> createState() => _ChallengePageState();
}

class _ChallengePageState extends State<ChallengePage> {
  late final _answers = [
    for (final _ in widget.challenge.questions) TextEditingController(),
  ];
  bool _sending = false;
  ClaimView? _outcome;

  @override
  void dispose() {
    for (final c in _answers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_answers.any((c) => c.text.trim().isEmpty)) {
      _show('Answer every question');
      return;
    }
    setState(() => _sending = true);
    try {
      final outcome = await ApiService().answerChallenge(
        widget.challenge.claimId,
        [for (final c in _answers) c.text.trim()],
      );
      if (mounted) setState(() => _outcome = outcome);
    } on ClaimRejected catch (e) {
      _show(e.reason);
    } catch (_) {
      _show('Couldn’t send your answers. Try again.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _show(String message) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), backgroundColor: Colors.red),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final outcome = _outcome;
    return Scaffold(
      appBar: AppBar(title: const Text('Prove it’s yours')),
      body: SingleChildScrollView(
        padding: AppTheme.getResponsivePadding(
          context,
        ).copyWith(top: AppTheme.spaceXL, bottom: AppTheme.space2XL),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: outcome != null || widget.challenge.unverifiable
                ? Column(
                    children: [
                      Icon(
                        outcome?.status == ClaimStatus.notVerified
                            ? Icons.help_outline
                            : Icons.hourglass_top,
                        size: 64,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(height: AppTheme.spaceMD),
                      Text(
                        outcome?.message ??
                            'This item can’t be checked with questions. '
                                'Staff will look at your claim and get back '
                                'to you.',
                        style: text.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppTheme.spaceLG),
                      ElevatedButton(
                        onPressed: () => context.go('/my-reports'),
                        child: const Text('Go to My reports'),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Answer from memory. You get one try, so take your '
                        'time.',
                        style: text.bodyLarge,
                      ),
                      const SizedBox(height: AppTheme.spaceLG),
                      for (final (i, question)
                          in widget.challenge.questions.indexed) ...[
                        Text(question, style: text.titleMedium),
                        const SizedBox(height: AppTheme.spaceSM),
                        TextField(
                          controller: _answers[i],
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText: 'In your own words',
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceLG),
                      ],
                      ElevatedButton(
                        onPressed: _sending ? null : _submit,
                        child: _sending
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Send answers'),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
