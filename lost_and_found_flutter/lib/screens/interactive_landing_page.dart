import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';
import '../widgets/particle_network_bg.dart';
import '../widgets/navigation_bar.dart';
import '../widgets/footer.dart';
import '../widgets/smooth_scroll.dart';
import '../widgets/surface_card.dart';

class InteractiveLandingPage extends StatefulWidget {
  const InteractiveLandingPage({super.key});

  @override
  State<InteractiveLandingPage> createState() => _InteractiveLandingPageState();
}

class _InteractiveLandingPageState extends State<InteractiveLandingPage> {
  final ScrollController _scrollController = SmoothScrollController();

  /// The section on screen. Only the dot nav and the pulse listen, so a
  /// change of section doesn't rebuild the page.
  final _section = ValueNotifier<int>(0);

  final GlobalKey _scrollViewKey = GlobalKey();
  final List<GlobalKey> _sectionKeys = List.generate(4, (_) => GlobalKey());
  Size? _lastLayoutSize;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _updateActiveSection();
    });
  }

  void _onScroll() {
    _updateActiveSection();
  }

  void _updateActiveSection() {
    if (!mounted) return;
    if (!_scrollController.hasClients) return;
    final scrollViewCtx = _scrollViewKey.currentContext;
    if (scrollViewCtx == null) return;
    final scrollViewRenderObject = scrollViewCtx.findRenderObject();
    if (scrollViewRenderObject == null) return;

    final viewportHeight = MediaQuery.sizeOf(context).height;
    final probeY = _scrollController.offset + viewportHeight * 0.33;

    final positions = <double>[];
    for (final key in _sectionKeys) {
      final ctx = key.currentContext;
      if (ctx == null) {
        positions.add(double.nan);
        continue;
      }
      final renderObject = ctx.findRenderObject();
      if (renderObject is! RenderBox) {
        positions.add(double.nan);
        continue;
      }

      final dyInViewport = renderObject
          .localToGlobal(Offset.zero, ancestor: scrollViewRenderObject)
          .dy;
      positions.add(_scrollController.offset + dyInViewport);
    }

    // If we can't measure, fall back to the previous section.
    if (positions.any((p) => p.isNaN)) return;

    int nextSection = 0;
    for (var i = 0; i < positions.length; i++) {
      final start = positions[i];
      final end = (i + 1 < positions.length)
          ? positions[i + 1]
          : double.infinity;
      if (probeY >= start && probeY < end) {
        nextSection = i;
        break;
      }
    }

    _section.value = nextSection;
  }

  @override
  void dispose() {
    _section.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(int index) {
    final ctx = _sectionKeys[index].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeInOutCubic,
        alignment: 0,
      );
      return;
    }

    // Fallback (should be rare, e.g., during first frame).
    final height = MediaQuery.sizeOf(context).height;
    _scrollController.animateTo(
      height * index,
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (_lastLayoutSize != size) {
      _lastLayoutSize = size;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _updateActiveSection();
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      drawer: const MobileNavigationDrawer(),
      body: Stack(
        children: [
          // 1. Dynamic Background
          ParticleNetworkBackground(scrollController: _scrollController),

          // 2. Scrollable Content
          SingleChildScrollView(
            key: _scrollViewKey,
            controller: _scrollController,
            child: Column(
              children: [
                // Each section on its own layer: scrolling moves layers
                // instead of repainting the page.
                for (final (i, section) in [
                  _buildHeroSection,
                  _buildStorySection,
                  _buildFeaturesSection,
                  _buildFinalSection,
                ].indexed)
                  KeyedSubtree(
                    key: _sectionKeys[i],
                    child: RepaintBoundary(child: section()),
                  ),
                const RepaintBoundary(child: LandingFooter()),
              ],
            ),
          ),

          // 3. Floating Navigation (Hyround Style)
          // Its targets overhang the pill by 8 above and below: the pill
          // stays 40 from the bottom.
          Positioned(
            left: 0,
            right: 0,
            bottom: 32,
            child: Center(
              child: RepaintBoundary(
                child: ValueListenableBuilder<int>(
                  valueListenable: _section,
                  builder: (context, section, _) => _buildStickyNav(section),
                ),
              ),
            ),
          ),

          // 4. Top Navigation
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

  Widget _buildHeroSection() {
    final isMobile = AppTheme.isMobile(context);

    return SizedBox(
      height: MediaQuery.sizeOf(context).height,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Big Logo
              Container(
                padding: EdgeInsets.all(isMobile ? 20 : 30),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.1),
                  border: Border.all(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: isMobile ? 120 : 180,
                  height: isMobile ? 120 : 180,
                  excludeFromSemantics: true,
                ),
              ).animate().scale(duration: 1.seconds, curve: Curves.easeOutBack),

              const SizedBox(height: 40),

              // Morphing Text: one line, shrunk to fit a narrow screen
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'FINDMYSTUFF AI',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    // Hyround uses similiar clean sans
                    fontSize: isMobile ? 40 : 64,
                    fontWeight: FontWeight.w900,
                    letterSpacing: isMobile ? 2 : 4,
                    color: AppTheme.darkColor,
                  ),
                ),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 20),

              Text(
                'A SMARTER WAY TO RECOVER LOST ITEMS',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: isMobile ? 14 : 18,
                  letterSpacing: 2,
                  color: AppTheme.textSecondary,
                ),
              ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 60),

              // Pulsing "Enter" Button, on its own layer, and only while
              // the hero is on screen.
              RepaintBoundary(
                child: ValueListenableBuilder<int>(
                  valueListenable: _section,
                  builder: (context, section, child) =>
                      TickerMode(enabled: section == 0, child: child!),
                  child:
                      InkWell(
                            onTap: () => _scrollToSection(1),
                            borderRadius: BorderRadius.circular(50),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 15,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(50),
                                border: Border.all(
                                  color: AppTheme.primaryColor,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryColor.withValues(
                                      alpha: 0.2,
                                    ),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Text(
                                'DISCOVER',
                                style: TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                          )
                          .animate(
                            onPlay: (controller) =>
                                controller.repeat(reverse: true),
                          )
                          .scaleXY(begin: 1, end: 1.05, duration: 1.seconds),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStorySection() {
    final isMobile = AppTheme.isMobile(context);

    // Content Widget
    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: isMobile
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          'INTELLIGENT\nMATCHING',
          textAlign: isMobile ? TextAlign.center : TextAlign.start,
          style: GoogleFonts.montserrat(
            fontSize: isMobile ? 36 : 48,
            fontWeight: FontWeight.bold,
            height: 1.1,
            color: AppTheme.darkColor,
          ),
        ),

        const SizedBox(height: 30),

        Text(
          'Our advanced AI analyzes patterns, connecting lost items with their owners instantly. Like a neural network, every data point finds its connection.',
          textAlign: isMobile ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontSize: isMobile ? 16 : 20,
            height: 1.6,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );

    return Container(
      height: MediaQuery.sizeOf(context).height,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 40),
      child: Center(
        child: isMobile
            ? content // Full width on mobile
            : Row(
                children: [
                  Expanded(child: content),
                  const Expanded(child: SizedBox()), // Space for particles
                ],
              ),
      ),
    );
  }

  Widget _buildFeaturesSection() {
    // At least a screen tall, and taller when the cards need it: a fixed
    // height made the grid scroll inside the page on phones.
    return Container(
      constraints: BoxConstraints(minHeight: MediaQuery.sizeOf(context).height),
      alignment: Alignment.center,
      padding: AppTheme.getResponsivePadding(context).add(
        const EdgeInsets.symmetric(vertical: 100),
      ),
      child: Center(
        child: GridView.count(
          shrinkWrap: true,
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: AppTheme.getResponsiveGridCount(context),
          crossAxisSpacing: 30,
          mainAxisSpacing: 30,
          children: [
            _buildGlassCard(
              'AI Vision',
              'Desk staff photograph what is handed in, and our Gemini-powered vision system reads the details that tell it apart.',
              Icons.remove_red_eye_outlined,
            ),
            _buildGlassCard(
              'New-Match Flags',
              'Your report is flagged when any desk logs something that could be yours.',
              Icons.notifications_active_outlined,
            ),
            _buildGlassCard(
              'Secure Return',
              'Prove it is yours with a few questions, then collect it from the desk that holds it.',
              Icons.verified_user_outlined,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassCard(String title, String desc, IconData icon) {
    return SurfaceCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: AppTheme.accentColor),
          const SizedBox(height: AppTheme.spaceLG),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            desc,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinalSection() {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'READY TO START?',
              style: GoogleFonts.montserrat(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkColor,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => context.go('/dashboard'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 50,
                  vertical: 25,
                ),
                backgroundColor: AppTheme.primaryColor,
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              child: const Text(
                'LAUNCH APP',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStickyNav(int section) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // The pill, 32 high; each dot's 48-point target overhangs it.
        Positioned.fill(
          top: 8,
          bottom: 8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
        ),
        // Its own material, so a dot's focus and hover show over the pill.
        Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _sectionKeys.length; i++)
                  _SectionDot(
                    index: i,
                    count: _sectionKeys.length,
                    active: section == i,
                    onTap: () => _scrollToSection(i),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One dot of the section nav, in a 48-point target that a keyboard can
/// focus and a screen reader names.
class _SectionDot extends StatelessWidget {
  const _SectionDot({
    required this.index,
    required this.count,
    required this.active,
    required this.onTap,
  });

  final int index;
  final int count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    selected: active,
    label: 'Go to section ${index + 1} of $count',
    child: InkResponse(
      onTap: onTap,
      radius: 16,
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: active ? 24 : 12,
            height: 12,
            decoration: BoxDecoration(
              color: active ? AppTheme.primaryColor : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
      ),
    ),
  );
}
