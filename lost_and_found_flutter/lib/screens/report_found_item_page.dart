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

/// Desk intake, for staff. Someone brings a found item to the desk; staff
/// photograph it, tap its category and flags, and type where it was found
/// and anything the finder told them. Everything else is read from the
/// photos on the server, and the desk then holds the item.
class ReportFoundItemPage extends StatefulWidget {
  const ReportFoundItemPage({super.key, this.loadDesk});

  /// The desk the signed-in staff member logs at; asks the server when not
  /// given.
  final Future<String?> Function()? loadDesk;

  static const minPhotos = 3;
  static const maxPhotos = 5;
  static const maxNoteLength = 500;

  @override
  State<ReportFoundItemPage> createState() => _ReportFoundItemPageState();
}

class _ReportFoundItemPageState extends State<ReportFoundItemPage> {
  final _locationController = TextEditingController();
  final _noteController = TextEditingController();
  final _emailController = TextEditingController();
  final _timer = Stopwatch()..start();
  late final Future<String?> _desk = (widget.loadDesk ?? _myDesk)().catchError(
    (_) => null,
  );
  List<XFile> _photos = [];
  XFile? _contentsPhoto;
  String? _category;
  final Set<IntakeFlag> _flags = {};
  bool _isSubmitting = false;

  static const _categories = [
    'Electronics',
    'Wallet/Purse',
    'Keys',
    'Phone',
    'Jewelry',
    'Documents',
    'Bag/Backpack',
    'Clothing',
    'Other',
  ];

  static const _flagLabels = {
    IntakeFlag.valuable: 'Valuable',
    IntakeFlag.idOrCards: 'Has ID or cards',
    IntakeFlag.closedWithContents: 'Closed, something inside',
    IntakeFlag.damaged: 'Damaged or wet',
  };

  static Future<String?> _myDesk() async =>
      (await ApiService().desks()).mine?.name;

  @override
  void dispose() {
    _locationController.dispose();
    _noteController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String? get _missing {
    if (_photos.length < ReportFoundItemPage.minPhotos) {
      return 'Add at least ${ReportFoundItemPage.minPhotos} photos';
    }
    if (_category == null) return 'Pick what kind of item it is';
    if (_locationController.text.trim().isEmpty) {
      return 'Add where it was found';
    }
    return null;
  }

  Future<void> _submit() async {
    final missing = _missing;
    if (missing != null) {
      showMessage(context, missing, error: true);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final receipt = await ApiService().submitFoundItem(
        photos: _photos,
        category: _category!,
        flags: _flags.toList(),
        location: _locationController.text.trim(),
        timeTaken: _timer.elapsed,
        contentsPhoto: _flags.contains(IntakeFlag.closedWithContents)
            ? _contentsPhoto
            : null,
        finderNote: _noteController.text.trim(),
        finderEmail: _emailController.text.trim(),
      );
      if (!mounted) return;
      showMessage(
        context,
        'Logged as item #$receipt. It’s listed once the photos are checked.',
        color: AppTheme.successColor,
      );
      context.go('/admin');
    } on IntakeRejected catch (e) {
      if (mounted) showMessage(context, e.reason, error: true);
    } catch (_) {
      if (mounted) {
        showMessage(
          context,
          'Couldn’t send it. Check your connection and try again.',
          error: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: const PageBar(title: Text('Log a found item'), parent: '/admin'),
      body: SmoothScroll(
        builder: (context, scroll) => SingleChildScrollView(
          controller: scroll,
          padding: AppTheme.pagePadding(context, maxWidth: 720).copyWith(
            top: AppTheme.spaceXL,
            bottom: AppTheme.space2XL,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FutureBuilder<String?>(
                    future: _desk,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const SizedBox.shrink();
                      }
                      final desk = snapshot.data;
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppTheme.spaceMD,
                        ),
                        child: Text(
                          desk == null
                              ? 'You’re not at a desk yet: ask an admin to add '
                                    'you to one before logging items.'
                              : 'Logging at $desk',
                          style: text.titleSmall?.copyWith(
                            color: desk == null
                                ? Colors.red
                                : AppTheme.textSecondary,
                          ),
                        ),
                      );
                    },
                  ),
                  Text(
                    'Photograph it from a few sides',
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXS),
                  Text(
                    '${ReportFoundItemPage.minPhotos} to '
                    '${ReportFoundItemPage.maxPhotos} photos: a close-up of any '
                    'sticker, mark or damage, and one where no name, address or '
                    'ID card can be read.',
                    style: text.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceMD),
                  PhotoCaptureWidget(
                    maxPhotos: ReportFoundItemPage.maxPhotos,
                    onPhotosChanged: (photos) =>
                        setState(() => _photos = photos),
                  ),
                  const SizedBox(height: AppTheme.spaceXL),

                  Text('What is it?', style: text.titleMedium),
                  const SizedBox(height: AppTheme.spaceSM),
                  Wrap(
                    spacing: AppTheme.spaceSM,
                    runSpacing: AppTheme.spaceSM,
                    children: [
                      for (final category in _categories)
                        ChoiceChip(
                          label: Text(category),
                          selected: _category == category,
                          onSelected: (_) =>
                              setState(() => _category = category),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spaceXL),

                  Text('Anything to know?', style: text.titleMedium),
                  const SizedBox(height: AppTheme.spaceSM),
                  Wrap(
                    spacing: AppTheme.spaceSM,
                    runSpacing: AppTheme.spaceSM,
                    children: [
                      for (final entry in _flagLabels.entries)
                        FilterChip(
                          label: Text(entry.value),
                          selected: _flags.contains(entry.key),
                          onSelected: (on) => setState(() {
                            on
                                ? _flags.add(entry.key)
                                : _flags.remove(entry.key);
                          }),
                        ),
                    ],
                  ),
                  if (_flags.contains(IntakeFlag.closedWithContents)) ...[
                    const SizedBox(height: AppTheme.spaceLG),
                    Text('Photo of what’s inside', style: text.titleMedium),
                    Text(
                      'Only staff ever see it. It lets the owner prove the '
                      'item is theirs.',
                      style: text.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    PhotoCaptureWidget(
                      maxPhotos: 1,
                      onPhotosChanged: (photos) =>
                          setState(() => _contentsPhoto = photos.firstOrNull),
                    ),
                  ],
                  const SizedBox(height: AppTheme.spaceXL),

                  TextField(
                    controller: _noteController,
                    maxLength: ReportFoundItemPage.maxNoteLength,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'What the finder told you (optional)',
                      hintText:
                          'Front zip pocket has a bus pass; strap clip is broken',
                      helperText:
                          'Only staff see this. It becomes questions only the '
                          'owner can answer.',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceLG),

                  TextField(
                    controller: _locationController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Where was it found?',
                      hintText: 'Snell Library, 2nd floor',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceLG),

                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Finder’s email (optional)',
                      helperText:
                          'Only staff see this. Someone who has seen the item '
                          'can’t then claim it.',
                      prefixIcon: Icon(Icons.alternate_email),
                    ),
                  ),
                  const SizedBox(height: AppTheme.space2XL),

                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppTheme.spaceLG,
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text('Log item'),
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
