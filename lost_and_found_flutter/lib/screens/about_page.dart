import 'package:flutter/material.dart';
import 'dart:ui';
import '../config/theme.dart';
import '../widgets/footer.dart';
import '../widgets/landing_shell.dart';

/// About page
class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  @override
  Widget build(BuildContext context) {
    return LandingShell(
      childrenBuilder: (context, scrollController, isMobile) => [
        _buildHeroSection(context, isMobile),
        _buildMissionSection(context, isMobile),
        _buildStorySection(context, isMobile),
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
                'About FindMyStuff AI',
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
      color: Colors.transparent,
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
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    padding: const EdgeInsets.all(AppTheme.space2XL),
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
                    child: Text(
                      'We believe that losing something important shouldn\'t be a permanent loss. Our mission is to create a connected community where finding and returning lost items is simple, efficient, and rewarding. Through technology and community collaboration, we\'re making the world a little bit smaller and a lot more helpful.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.8,
                        color: AppTheme.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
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
                'We created FindMyStuff AI to bridge this gap. Lost-and-found desks across campus log what is handed in, and anyone who lost something searches every desk at once, proves it is theirs, and collects it from the desk that has it.',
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
