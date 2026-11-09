import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../config/theme.dart';
import '../widgets/particle_network_bg.dart';
import '../widgets/navigation_bar.dart';
import '../widgets/footer.dart';

class InteractiveLandingPage extends StatefulWidget {
  const InteractiveLandingPage({super.key});

  @override
  State<InteractiveLandingPage> createState() => _InteractiveLandingPageState();
}

class _InteractiveLandingPageState extends State<InteractiveLandingPage> {
  final ScrollController _scrollController = ScrollController();
  int _currentSection = 0;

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

    final viewportHeight = MediaQuery.of(context).size.height;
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

    if (nextSection != _currentSection) {
      setState(() {
        _currentSection = nextSection;
      });
    }
  }

  @override
  void dispose() {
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
    final height = MediaQuery.of(context).size.height;
    _scrollController.animateTo(
      height * index,
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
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
                KeyedSubtree(key: _sectionKeys[0], child: _buildHeroSection()),
                KeyedSubtree(key: _sectionKeys[1], child: _buildStorySection()),
                KeyedSubtree(
                  key: _sectionKeys[2],
                  child: _buildFeaturesSection(),
                ),
                KeyedSubtree(
                  key: _sectionKeys[3],
                  child: _buildFinalSection(),
                ),
                const LandingFooter(),
              ],
            ),
          ),

          // 3. Floating Navigation (Hyround Style)
          Positioned(
            left: 0,
            right: 0,
            bottom: 40,
            child: Center(
              child: _buildStickyNav(),
            ),
          ),

          // 4. Top Navigation
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LandingNavigationBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection() {
    final isMobile = AppTheme.isMobile(context);

    return SizedBox(
      height: MediaQuery.of(context).size.height,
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
                  color: Colors.white.withOpacity(0.1),
                  border: Border.all(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: isMobile ? 120 : 180,
                  height: isMobile ? 120 : 180,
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

              // Pulsing "Enter" Button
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
                            color: AppTheme.primaryColor.withOpacity(0.2),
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
                    onPlay: (controller) => controller.repeat(reverse: true),
                  )
                  .scaleXY(begin: 1, end: 1.05, duration: 1.seconds),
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
        ).animate().fadeIn().slideX(begin: -0.2),

        const SizedBox(height: 30),

        Text(
          'Our advanced AI analyzes patterns, connecting lost items with their owners instantly. Like a neural network, every data point finds its connection.',
          textAlign: isMobile ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontSize: isMobile ? 16 : 20,
            height: 1.6,
            color: AppTheme.textSecondary,
          ),
        ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2),
      ],
    );

    return Container(
      height: MediaQuery.of(context).size.height,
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
    return Container(
      height: MediaQuery.of(context).size.height,
      padding: AppTheme.getResponsivePadding(context),
      child: Center(
        child: GridView.count(
          shrinkWrap: true,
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.spaceXL),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.72),
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            border: Border.all(
              color: AppTheme.textLight.withOpacity(0.25),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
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
        ),
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildFinalSection() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.8,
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
            ).animate().scale(delay: 500.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildStickyNav() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(4, (index) {
          final isActive = _currentSection == index;
          return GestureDetector(
            onTap: () => _scrollToSection(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 8),
              width: isActive ? 24 : 12,
              height: 12,
              decoration: BoxDecoration(
                color: isActive ? AppTheme.primaryColor : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          );
        }),
      ),
    );
  }
}
