import 'package:flutter/material.dart';

import '../config/theme.dart';
import 'navigation_bar.dart';
import 'particle_network_bg.dart';
import 'smooth_scroll.dart';

typedef LandingShellChildrenBuilder =
    List<Widget> Function(
      BuildContext context,
      ScrollController scrollController,
      bool isMobile,
    );

/// Reusable marketing/landing shell:
/// - Particle background bound to a shared, gliding ScrollController
/// - Top navigation bar + mobile drawer
/// - Scrollable column content with a consistent top spacer
class LandingShell extends StatefulWidget {
  final LandingShellChildrenBuilder childrenBuilder;
  final Color backgroundColor;
  final double topSpacerHeight;

  const LandingShell({
    super.key,
    required this.childrenBuilder,
    this.backgroundColor = AppTheme.backgroundColor,
    this.topSpacerHeight = 90,
  });

  @override
  State<LandingShell> createState() => _LandingShellState();
}

class _LandingShellState extends State<LandingShell> {
  final ScrollController _scrollController = SmoothScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);

    return Scaffold(
      backgroundColor: widget.backgroundColor,
      drawer: const MobileNavigationDrawer(),
      body: Stack(
        children: [
          Positioned.fill(
            child: ParticleNetworkBackground(
              scrollController: _scrollController,
            ),
          ),
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                SizedBox(height: widget.topSpacerHeight),
                // Each section on its own layer: scrolling moves layers
                // instead of repainting the page.
                for (final section in widget.childrenBuilder(
                  context,
                  _scrollController,
                  isMobile,
                ))
                  RepaintBoundary(child: section),
              ],
            ),
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: RepaintBoundary(child: LandingNavigationBar()),
          ),
        ],
      ),
    );
  }
}
