import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../config/theme.dart';
import '../services/api_service.dart';
import '../widgets/photo_capture_widget.dart';
import '../widgets/page_bar.dart';
import '../widgets/smooth_scroll.dart';

/// Quick search: a few words, or a photo of one like it. There are no
/// category, place or date filters on purpose: a misremembered detail
/// would hide your own item, so details only ever re-order what you see.
/// For more detail, report it as lost instead.
class SearchLostItemsPage extends StatefulWidget {
  const SearchLostItemsPage({super.key});

  @override
  State<SearchLostItemsPage> createState() => _SearchLostItemsPageState();
}

class _SearchLostItemsPageState extends State<SearchLostItemsPage> {
  final _searchController = TextEditingController();
  XFile? _photo;
  bool _searching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_searchController.text.trim().isEmpty && _photo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type what you lost, or add a photo')),
      );
      return;
    }
    setState(() => _searching = true);
    try {
      final result = await ApiService().fileLossReport(
        text: _searchController.text.trim(),
        fields: [],
        photo: _photo,
      );
      if (mounted) context.push('/results', extra: result);
    } on LossReportRejected catch (e) {
      _show(e.reason);
    } catch (_) {
      _show('Couldn’t search. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _show(String message) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), backgroundColor: Colors.red),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PageBar(title: Text('Search found items')),
      body: SmoothScroll(
        builder: (context, scroll) => SingleChildScrollView(
          controller: scroll,
          padding: AppTheme.pagePadding(
            context,
            maxWidth: 720,
          ).copyWith(top: AppTheme.spaceLG, bottom: AppTheme.space2XL),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                    decoration: const InputDecoration(
                      hintText: 'Navy backpack with a sticker on the back',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceMD),
                  PhotoCaptureWidget(
                    maxPhotos: 1,
                    onPhotosChanged: (photos) =>
                        setState(() => _photo = photos.firstOrNull),
                  ),
                  const SizedBox(height: AppTheme.spaceLG),
                  ElevatedButton(
                    onPressed: _searching ? null : _search,
                    child: _searching
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Search'),
                  ),
                  const SizedBox(height: AppTheme.spaceMD),
                  TextButton(
                    onPressed: () => context.push('/report-lost'),
                    child: const Text('Describe it in more detail'),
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
