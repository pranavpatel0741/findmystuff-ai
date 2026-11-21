import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';

/// Shared footer component for landing pages
class LandingFooter extends StatelessWidget {
  const LandingFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.textPrimary,
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? AppTheme.spaceMD : AppTheme.space3XL,
          vertical: AppTheme.space2XL,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: AppTheme.getMaxContentWidth(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isMobile)
                  _buildMobileLayout(context)
                else if (AppTheme.isDesktop(context))
                  _buildDesktopLayout(context)
                else
                  _buildTabletLayout(context),
                const SizedBox(height: AppTheme.spaceXL),
                const Divider(color: Colors.white24),
                const SizedBox(height: AppTheme.spaceLG),
                _buildBottomRow(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBrandSection(context),
        const SizedBox(height: AppTheme.spaceXL),
        _buildQuickLinks(context),
        const SizedBox(height: AppTheme.spaceXL),
        _buildContactInfo(context),
      ],
    );
  }

  /// The brand above, links and contact side by side: three columns are too
  /// narrow on a tablet for the email address.
  Widget _buildTabletLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBrandSection(context),
        const SizedBox(height: AppTheme.spaceXL),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildQuickLinks(context)),
            const SizedBox(width: AppTheme.space3XL),
            Expanded(child: _buildContactInfo(context)),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: _buildBrandSection(context),
        ),
        const SizedBox(width: AppTheme.space3XL),
        Expanded(
          child: _buildQuickLinks(context),
        ),
        const SizedBox(width: AppTheme.space3XL),
        Expanded(
          child: _buildContactInfo(context),
        ),
      ],
    );
  }

  Widget _buildBrandSection(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    final logoSize = isMobile ? 44.0 : 64.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: logoSize,
              height: logoSize,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: AppTheme.spaceSM),
            Text(
              'FindMyStuff AI',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMD),
        Text(
          'Never lose track of what matters. A community-driven platform to help you recover lost items and reunite found items with their owners.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickLinks(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Links',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: AppTheme.spaceMD),
        _buildFooterLink(context, 'Home', '/'),
        _buildFooterLink(context, 'About', '/about'),
        _buildFooterLink(context, 'Features', '/features'),
        _buildFooterLink(context, 'How It Works', '/how-it-works'),
        _buildFooterLink(context, 'How the AI Works', '/how-the-ai-works'),
      ],
    );
  }

  Widget _buildContactInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contact',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: AppTheme.spaceMD),
        _buildContactItem(
          context,
          Icons.email_outlined,
          'support@lostandfound.com',
        ),
        _buildContactItem(context, Icons.phone_outlined, '+1 (555) 123-4567'),
        _buildContactItem(
          context,
          Icons.location_on_outlined,
          'Boston, MA',
        ),
      ],
    );
  }

  Widget _buildFooterLink(BuildContext context, String label, String route) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceSM),
      child: InkWell(
        onTap: () => context.go(route),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white70,
          ),
        ),
      ),
    );
  }

  Widget _buildContactItem(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceSM),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.white70,
          ),
          const SizedBox(width: AppTheme.spaceSM),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomRow(BuildContext context) {
    return Column(
      children: [
        Text(
          '© ${DateTime.now().year} FindMyStuff AI. All rights reserved.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white60,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppTheme.spaceXS),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Built with ❤️ using ',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white60,
              ),
            ),
            InkWell(
              onTap: () {
                // Open Serverpod website
              },
              child: Text(
                'Serverpod',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.accentColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              ' and ',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white60,
              ),
            ),
            InkWell(
              onTap: () {
                // Open Flutter website
              },
              child: Text(
                'Flutter',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.accentColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
