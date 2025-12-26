import 'dart:math';
import 'package:flutter/material.dart';
import '../config/theme.dart';

class ParticleNetworkBackground extends StatefulWidget {
  final ScrollController scrollController;

  const ParticleNetworkBackground({
    super.key,
    required this.scrollController,
  });

  @override
  State<ParticleNetworkBackground> createState() =>
      _ParticleNetworkBackgroundState();
}

class _ParticleNetworkBackgroundState extends State<ParticleNetworkBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Particle> _particles = [];
  final Random _random = Random();
  double _scrollOffset = 0;
  Offset _mousePosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1), // Ticker for physics
    )..repeat();

    widget.scrollController.addListener(_onScroll);
    _initParticles();
  }

  void _onScroll() {
    setState(() {
      _scrollOffset = widget.scrollController.offset;
    });
  }

  void _initParticles() {
    // Increased particle count for better density
    for (int i = 0; i < 120; i++) {
      _particles.add(
        Particle(
          x: _random.nextDouble(),
          y: _random.nextDouble(),
          vx: (_random.nextDouble() - 0.5) * 0.5,
          vy: (_random.nextDouble() - 0.5) * 0.5,
          depth: _random.nextDouble(), // 0.0 (far) to 1.0 (near)
          color: _random.nextBool()
              ? AppTheme.primaryColor
              : AppTheme.accentColor,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (event) {
        setState(() {
          _mousePosition = event.localPosition;
        });
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: AdvancedNetworkPainter(
              particles: _particles,
              scrollOffset: _scrollOffset,
              mousePosition: _mousePosition,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class Particle {
  double x; // 0.0 to 1.0 normalized position
  double y; // 0.0 to 1.0 normalized position
  double vx; // Velocity X
  double vy; // Velocity Y
  final double depth; // Z-index simulation (0.1 to 1.0)
  final Color color;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.depth,
    required this.color,
  });
}

class AdvancedNetworkPainter extends CustomPainter {
  final List<Particle> particles;
  final double scrollOffset;
  final Offset mousePosition;

  AdvancedNetworkPainter({
    required this.particles,
    required this.scrollOffset,
    required this.mousePosition,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Pre-calculate common values
    final double connectionDist = 180.0;
    final double mouseRadius = 250.0;

    // Gradient Paint Cache
    final Paint linePaint = Paint()
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    final Paint dotPaint = Paint()..style = PaintingStyle.fill;

    // Physics Step & Draw
    for (var i = 0; i < particles.length; i++) {
      var p = particles[i];

      // 1. Physics Update
      // Basic movement
      p.x += p.vx * 0.002 * (0.5 + p.depth); // Near particles move faster
      p.y += p.vy * 0.002 * (0.5 + p.depth);

      // Mouse Interaction (Repulsion)
      double screenX = p.x * size.width;
      // Parallax Y calculation
      double parallaxY = (p.y * size.height) - (scrollOffset * 0.5 * p.depth);
      // Infinite scroll wrapping for Y
      double screenY = parallaxY % size.height;
      if (screenY < 0) screenY += size.height;

      double dx = screenX - mousePosition.dx;
      double dy = screenY - mousePosition.dy;
      double distToMouse = sqrt(dx * dx + dy * dy);

      if (distToMouse < mouseRadius) {
        double force = (mouseRadius - distToMouse) / mouseRadius;
        double angle = atan2(dy, dx);
        p.x += cos(angle) * force * 0.005 * p.depth;
        p.y += sin(angle) * force * 0.005 * p.depth;
      }

      // Boundary Wrapping
      if (p.x < 0) p.x = 1;
      if (p.x > 1) p.x = 0;
      if (p.y < 0)
        p.y = 1; // Logic handled by parallax offset, but good for base state
      if (p.y > 1) p.y = 0;

      // 2. Draw Connections
      for (var j = i + 1; j < particles.length; j++) {
        var p2 = particles[j];

        // Calculate screen positions for p2
        double screenX2 = p2.x * size.width;
        double parallaxY2 =
            (p2.y * size.height) - (scrollOffset * 0.5 * p2.depth);
        double screenY2 = parallaxY2 % size.height;
        if (screenY2 < 0) screenY2 += size.height;

        double dist = sqrt(
          pow(screenX - screenX2, 2) + pow(screenY - screenY2, 2),
        );

        if (dist < connectionDist) {
          // Depth check: only connect if close in depth too?
          // Or just connect based on screen space for that "network" look
          // Opacity based on distance AND depth matching
          double opacity = (1 - dist / connectionDist);
          opacity *= (p.depth + p2.depth) / 2; // Faint if far away
          opacity *= 0.6; // Max opacity cap

          // Color blending
          // We'll use p.color for simplicity, or mixing?
          linePaint.color = p.color.withOpacity(opacity);

          if (opacity > 0.05) {
            canvas.drawLine(
              Offset(screenX, screenY),
              Offset(screenX2, screenY2),
              linePaint,
            );
          }
        }
      }

      // 3. Draw Particle
      // Size depends on depth (Perspective)
      double radius = (p.depth * 4) + 1;
      // Opacity depends on depth
      dotPaint.color = p.color.withOpacity(
        0.3 + (p.depth * 0.5),
      ); // Far objects are fainter

      // Draw glow
      if (p.depth > 0.8) {
        canvas.drawCircle(
          Offset(screenX, screenY),
          radius * 2,
          Paint()..color = p.color.withOpacity(0.1),
        );
      }
      canvas.drawCircle(Offset(screenX, screenY), radius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant AdvancedNetworkPainter oldDelegate) => true;
}
