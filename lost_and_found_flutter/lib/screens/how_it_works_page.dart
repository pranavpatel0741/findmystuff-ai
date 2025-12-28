import 'dart:ui';

import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../widgets/footer.dart';
import '../widgets/landing_shell.dart';

/// How It Works page
class HowItWorksPage extends StatefulWidget {
  const HowItWorksPage({super.key});

  @override
  State<HowItWorksPage> createState() => _HowItWorksPageState();
}

class _HowItWorksPageState extends State<HowItWorksPage> {
  @override
  Widget build(BuildContext context) {
    return LandingShell(
      childrenBuilder: (context, scrollController, isMobile) => [
        _buildHeroSection(context, isMobile),
        _buildLostItemsFlow(context, isMobile),
        _buildFoundItemsFlow(context, isMobile),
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
                'How It Works',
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
                'Simple steps to recover lost items or help others',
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

  Widget _buildLostItemsFlow(BuildContext context, bool isMobile) {
    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppTheme.spaceMD : AppTheme.space3XL,
        vertical: isMobile ? AppTheme.space3XL : AppTheme.space3XL * 1.5,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              Text(
                'Lost Something?',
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
              _buildStep(
                context,
                isMobile,
                1,
                'Create a Report',
                'Sign up and create a detailed report of your lost item. Include descriptions, photos, and the location where you lost it.',
                Icons.description,
                AppTheme.primaryColor,
              ),
              const SizedBox(height: AppTheme.spaceLG),
              _buildStep(
                context,
                isMobile,
                2,
                'Get Matched',
                'Our system automatically searches for matching found items and sends you notifications when potential matches are found.',
                Icons.search,
                AppTheme.secondaryColor,
              ),
              const SizedBox(height: AppTheme.spaceLG),
              _buildStep(
                context,
                isMobile,
                3,
                'Recover Your Item',
                'Connect with the person who found your item, verify ownership, and arrange for a safe return.',
                Icons.check_circle,
                AppTheme.accentColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFoundItemsFlow(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppTheme.spaceMD : AppTheme.space3XL,
        vertical: isMobile ? AppTheme.space3XL : AppTheme.space3XL * 1.5,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              Text(
                'Found Something?',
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
              _buildStep(
                context,
                isMobile,
                1,
                'Post the Item',
                'Create a post with details about the item you found, including photos and the location where you found it.',
                Icons.add_photo_alternate,
                AppTheme.primaryColor,
              ),
              const SizedBox(height: AppTheme.spaceLG),
              _buildStep(
                context,
                isMobile,
                2,
                'Wait for Contact',
                'The item owner will be notified if their lost item matches your post. You\'ll be contacted when there\'s a match.',
                Icons.notifications_active,
                AppTheme.secondaryColor,
              ),
              const SizedBox(height: AppTheme.spaceLG),
              _buildStep(
                context,
                isMobile,
                3,
                'Return the Item',
                'Verify the owner\'s identity through our platform and arrange a safe meeting to return the item.',
                Icons.handshake,
                AppTheme.accentColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(
    BuildContext context,
    bool isMobile,
    int number,
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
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
          padding: const EdgeInsets.all(AppTheme.spaceXL),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step Number Circle
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Center(
                  child: Text(
                    '$number',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spaceLG),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, color: color, size: 24),
                        const SizedBox(width: AppTheme.spaceSM),
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
