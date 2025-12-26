import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../widgets/navigation_bar.dart';
import '../widgets/footer.dart';
import '../widgets/feature_card.dart';

/// Features page
class FeaturesPage extends StatelessWidget {
  const FeaturesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);

    return Scaffold(
      body: Column(
        children: [
          const LandingNavigationBar(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeroSection(context, isMobile),
                  _buildFeaturesGrid(context, isMobile),
                  const LandingFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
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
                  color: Colors.white.withOpacity(0.95),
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
      color: AppTheme.backgroundColor,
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
            'Report lost or found items in seconds with our intuitive form. Add photos, descriptions, and location details.',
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
        title: 'Real-time Alerts',
        description:
            'Get instant notifications when items matching your search criteria are reported in your area.',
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
            'Your data is protected with enterprise-grade security. Connect safely with item finders or owners.',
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
