import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../widgets/footer.dart';
import '../widgets/feature_card.dart';
import '../widgets/landing_shell.dart';

/// Features page
class FeaturesPage extends StatefulWidget {
  const FeaturesPage({super.key});

  @override
  State<FeaturesPage> createState() => _FeaturesPageState();
}

class _FeaturesPageState extends State<FeaturesPage> {
  @override
  Widget build(BuildContext context) {
    return LandingShell(
      childrenBuilder: (context, scrollController, isMobile) => [
        _buildHeroSection(context, isMobile),
        _buildFeaturesGrid(context, isMobile),
        const LandingFooter(),
      ],
    );
  }

  Widget _buildHeroSection(BuildContext context, bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppTheme.spaceMD : AppTheme.space3XL,
        vertical: isMobile ? AppTheme.space3XL : AppTheme.space3XL * 1.5,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: AppTheme.getMaxContentWidth(context),
          ),
          child: Column(
            children: [
              Text(
                'Powerful Features',
                style:
                    (isMobile
                            ? Theme.of(context).textTheme.displaySmall
                            : Theme.of(context).textTheme.displayMedium)
                        ?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spaceLG),
              Text(
                'Everything you need to find what\'s lost and return what\'s found',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.95),
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturesGrid(BuildContext context, bool isMobile) {
    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppTheme.spaceMD : AppTheme.space3XL,
        vertical: isMobile ? AppTheme.space3XL : AppTheme.space3XL * 1.5,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: AppTheme.getMaxContentWidth(context),
          ),
          child: isMobile
              ? Column(
                  children: _buildFeatureCards()
                      .expand(
                        (card) => [
                          card,
                          const SizedBox(height: AppTheme.spaceLG),
                        ],
                      )
                      .toList(),
                )
              : GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: AppTheme.spaceLG,
                  crossAxisSpacing: AppTheme.spaceLG,
                  childAspectRatio: 1.2,
                  children: _buildFeatureCards(),
                ),
        ),
      ),
    );
  }

  List<Widget> _buildFeatureCards() {
    return const [
      FeatureCard(
        icon: Icons.add_circle_outline,
        title: 'Quick Reporting',
        description:
            'Report a lost item in seconds: your own words, the details you remember, and a photo if you have one. One search covers every desk on campus.',
        iconColor: AppTheme.primaryColor,
      ),
      FeatureCard(
        icon: Icons.search,
        title: 'Smart Search',
        description:
            'Advanced search filters help you find exactly what you\'re looking for based on category, location, and date.',
        iconColor: AppTheme.secondaryColor,
      ),
      FeatureCard(
        icon: Icons.notifications_active,
        title: 'New-Match Flags',
        description:
            'When a desk logs something that could be yours, your report is flagged so you know to search again.',
        iconColor: AppTheme.accentColor,
      ),
      FeatureCard(
        icon: Icons.location_on,
        title: 'Location Tracking',
        description:
            'Pinpoint where items were lost or found with interactive maps and location-based matching.',
        iconColor: Color(0xFFEC4899),
      ),
      FeatureCard(
        icon: Icons.verified_user,
        title: 'Secure Platform',
        description:
            'What identifies an item stays with staff, and photos are blurred for everyone else. You never meet a stranger: items are collected from the desk.',
        iconColor: Color(0xFFF59E0B),
      ),
      FeatureCard(
        icon: Icons.people,
        title: 'Community Driven',
        description:
            'Join a growing community of helpful people dedicated to reuniting lost items with their owners.',
        iconColor: Color(0xFF06B6D4),
      ),
    ];
  }
}
