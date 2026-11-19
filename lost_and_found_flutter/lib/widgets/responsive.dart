import 'package:flutter/material.dart';

/// Below this width a page is laid out for a phone.
const phoneWidth = 600.0;

/// From this width a page has room for two columns: a tablet held
/// sideways, or a desktop.
const twoColumnWidth = 1024.0;

/// Two columns side by side when there is room ([twoColumnWidth]), one
/// under the other otherwise: on a desk tablet held sideways the photos and
/// record sit next to what to do about them.
class TwoPane extends StatelessWidget {
  const TwoPane({super.key, required this.start, required this.end});

  /// The left column, or the top one when stacked.
  final List<Widget> start;

  /// The right column, or the bottom one when stacked.
  final List<Widget> end;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < twoColumnWidth - 48) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [...start, ...end],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: start,
            ),
          ),
          const SizedBox(width: 32),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: end,
            ),
          ),
        ],
      );
    },
  );
}

/// How many cards fit side by side in [width]: one on a phone, two on a
/// tablet, three on a desktop.
int cardColumns(double width) => width >= 900
    ? 3
    : width >= phoneWidth - 48
    ? 2
    : 1;

/// [children] as a grid of [cardColumns] equal columns.
class CardGrid extends StatelessWidget {
  const CardGrid({super.key, required this.children, this.gap = 16});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = cardColumns(box.maxWidth);
      final width = (box.maxWidth - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final c in children) SizedBox(width: width, child: c),
        ],
      );
    },
  );
}
