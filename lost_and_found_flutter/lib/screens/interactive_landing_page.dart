import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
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

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    // Update active dot based on scroll position
    final height = MediaQuery.of(context).size.height;
    final offset = _scrollController.offset;

    // Define section boundaries
    int section = 0;
    if (offset < height * 0.5) {
      section = 0; // Hero
    } else if (offset < height * 1.5) {
      section = 1; // Story
    } else if (offset < height * 2.5) {
      section = 2; // Features
    } else {
      section = 3; // Final
    }

    if (section != _currentSection && section < 4) {
      setState(() {
        _currentSection = section;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(int index) {
    final height = MediaQuery.of(context).size.height;
    double targetOffset;

    switch (index) {
      case 0:
        targetOffset = 0; // Hero section
        break;
      case 1:
        targetOffset = height; // Story section
        break;
      case 2:
        targetOffset = height * 2; // Features section
        break;
      case 3:
        targetOffset = height * 3; // Final section
        break;
      default:
        targetOffset = 0;
    }

    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      drawer: const MobileNavigationDrawer(),
      body: Stack(
        children: [
          // 1. Dynamic Background
          ParticleNetworkBackground(scrollController: _scrollController),

          // 2. Scrollable Content
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                _buildHeroSection(),
                _buildStorySection(),
                _buildFeaturesSection(),
                _buildFinalSection(),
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

              // Morphing Text
              Text(
                'AGENTGUARD',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  // Hyround uses similiar clean sans
                  fontSize: isMobile ? 40 : 64,
                  fontWeight: FontWeight.w900,
                  letterSpacing: isMobile ? 2 : 4,
                  color: AppTheme.darkColor,
                ),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 20),

              Text(
                'THE FUTURE OF LOST & FOUND',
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
              'Upload a photo and let our Gemini-powered vision system analyze and match items automatically.',
              Icons.remove_red_eye_outlined,
            ),
            _buildGlassCard(
              'Smart Alerts',
              'Get instant notifications when a potential match is found in your area.',
              Icons.notifications_active_outlined,
            ),
            _buildGlassCard(
              'Secure Return',
              'Verify ownership through our secure Q&A protocol before arranging a meetup.',
              Icons.verified_user_outlined,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassCard(String title, String desc, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 50, color: AppTheme.accentColor),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            desc,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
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
