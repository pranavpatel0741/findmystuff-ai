import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
        _buildAiLink(context, isMobile),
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
                'Describe It',
                'Sign in and describe what you lost: your own words, the details you remember (mark the ones you\'re not sure of), and a photo of one like it if you have one.',
                Icons.description,
                AppTheme.primaryColor,
              ),
              const SizedBox(height: AppTheme.spaceLG),
              _buildStep(
                context,
                isMobile,
                2,
                'Search Every Desk',
                'One search covers every lost-and-found desk on campus. You see blurred photos of items that could be yours and which desk holds each, and your report is flagged when something new comes in that could match.',
                Icons.search,
                AppTheme.secondaryColor,
              ),
              const SizedBox(height: AppTheme.spaceLG),
              _buildStep(
                context,
                isMobile,
                3,
                'Claim and Collect',
                'Tap "This is mine" and answer a few questions only the owner could. Staff at the desk check your claim, and once it\'s approved you collect the item from that desk.',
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
                'Take It to a Desk',
                'Bring it to any lost-and-found desk on campus, such as a building\'s front desk. No account or app needed.',
                Icons.storefront_outlined,
                AppTheme.primaryColor,
              ),
              const SizedBox(height: AppTheme.spaceLG),
              _buildStep(
                context,
                isMobile,
                2,
                'Tell Staff What You Know',
                'Staff photograph it and note where you found it and anything you noticed. What you tell them stays private: it helps check who the real owner is.',
                Icons.record_voice_over_outlined,
                AppTheme.secondaryColor,
              ),
              const SizedBox(height: AppTheme.spaceLG),
              _buildStep(
                context,
                isMobile,
                3,
                'That\'s It',
                'The owner finds it by searching, proves it\'s theirs, and collects it from the desk. You never have to meet anyone.',
                Icons.check_circle_outline,
                AppTheme.accentColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAiLink(BuildContext context, bool isMobile) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppTheme.spaceMD,
        right: AppTheme.spaceMD,
        bottom: isMobile ? AppTheme.space3XL : AppTheme.space3XL * 1.5,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              Text(
                'What does the AI do, and what is it never allowed to do?',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spaceMD),
              ElevatedButton.icon(
                onPressed: () => context.go('/how-the-ai-works'),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const Text('How the AI works'),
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
