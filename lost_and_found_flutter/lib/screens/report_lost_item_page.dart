import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../config/theme.dart';
import '../services/api_service.dart';
import '../widgets/photo_capture_widget.dart';
import '../utils/dates.dart';
import '../widgets/page_bar.dart';
import '../widgets/show_message.dart';
import '../widgets/smooth_scroll.dart';

/// Describe what you lost. Your own words, then whatever details you
/// remember, each marked sure or not sure. A detail you're not sure of
/// counts for less, but it never hides an item from you.
class ReportLostItemPage extends StatefulWidget {
  const ReportLostItemPage({super.key});

  @override
  State<ReportLostItemPage> createState() => _ReportLostItemPageState();
}

class _ReportLostItemPageState extends State<ReportLostItemPage> {
  final _words = TextEditingController();
  final _values = {
    for (final type in LossFieldType.values) type: TextEditingController(),
  };
  final _sure = {for (final type in LossFieldType.values) type: true};
  XFile? _photo;
  DateTime? _lostAt;
  bool _isSubmitting = false;

  static const _labels = {
    LossFieldType.category: ('What is it?', 'Backpack'),
    LossFieldType.colour: ('Colour', 'Navy blue'),
    LossFieldType.brand: ('Brand', 'The North Face'),
    LossFieldType.material: ('Material', 'Nylon'),
    LossFieldType.marks: (
      'Anything that marks it as yours',
      'Sticker on the back, frayed strap',
    ),
    LossFieldType.place: ('Where you think you lost it', 'Snell Library'),
  };

  @override
  void dispose() {
    _words.dispose();
    for (final c in _values.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final fields = [
      for (final type in LossFieldType.values)
        if (_values[type]!.text.trim().isNotEmpty)
          LossField(
            field: type,
            value: _values[type]!.text.trim(),
            sure: _sure[type]!,
          ),
    ];
    if (_words.text.trim().isEmpty && fields.isEmpty && _photo == null) {
      showMessage(
        context,
        'Describe what you lost, or add a photo of one like it',
        error: true,
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final result = await ApiService().fileLossReport(
        text: _words.text.trim(),
        fields: fields,
        photo: _photo,
        lostAt: _lostAt,
      );
      if (mounted) context.push('/results', extra: result);
    } on LossReportRejected catch (e) {
      if (mounted) showMessage(context, e.reason, error: true);
    } catch (_) {
      if (mounted) {
        showMessage(
          context,
          'Couldn’t search. Check your connection and try again.',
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
      appBar: const PageBar(title: Text('Report a lost item')),
      body: SmoothScroll(
        builder: (context, scroll) => SingleChildScrollView(
          controller: scroll,
          padding: AppTheme.pagePadding(
            context,
            maxWidth: 720,
          ).copyWith(top: AppTheme.spaceXL, bottom: AppTheme.space2XL),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'What did you lose?',
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceMD),
                  TextField(
                    controller: _words,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'In your own words',
                      hintText: 'My blue backpack, left it after a lecture',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXL),
                  Text('Details you remember', style: text.titleMedium),
                  Text(
                    'Turn off “Sure” for anything you’re guessing at.',
                    style: text.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceSM),
                  for (final type in LossFieldType.values) _field(type),
                  const SizedBox(height: AppTheme.spaceLG),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: Text(
                      _lostAt == null
                          ? 'When did you lose it? (optional)'
                          : 'Lost on ${shortDate(_lostAt!)}',
                    ),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 365),
                        ),
                        lastDate: DateTime.now(),
                      );
                      if (date != null && mounted) {
                        setState(() => _lostAt = date);
                      }
                    },
                  ),
                  const SizedBox(height: AppTheme.spaceMD),
                  Text(
                    'A photo of one like it (optional)',
                    style: text.titleMedium,
                  ),
                  const SizedBox(height: AppTheme.spaceSM),
                  PhotoCaptureWidget(
                    maxPhotos: 1,
                    onPhotosChanged: (photos) =>
                        setState(() => _photo = photos.firstOrNull),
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
                        : const Text('Search'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(LossFieldType type) {
    final (label, hint) = _labels[type]!;
    return Padding(
      padding: const EdgeInsets.only(top: AppTheme.spaceSM),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _values[type],
              decoration: InputDecoration(labelText: label, hintText: hint),
            ),
          ),
          const SizedBox(width: AppTheme.spaceSM),
          Column(
            children: [
              Switch(
                value: _sure[type]!,
                onChanged: (v) => setState(() => _sure[type] = v),
              ),
              Text('Sure', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
