import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../config/theme.dart';
import '../utils/reduced_motion.dart';

/// The landing pages' network of drifting dots, kept light enough that the
/// page scrolls smoothly over it on a phone:
/// - a few dozen dots, fewer on a small screen;
/// - drawn in about sixteen batched calls on its own layer, so nothing above
///   it repaints when it moves, and the page never rebuilds for it;
/// - motion by elapsed time, the same speed at 60 or 120 frames a second;
/// - still while [scrollController]'s page scrolls, and for anyone who asked
///   for less motion.
class ParticleNetworkBackground extends StatefulWidget {
  const ParticleNetworkBackground({super.key, required this.scrollController});

  /// The page this sits behind.
  final ScrollController scrollController;

  @override
  State<ParticleNetworkBackground> createState() =>
      _ParticleNetworkBackgroundState();
}

class _ParticleNetworkBackgroundState extends State<ParticleNetworkBackground>
    with SingleTickerProviderStateMixin {
  /// How long the page must be still before the dots move again.
  static const _settle = Duration(milliseconds: 300);

  final _network = _Network(Random(7));
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  Timer? _resume;
  bool _still = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(ParticleNetworkBackground old) {
    super.didUpdateWidget(old);
    if (old.scrollController != widget.scrollController) {
      old.scrollController.removeListener(_onScroll);
      widget.scrollController.addListener(_onScroll);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context) || prefersReducedMotion();
    _move(!_still);
  }

  void _onScroll() {
    _move(false);
    _resume?.cancel();
    _resume = Timer(_settle, () {
      if (mounted) _move(!_still);
    });
  }

  void _move(bool on) {
    if (on && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!on && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _tick(Duration elapsed) {
    // After a pause the first step is short, not a jump.
    final dt = min((elapsed - _last).inMicroseconds / 1e6, 0.05);
    _last = elapsed;
    _network.step(dt);
  }

  @override
  void dispose() {
    _resume?.cancel();
    widget.scrollController.removeListener(_onScroll);
    _ticker.dispose();
    _network.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: LayoutBuilder(
      builder: (context, box) {
        _network.fit(box.biggest);
        return CustomPaint(
          painter: _NetworkPainter(_network),
          size: Size.infinite,
          isComplex: true,
          willChange: !_still,
        );
      },
    ),
  );
}

/// The dots, as flat lists so a frame allocates nothing. Positions are 0–1
/// of the screen; [step] moves them and repaints.
class _Network extends ChangeNotifier {
  _Network(this._random);

  final Random _random;
  int _count = 0;
  Size _size = Size.zero;
  double _link = 0;

  late Float32List _x, _y, _vx, _vy, _depth;
  late Uint8List _color;

  /// Scratch space for one frame: screen positions, and line ends per
  /// colour and fade.
  late Float32List _screen;
  final _lines = List<Float32List>.filled(_Paints.lineKinds, Float32List(0));
  final _lineLength = List<int>.filled(_Paints.lineKinds, 0);
  final _dots = List<Float32List>.filled(_Paints.dotKinds, Float32List(0));
  final _dotLength = List<int>.filled(_Paints.dotKinds, 0);

  /// About one dot per 24,000 square pixels: 42 on a desktop, 22 on a phone.
  void fit(Size size) {
    if (size == _size || size.isEmpty || !size.isFinite) return;
    _size = size;
    final count = min(max((size.width * size.height / 24000).round(), 22), 42);
    _link = min(220.0, 1.35 * sqrt(size.width * size.height / count));
    if (count == _count) return;
    _count = count;
    _x = Float32List(count);
    _y = Float32List(count);
    _vx = Float32List(count);
    _vy = Float32List(count);
    _depth = Float32List(count);
    _color = Uint8List(count);
    for (var i = 0; i < count; i++) {
      _x[i] = _random.nextDouble();
      _y[i] = _random.nextDouble();
      _vx[i] = _random.nextDouble() - 0.5;
      _vy[i] = _random.nextDouble() - 0.5;
      _depth[i] = _random.nextDouble();
      _color[i] = _random.nextInt(2);
    }
    _screen = Float32List(count * 2);
    final pairs = count * (count - 1) ~/ 2;
    for (var k = 0; k < _Paints.lineKinds; k++) {
      _lines[k] = Float32List(pairs * 4);
    }
    for (var k = 0; k < _Paints.dotKinds; k++) {
      _dots[k] = Float32List(count * 2);
    }
  }

  void step(double dt) {
    for (var i = 0; i < _count; i++) {
      final speed = 0.05 * (0.5 + _depth[i]) * dt;
      _x[i] = (_x[i] + _vx[i] * speed) % 1.0;
      _y[i] = (_y[i] + _vy[i] * speed) % 1.0;
    }
    notifyListeners();
  }

  void paint(Canvas canvas, Size size, _Paints paints) {
    if (_count == 0) return;
    for (var i = 0; i < _count; i++) {
      _screen[i * 2] = _x[i] * size.width;
      _screen[i * 2 + 1] = _y[i] * size.height;
    }
    _lineLength.fillRange(0, _Paints.lineKinds, 0);
    _dotLength.fillRange(0, _Paints.dotKinds, 0);
    final link2 = _link * _link;
    for (var i = 0; i < _count; i++) {
      final x1 = _screen[i * 2], y1 = _screen[i * 2 + 1];
      for (var j = i + 1; j < _count; j++) {
        final dx = x1 - _screen[j * 2], dy = y1 - _screen[j * 2 + 1];
        final d2 = dx * dx + dy * dy;
        if (d2 >= link2) continue;
        // Closer and nearer pairs draw stronger: one of four fades.
        final strength = (1 - sqrt(d2) / _link) * (_depth[i] + _depth[j]) / 2;
        final fade = (strength * _Paints.lineFades).floor();
        if (fade <= 0) continue;
        final k = _color[i] * _Paints.lineFades + min<int>(fade, 4) - 1;
        var n = _lineLength[k];
        final list = _lines[k];
        list[n++] = x1;
        list[n++] = y1;
        list[n++] = _screen[j * 2];
        list[n++] = _screen[j * 2 + 1];
        _lineLength[k] = n;
      }
      // Three sizes of dot: far, middle, near.
      final k =
          _color[i] * _Paints.dotSizes + min<int>((_depth[i] * 3).floor(), 2);
      var n = _dotLength[k];
      _dots[k][n++] = x1;
      _dots[k][n++] = y1;
      _dotLength[k] = n;
    }
    for (var k = 0; k < _Paints.lineKinds; k++) {
      if (_lineLength[k] == 0) continue;
      canvas.drawRawPoints(
        PointMode.lines,
        Float32List.sublistView(_lines[k], 0, _lineLength[k]),
        paints.lines[k],
      );
    }
    for (var k = 0; k < _Paints.dotKinds; k++) {
      if (_dotLength[k] == 0) continue;
      final points = Float32List.sublistView(_dots[k], 0, _dotLength[k]);
      // The nearest dots get a soft halo.
      if (k % _Paints.dotSizes == 2) {
        canvas.drawRawPoints(PointMode.points, points, paints.halos[k]);
      }
      canvas.drawRawPoints(PointMode.points, points, paints.dots[k]);
    }
  }
}

/// Every paint the network uses, made once.
class _Paints {
  static const colors = [AppTheme.primaryColor, AppTheme.accentColor];
  static const lineFades = 4;
  static const lineKinds = 2 * lineFades;
  static const dotSizes = 3;
  static const dotKinds = 2 * dotSizes;

  static final instance = _Paints._();

  _Paints._()
    : lines = [
        for (final c in colors)
          for (var f = 1; f <= lineFades; f++)
            Paint()
              ..color = c.withValues(alpha: 0.6 * f / lineFades)
              ..strokeWidth = 1
              ..strokeCap = StrokeCap.round,
      ],
      dots = [
        for (final c in colors)
          for (var s = 0; s < dotSizes; s++)
            Paint()
              ..color = c.withValues(alpha: 0.35 + 0.2 * s)
              ..strokeWidth = 3.0 + 2.5 * s
              ..strokeCap = StrokeCap.round,
      ],
      halos = [
        for (final c in colors)
          for (var s = 0; s < dotSizes; s++)
            Paint()
              ..color = c.withValues(alpha: 0.1)
              ..strokeWidth = 2 * (3.0 + 2.5 * s)
              ..strokeCap = StrokeCap.round,
      ];

  final List<Paint> lines;
  final List<Paint> dots;
  final List<Paint> halos;
}

class _NetworkPainter extends CustomPainter {
  _NetworkPainter(this.network) : super(repaint: network);

  final _Network network;

  @override
  void paint(Canvas canvas, Size size) =>
      network.paint(canvas, size, _Paints.instance);

  @override
  bool shouldRepaint(_NetworkPainter old) => old.network != network;
}
