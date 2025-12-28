import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import 'dart:convert';

/// Item Comparison Page - Side-by-side comparison of two items
class ItemComparisonPage extends StatelessWidget {
  final Map<String, dynamic> myItem;
  final Map<String, dynamic> theirItem;
  final Map<String, dynamic> myAnalysis;

  const ItemComparisonPage({
    super.key,
    required this.myItem,
    required this.theirItem,
    required this.myAnalysis,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= AppTheme.breakpointTablet;
    final myType = myItem['type'] ?? 'item';
    final theirType = theirItem['type'] ?? 'item';
    
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              child: Image.asset(
                'assets/images/logo.png',
                width: 30,
                height: 30,
              ),
            ),
            const SizedBox(width: AppTheme.spaceSM),
            const Text('Item Comparison'),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: AppTheme.getResponsivePadding(context).copyWith(
          top: AppTheme.spaceXL,
          bottom: AppTheme.space2XL,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Match Score Header
                _buildMatchScoreHeader(context),
                const SizedBox(height: AppTheme.spaceXL),
                
                // Side-by-side comparison
                isDesktop
                    ? _buildDesktopComparison(context)
                    : _buildMobileComparison(context),
                
                const SizedBox(height: AppTheme.space2XL),
                
                // Action Buttons
                _buildActionButtons(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMatchScoreHeader(BuildContext context) {
    // Calculate match score (mock - in real impl use vector similarity)
    final matchScore = 92;
    final stars = matchScore >= 90 ? 5 : matchScore >= 75 ? 4 : 3;
    
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.accentColor.withOpacity(0.1),
            AppTheme.primaryColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.accentColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              stars,
              (index) => const Icon(Icons.star, color: AppTheme.accentColor, size: 32),
            ),
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            '$matchScore% Match Confidence',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.accentColor,
            ),
          ),
          const SizedBox(height: AppTheme.spaceXS),
          Text(
            'AI-powered semantic matching analyzed both items',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopComparison(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildItemCard(context, myItem, myAnalysis, isMyItem: true)),
        const SizedBox(width: AppTheme.spaceLG),
        Container(
          width: 60,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceSM),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.compare_arrows,
                  color: AppTheme.primaryColor,
                  size: 32,
                ),
              ),
              const SizedBox(height: AppTheme.spaceSM),
              Text(
                'VS',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppTheme.spaceLG),
        Expanded(child: _buildItemCard(context, theirItem, null, isMyItem: false)),
      ],
    );
  }

  Widget _buildMobileComparison(BuildContext context) {
    return Column(
      children: [
        _buildItemCard(context, myItem, myAnalysis, isMyItem: true),
        const SizedBox(height: AppTheme.spaceMD),
        Container(
          padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceSM),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.compare_arrows, color: AppTheme.primaryColor),
              const SizedBox(width: AppTheme.spaceXS),
              Text(
                'VS',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spaceMD),
        _buildItemCard(context, theirItem, null, isMyItem: false),
      ],
    );
  }

  Widget _buildItemCard(BuildContext context, Map<String, dynamic> item, Map<String, dynamic>? analysis, {required bool isMyItem}) {
    final itemType = item['type'] ?? 'item';
    final typeLabel = itemType == 'found' ? 'FOUND' : 'LOST';
    final typeColor = itemType == 'found' ? AppTheme.accentColor : AppTheme.errorColor;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        side: isMyItem 
            ? const BorderSide(color: AppTheme.primaryColor, width: 2)
            : BorderSide(color: AppTheme.textLight.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceSM,
                    vertical: AppTheme.spaceXS,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    border: Border.all(color: typeColor),
                  ),
                  child: Text(
                    typeLabel,
                    style: TextStyle(
                      color: typeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spaceSM),
                if (isMyItem)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceSM,
                      vertical: AppTheme.spaceXS,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    ),
                    child: const Text(
                      'YOUR ITEM',
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMD),
            
            // Photo
            _buildItemPhoto(item),
            const SizedBox(height: AppTheme.spaceMD),
            
            // Details
            Text(
              item['title'] ?? 'Unknown Item',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            
            _buildDetailRow(Icons.location_on_outlined, item['location'] ?? 'Unknown'),
            const SizedBox(height: AppTheme.spaceXS),
            _buildDetailRow(Icons.calendar_today_outlined, _formatDate(item['dateLostFound'])),
            const SizedBox(height: AppTheme.spaceMD),
            
            Text(
              item['description'] ?? 'No description',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            
            // Vision Analysis (if available)
            if (analysis != null) ...[
              const SizedBox(height: AppTheme.spaceLG),
              const Divider(),
              const SizedBox(height: AppTheme.spaceMD),
              Row(
                children: [
                  const Icon(Icons.auto_awesome, size: 20, color: AppTheme.primaryColor),
                  const SizedBox(width: AppTheme.spaceXS),
                  Text(
                    'AI Analysis',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceSM),
              _buildAnalysisRow('Type', analysis['itemType'] ?? 'Unknown'),
              _buildAnalysisRow('Brand', analysis['brand'] ?? 'Unknown'),
              _buildAnalysisRow('Color', analysis['color'] ?? 'Unknown'),
              _buildAnalysisRow('Material', analysis['material'] ?? 'Unknown'),
              
              if (analysis['uniqueFeatures'] != null && (analysis['uniqueFeatures'] as List).isNotEmpty) ...[
                const SizedBox(height: AppTheme.spaceSM),
                Text(
                  'Unique Features:',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceXS),
                ...(analysis['uniqueFeatures'] as List).map((feature) => 
                  Padding(
                    padding: const EdgeInsets.only(left: AppTheme.spaceSM, top: AppTheme.spaceXS),
                    child: Text('• $feature', style: Theme.of(context).textTheme.bodySmall),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildItemPhoto(Map<String, dynamic> item) {
    final imageUrls = item['imageUrls'] as List?;
    final hasImage = imageUrls != null && imageUrls.isNotEmpty;
    
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        border: Border.all(color: AppTheme.textLight.withOpacity(0.3)),
      ),
      child: hasImage
          ? ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              child: Image.memory(
                base64Decode(imageUrls.first.split(',').last),
                fit: BoxFit.cover,
              ),
            )
          : const Center(
              child: Icon(Icons.image_outlined, size: 64, color: AppTheme.textSecondary),
            ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.textSecondary),
        const SizedBox(width: AppTheme.spaceXS),
        Text(
          text,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalysisRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: AppTheme.spaceXS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Is this a match?',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spaceMD),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.close),
                    label: const Text('Not a Match'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceLG),
                      foregroundColor: AppTheme.errorColor,
                      side: const BorderSide(color: AppTheme.errorColor),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMD),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Navigate to claim flow (to be implemented)
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Claim feature coming soon!'),
                          backgroundColor: AppTheme.accentColor,
                        ),
                      );
                    },
                    icon: const Icon(Icons.check_circle),
                    label: const Text('This is a Match!'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceLG),
                      backgroundColor: AppTheme.accentColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Unknown date';
    try {
      final dt = date is DateTime ? date : DateTime.parse(date.toString());
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (e) {
      return 'Unknown date';
    }
  }
}
