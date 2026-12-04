part of '../admin_claims_page.dart';

/// The sharp photos the desk took of [item], with the one of what is
/// inside, and the blurred image seekers get. Only the desk holding it
/// loads them.
class _StaffPhotos extends StatefulWidget {
  const _StaffPhotos({required this.item});

  final AdminItemView item;

  @override
  State<_StaffPhotos> createState() => _StaffPhotosState();
}

class _StaffPhotosState extends State<_StaffPhotos> {
  late final Future<ItemPhotos?> _photos = ApiService()
      .itemPhotos(widget.item.id)
      .then<ItemPhotos?>((p) => p)
      .catchError((_) => null);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return FutureBuilder<ItemPhotos?>(
      future: _photos,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 160,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final p = snapshot.data;
        if (p == null) return const Text('Couldn’t load the photos.');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Photos (staff at this desk only)', style: text.titleSmall),
            const SizedBox(height: AppTheme.spaceXS),
            _PhotoStrip(
              photos: [
                for (final (i, b) in p.photos.indexed) ('Photo ${i + 1}', b),
                if (p.contents case final c?) ('Inside', c),
              ],
            ),
            if (widget.item.blurredImageUrl case final url?) ...[
              const SizedBox(height: AppTheme.spaceSM),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    child: Image.network(
                      url,
                      width: 56,
                      height: 42,
                      fit: BoxFit.cover,
                      cacheWidth: decodeWidth(context, 56),
                      gaplessPlayback: true,
                      semanticLabel: 'The blurred photo students see',
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceSM),
                  Expanded(
                    child: Text(
                      'What students see: blurred, with nothing personal.',
                      style: text.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Labelled photos side by side; tap one to see it full size.
class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({required this.photos});

  /// Each photo's label, and the photo as base64.
  final List<(String, String)> photos;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) return const Text('No photos.');
    return SizedBox(
      height: 160,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: photos.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppTheme.spaceSM),
        itemBuilder: (context, i) {
          final (label, bytes) = photos[i];
          // The photo carries its label for a screen reader, so the
          // caption under it isn't read twice.
          final described = photos.length == 1
              ? label
              : '$label, ${i + 1} of ${photos.length}';
          return InkWell(
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => Dialog(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: InteractiveViewer(
                        child: Base64Image(
                          bytes,
                          semanticLabel: '$described, full size',
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppTheme.spaceSM),
                      child: ExcludeSemantics(child: Text(label)),
                    ),
                  ],
                ),
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    child: Base64Image(
                      bytes,
                      fit: BoxFit.cover,
                      width: 120,
                      shownWidth: 120,
                      semanticLabel: described,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                ExcludeSemantics(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
