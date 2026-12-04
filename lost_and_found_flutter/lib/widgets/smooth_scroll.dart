import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A scroll controller whose mouse wheel glides. Flutter on the web moves a
/// page by a wheel notch's whole step in one frame, which reads as jerky;
/// this animates each notch instead, and quick notches add to the same
/// glide. Trackpads, which send many small steps that are already smooth,
/// touch, and anyone who asked for less motion keep moving directly.
class SmoothScrollController extends ScrollController {
  SmoothScrollController({
    super.initialScrollOffset,
    super.keepScrollOffset,
    super.debugLabel,
  });

  /// Steps at least this big are a mouse wheel's notch; smaller ones come
  /// from a trackpad.
  static const notch = 40.0;

  /// How long a notch takes to glide.
  static const glide = Duration(milliseconds: 220);

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _GlidingPosition(
    physics: physics,
    context: context,
    initialPixels: initialScrollOffset,
    keepScrollOffset: keepScrollOffset,
    oldPosition: oldPosition,
    debugLabel: debugLabel,
  );
}

class _GlidingPosition extends ScrollPositionWithSingleContext {
  _GlidingPosition({
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  /// Where the glide in progress ends.
  double? _target;

  @override
  void pointerScroll(double delta) {
    final still =
        MediaQuery.maybeDisableAnimationsOf(context.notificationContext!) ??
        false;
    if (delta.abs() < SmoothScrollController.notch || still) {
      _target = null;
      super.pointerScroll(delta);
      return;
    }
    final from = activity is DrivenScrollActivity && _target != null
        ? _target!
        : pixels;
    final to = math.min(
      math.max(from + delta, minScrollExtent),
      maxScrollExtent,
    );
    if (to == pixels) return;
    _target = to;
    updateUserScrollDirection(
      delta > 0 ? ScrollDirection.reverse : ScrollDirection.forward,
    );
    animateTo(
      to,
      duration: SmoothScrollController.glide,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void beginActivity(ScrollActivity? newActivity) {
    super.beginActivity(newActivity);
    // A drag, a fling or the end of the glide: start afresh next notch.
    if (newActivity is! DrivenScrollActivity) _target = null;
  }
}

/// Gives [builder] a [SmoothScrollController] that lives as long as this
/// widget, for pages that have no state of their own to keep one in.
class SmoothScroll extends StatefulWidget {
  const SmoothScroll({super.key, required this.builder});

  final Widget Function(BuildContext context, ScrollController controller)
  builder;

  @override
  State<SmoothScroll> createState() => _SmoothScrollState();
}

class _SmoothScrollState extends State<SmoothScroll> {
  final _controller = SmoothScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}
