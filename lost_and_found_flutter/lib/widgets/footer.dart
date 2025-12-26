import 'package:flutter/material.dart';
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
            color: Colors.white.withOpacity(0.1),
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
                else
                  _buildDesktopLayout(context),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              child: const Icon(
                Icons.search,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: AppTheme.spaceSM),
            Text(
              'Lost & Found',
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
        _buildFooterLink(context, 'Home'),
        _buildFooterLink(context, 'About'),
        _buildFooterLink(context, 'Features'),
        _buildFooterLink(context, 'How It Works'),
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
          'San Francisco, CA',
        ),
      ],
    );
  }

  Widget _buildFooterLink(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceSM),
      child: InkWell(
        onTap: () {},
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
          '© ${DateTime.now().year} Lost & Found. All rights reserved.',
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
