import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../config/theme.dart';
import '../services/api_service.dart';
import '../widgets/photo_capture_widget.dart';
import '../widgets/page_bar.dart';
import '../widgets/show_message.dart';
import '../widgets/smooth_scroll.dart';

/// The claimant's questions. Open-ended, answered once. Afterwards the
/// claimant learns only "submitted" or "could not be verified", never which
/// answers were right.
///
/// They can also add an old photo of their own item. It goes with their
/// report and answers to the desk holding the item; it tells the claimant
/// nothing about the item.
const _photoSent = 'Your photo was sent to the desk holding the item.';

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
  XFile? _ownerPhoto;

  /// What happened to the photo, shown with the outcome.
  String? _photoNote;

  @override
  void dispose() {
    for (final c in _answers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_answers.any((c) => c.text.trim().isEmpty)) {
      showMessage(context, 'Answer every question', error: true);
      return;
    }
    setState(() => _sending = true);
    try {
      final outcome = await ApiService().answerChallenge(
        widget.challenge.claimId,
        [for (final c in _answers) c.text.trim()],
      );
      final note = await _sendPhoto();
      if (mounted) {
        setState(() {
          _outcome = outcome;
          _photoNote = note;
        });
      }
    } on ClaimRejected catch (e) {
      if (mounted) showMessage(context, e.reason, error: true);
    } catch (_) {
      if (mounted) {
        showMessage(
          context,
          'Couldn’t send your answers. Try again.',
          error: true,
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// Sends the chosen photo, if any. Answers already sent stay sent: a
  /// photo that fails says so and can be tried again.
  Future<String?> _sendPhoto() async {
    final photo = _ownerPhoto;
    if (photo == null) return null;
    try {
      await ApiService().addOwnerPhoto(widget.challenge.claimId, photo);
      _ownerPhoto = null;
      return _photoSent;
    } on ClaimRejected catch (e) {
      return 'The photo couldn’t be added: ${e.reason}';
    } catch (_) {
      return 'The photo couldn’t be added. Try again.';
    }
  }

  Future<void> _sendPhotoOnly() async {
    setState(() => _sending = true);
    final note = await _sendPhoto();
    if (mounted) {
      setState(() {
        _photoNote = note;
        _sending = false;
      });
    }
  }

  Widget _photoSection(TextTheme text) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Have an old photo of it? (optional)', style: text.titleMedium),
      const SizedBox(height: AppTheme.spaceXS),
      Text(
        'One you took before you lost it, from your camera roll. It goes '
        'with your report and answers to the desk holding the item, and only '
        'staff there see it. It is deleted with your report.',
        style: text.bodyMedium?.copyWith(color: AppTheme.textSecondary),
      ),
      const SizedBox(height: AppTheme.spaceSM),
      PhotoCaptureWidget(
        maxPhotos: 1,
        keepOriginal: true,
        onPhotosChanged: (photos) =>
            setState(() => _ownerPhoto = photos.firstOrNull),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final outcome = _outcome;
    return Scaffold(
      appBar: const PageBar(
        title: Text('Prove it’s yours'),
        parent: '/my-reports',
      ),
      body: SmoothScroll(
        builder: (context, scroll) => SingleChildScrollView(
          controller: scroll,
          padding: AppTheme.pagePadding(
            context,
            maxWidth: 720,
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
                        if (_photoNote case final note?) ...[
                          const SizedBox(height: AppTheme.spaceMD),
                          Text(note, textAlign: TextAlign.center),
                        ],
                        // Nothing to answer: the photo can still go to staff.
                        if (outcome == null && _photoNote != _photoSent) ...[
                          const SizedBox(height: AppTheme.spaceLG),
                          _photoSection(text),
                          const SizedBox(height: AppTheme.spaceSM),
                          OutlinedButton(
                            onPressed: _sending || _ownerPhoto == null
                                ? null
                                : _sendPhotoOnly,
                            child: const Text('Send photo to the desk'),
                          ),
                        ],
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
                        _photoSection(text),
                        const SizedBox(height: AppTheme.spaceLG),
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
      ),
    );
  }
}
