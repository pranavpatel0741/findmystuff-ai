import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../config/theme.dart';
import 'base64_image.dart';

/// Widget for capturing and managing multiple photos
class PhotoCaptureWidget extends StatefulWidget {
  final int maxPhotos;
  final Function(List<XFile>) onPhotosChanged;
  final List<XFile>? initialPhotos;

  /// Picks the file as it is, without resizing, which would drop the date
  /// it was taken.
  final bool keepOriginal;

  const PhotoCaptureWidget({
    super.key,
    this.maxPhotos = 4,
    required this.onPhotosChanged,
    this.initialPhotos,
    this.keepOriginal = false,
  });

  @override
  State<PhotoCaptureWidget> createState() => _PhotoCaptureWidgetState();
}

class _PhotoCaptureWidgetState extends State<PhotoCaptureWidget> {
  final ImagePicker _picker = ImagePicker();
  List<XFile> _photos = [];

  /// Preview bytes, read once per photo. Image.network(path) only works on
  /// web; bytes work on every platform.
  final Map<String, Future<Uint8List>> _previewBytes = {};

  Future<Uint8List> _preview(XFile photo) =>
      _previewBytes.putIfAbsent(photo.path, photo.readAsBytes);

  @override
  void initState() {
    super.initState();
    if (widget.initialPhotos != null) {
      _photos = List.from(widget.initialPhotos!);
    }
  }

  // Remove compress method since XFile handles it differently on web

  Future<void> _addPhoto(ImageSource source) async {
    if (_photos.length >= widget.maxPhotos) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Maximum ${widget.maxPhotos} photos allowed')),
        );
      }
      return;
    }

    try {
      final XFile? image = widget.keepOriginal
          ? await _picker.pickImage(source: source)
          // The browser or phone makes the 1024-pixel copy the server
          // takes: natively and fast, where doing it in Dart froze the page.
          : await _picker.pickImage(
              source: source,
              maxWidth: 1024,
              maxHeight: 1024,
              imageQuality: 85,
            );

      if (image != null && mounted) {
        setState(() {
          _photos.add(image);
        });
        widget.onPhotosChanged(_photos);
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to capture photo')),
        );
      }
    }
  }

  void _removePhoto(int index) {
    setState(() {
      _photos.removeAt(index);
    });
    widget.onPhotosChanged(_photos);
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _addPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _addPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Photos (${_photos.length}/${widget.maxPhotos})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (_photos.length < widget.maxPhotos)
              TextButton.icon(
                onPressed: _showPhotoOptions,
                icon: const Icon(Icons.add_a_photo),
                label: const Text('Add Photo'),
              ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMD),
        if (_photos.isEmpty)
          Container(
            height: 150,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300, width: 2),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              color: Colors.grey.shade50,
            ),
            child: InkWell(
              onTap: _showPhotoOptions,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    Text(
                      widget.maxPhotos == 1
                          ? 'Add a photo'
                          : 'Add photos of the item',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceXS),
                    Text(
                      widget.maxPhotos == 1
                          ? 'One photo'
                          : 'Up to ${widget.maxPhotos} photos',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppTheme.spaceMD,
              mainAxisSpacing: AppTheme.spaceMD,
              childAspectRatio: 1,
            ),
            itemCount:
                _photos.length + (_photos.length < widget.maxPhotos ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == _photos.length) {
                return Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300, width: 2),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    color: Colors.grey.shade50,
                  ),
                  child: InkWell(
                    onTap: _showPhotoOptions,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_a_photo,
                          size: 40,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: AppTheme.spaceXS),
                        Text(
                          'Add Photo',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    child: FutureBuilder<Uint8List>(
                      future: _preview(_photos[index]),
                      builder: (context, snapshot) => snapshot.hasData
                          ? Image.memory(
                              snapshot.data!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              // A phone photo can be 12 megapixels; the
                              // tile is a few hundred pixels.
                              cacheWidth: decodeWidth(context, 180),
                              gaplessPlayback: true,
                            )
                          : Container(
                              color: Colors.grey.shade300,
                              child: const Icon(Icons.image),
                            ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => _removePhoto(index),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                      ),
                    ),
                  ),
                  // Only a set of photos has a main one.
                  if (index == 0 && widget.maxPhotos > 1)
                    Positioned(
                      bottom: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Main',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}
