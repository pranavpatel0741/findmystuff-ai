import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../widgets/navigation_bar.dart';
import '../widgets/footer.dart';

/// About page
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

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
                  _buildMissionSection(context, isMobile),
                  _buildStorySection(context, isMobile),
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
                'About Lost & Found',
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
                'Helping communities reunite people with their belongings',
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

  Widget _buildMissionSection(BuildContext context, bool isMobile) {
    return Container(
      color: AppTheme.backgroundColor,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppTheme.spaceMD : AppTheme.space3XL,
        vertical: isMobile ? AppTheme.space3XL : AppTheme.space3XL * 1.5,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              Text(
                'Our Mission',
                style:
                    (isMobile
                            ? Theme.of(context).textTheme.headlineMedium
                            : Theme.of(context).textTheme.displaySmall)
                        ?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spaceXL),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.space2XL),
                  child: Text(
                    'We believe that losing something important shouldn\'t be a permanent loss. Our mission is to create a connected community where finding and returning lost items is simple, efficient, and rewarding. Through technology and community collaboration, we\'re making the world a little bit smaller and a lot more helpful.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      height: 1.8,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStorySection(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppTheme.spaceMD : AppTheme.space3XL,
        vertical: isMobile ? AppTheme.space3XL : AppTheme.space3XL * 1.5,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Our Story',
                style:
                    (isMobile
                            ? Theme.of(context).textTheme.headlineMedium
                            : Theme.of(context).textTheme.displaySmall)
                        ?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
              ),
              const SizedBox(height: AppTheme.spaceXL),
              _buildStoryItem(
                context,
                'The Problem',
                'Every day, countless items are lost and found around the world. Traditional lost and found systems are often inefficient, relying on manual processes and disconnected locations.',
              ),
              const SizedBox(height: AppTheme.spaceLG),
              _buildStoryItem(
                context,
                'The Solution',
                'We created Lost & Found to bridge this gap. Our platform leverages modern technology to connect people who have lost items with those who have found them, creating a seamless experience for everyone involved.',
              ),
              const SizedBox(height: AppTheme.spaceLG),
              _buildStoryItem(
                context,
                'The Future',
                'We\'re continuously improving our platform to make it even easier to report, search, and match lost items. Our vision is to create a global network where no item stays lost for long.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStoryItem(
    BuildContext context,
    String title,
    String description,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: AppTheme.spaceSM),
        Text(
          description,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            height: 1.7,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
