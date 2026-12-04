import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// The width, in pixels, to decode a photo shown [logicalWidth] wide: what
/// the screen needs, with room for a crop that fills a box of another shape.
/// A 1024-pixel photo decoded for a 48-pixel thumbnail wastes memory, and
/// over a long list pushes the others out of the image cache, so scrolling
/// back decodes them all again.
int decodeWidth(BuildContext context, double logicalWidth) =>
    (logicalWidth * MediaQuery.devicePixelRatioOf(context) * 1.5).ceil();

/// A photo sent as base64, decoded once. Decoding it in a page's build meant
/// new bytes on every rebuild, so the image was decoded again and flickered.
class Base64Image extends StatefulWidget {
  const Base64Image(
    this.data, {
    super.key,
    this.fit,
    this.width,
    this.height,
    this.shownWidth,
    this.semanticLabel,
  });

  final String data;
  final BoxFit? fit;
  final double? width;
  final double? height;

  /// How wide it appears, when that's much smaller than the photo: it is
  /// then decoded at about that size ([decodeWidth]).
  final double? shownWidth;

  /// What a screen reader says for the photo.
  final String? semanticLabel;

  @override
  State<Base64Image> createState() => _Base64ImageState();
}

class _Base64ImageState extends State<Base64Image> {
  late Uint8List _bytes = base64Decode(widget.data);

  @override
  void didUpdateWidget(Base64Image old) {
    super.didUpdateWidget(old);
    if (!identical(old.data, widget.data) && old.data != widget.data) {
      _bytes = base64Decode(widget.data);
    }
  }

  @override
  Widget build(BuildContext context) => Image.memory(
    _bytes,
    fit: widget.fit,
    width: widget.width,
    height: widget.height,
    cacheWidth: switch (widget.shownWidth) {
      final w? => decodeWidth(context, w),
      null => null,
    },
    gaplessPlayback: true,
    semanticLabel: widget.semanticLabel,
  );
}
