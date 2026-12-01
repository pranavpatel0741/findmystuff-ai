import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';

/// Responsive navigation bar for the landing pages
class LandingNavigationBar extends StatefulWidget {
  const LandingNavigationBar({super.key});

  @override
  State<LandingNavigationBar> createState() => _LandingNavigationBarState();
}

class _LandingNavigationBarState extends State<LandingNavigationBar> {
  @override
  Widget build(BuildContext context) {
    // Use mobile menu for Tablet and Mobile (overflow protection)
    final showMobileMenu = !AppTheme.isDesktop(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: AppTheme.getResponsivePadding(context),
          child: SizedBox(
            height: 70,
            child: Row(
              children: [
                // Logo
                _buildLogo(context),
                const Spacer(),

                // Desktop Navigation (Hide on Tablet/Mobile)
                if (!showMobileMenu) ...[
                  _buildDesktopNavigation(context),
                  const SizedBox(width: AppTheme.spaceLG),
                  _buildCTAButton(context),
                ],

                // Mobile/Tablet Menu Button
                if (showMobileMenu)
                  IconButton(
                    tooltip: 'Open menu',
                    icon: const Icon(Icons.menu),
                    onPressed: () {
                      Scaffold.of(context).openDrawer();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo(BuildContext context) {
    return InkWell(
      onTap: () => context.go('/'),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
            child: Image.asset(
              'assets/images/logo.png',
              width: 50,
              height: 50,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: AppTheme.spaceSM),
          Text(
            'FindMyStuff AI',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              // Increased font size
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopNavigation(BuildContext context) {
    return Row(
      children: [
        _buildNavLink(context, 'Home', '/'),
        const SizedBox(width: AppTheme.spaceLG),
        _buildNavLink(context, 'About', '/about'),
        const SizedBox(width: AppTheme.spaceLG),
        _buildNavLink(context, 'Features', '/features'),
        const SizedBox(width: AppTheme.spaceLG),
        _buildNavLink(context, 'How It Works', '/how-it-works'),
        const SizedBox(width: AppTheme.spaceLG),
        _buildNavLink(context, 'How the AI Works', '/how-the-ai-works'),
        const SizedBox(width: AppTheme.spaceLG),
        _buildNavLink(context, 'Desks', '/desks'),
        const SizedBox(width: AppTheme.spaceLG),
      ],
    );
  }

  Widget _buildNavLink(BuildContext context, String label, String route) {
    final isActive = GoRouterState.of(context).matchedLocation == route;

    return InkWell(
      onTap: () {
        context.go(route);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceSM,
          vertical: AppTheme.spaceXS,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: isActive ? AppTheme.primaryColor : AppTheme.textSecondary,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildCTAButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () => context.go('/dashboard'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceLG,
          vertical: AppTheme.spaceMD,
        ),
      ),
      child: const Text('Get Started'),
    );
  }
}

/// Mobile navigation drawer
class MobileNavigationDrawer extends StatelessWidget {
  const MobileNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppTheme.spaceLG),
            Padding(
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 60,
                      height: 60,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceMD),
                  Text(
                    'FindMyStuff AI',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            _buildDrawerItem(context, 'Home', '/', Icons.home_outlined),
            _buildDrawerItem(context, 'About', '/about', Icons.info_outline),
            _buildDrawerItem(
              context,
              'Features',
              '/features',
              Icons.star_outline,
            ),
            _buildDrawerItem(
              context,
              'How It Works',
              '/how-it-works',
              Icons.help_outline,
            ),
            _buildDrawerItem(
              context,
              'How the AI Works',
              '/how-the-ai-works',
              Icons.auto_awesome_outlined,
            ),
            _buildDrawerItem(
              context,
              'Desks',
              '/desks',
              Icons.storefront_outlined,
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              child: ElevatedButton(
                onPressed: () => context.go('/dashboard'),
                child: const Text('Get Started'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context,
    String label,
    String route,
    IconData icon,
  ) {
    final isActive = GoRouterState.of(context).matchedLocation == route;

    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? AppTheme.primaryColor : AppTheme.textSecondary,
      ),
      title: Text(
        label,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: isActive ? AppTheme.primaryColor : AppTheme.textPrimary,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      onTap: () {
        context.go(route);
        Navigator.pop(context);
      },
    );
  }
}
