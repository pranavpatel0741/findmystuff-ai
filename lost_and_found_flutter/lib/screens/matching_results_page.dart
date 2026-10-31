import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import 'dart:convert';

/// Matching Results Page - Shows potential matches after reporting an item
class MatchingResultsPage extends StatelessWidget {
  final Map<String, dynamic> reportedItem;
  final Map<String, dynamic> analysis;
  final List<Map<String, dynamic>> matchingSuggestions;

  const MatchingResultsPage({
    super.key,
    required this.reportedItem,
    required this.analysis,
    required this.matchingSuggestions,
  });

  @override
  Widget build(BuildContext context) {
    final itemType = reportedItem['type'] ?? 'item';
    final oppType = itemType == 'found' ? 'LOST' : 'FOUND';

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
            const Text('Matching Results'),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/dashboard'),
        ),
      ),
      body: SingleChildScrollView(
        padding: AppTheme.getResponsivePadding(context).copyWith(
          top: AppTheme.spaceXL,
          bottom: AppTheme.space2XL,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Success Header
                _buildSuccessHeader(context, itemType, oppType),
                const SizedBox(height: AppTheme.space2XL),

                // Matching Suggestions
                if (matchingSuggestions.isNotEmpty)
                  _buildMatchingSection(context, oppType)
                else
                  _buildNoMatchesSection(context, oppType),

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

  Widget _buildSuccessHeader(
    BuildContext context,
    String itemType,
    String oppType,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      decoration: BoxDecoration(
        color: AppTheme.accentColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.accentColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.check_circle,
            color: AppTheme.accentColor,
            size: 64,
          ),
          const SizedBox(height: AppTheme.spaceMD),
          Text(
            '${itemType.toUpperCase()} Item Reported Successfully!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.accentColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            'We analyzed your photo using AI and ${matchingSuggestions.isNotEmpty ? "found potential matches" : "are searching for matches"}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMatchingSection(BuildContext context, String oppType) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome, color: AppTheme.primaryColor),
            const SizedBox(width: AppTheme.spaceSM),
            Text(
              'We found ${matchingSuggestions.length} potential $oppType ${matchingSuggestions.length == 1 ? "match" : "matches"}:',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMD),
        Text(
          'These items match your description. Click to compare details.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: AppTheme.spaceLG),

        // Match Cards
        ...matchingSuggestions.asMap().entries.map((entry) {
          final index = entry.key;
          final suggestion = entry.value;
          return Padding(
            padding: EdgeInsets.only(
              bottom: index < matchingSuggestions.length - 1
                  ? AppTheme.spaceMD
                  : 0,
            ),
            child: _buildMatchCard(context, suggestion, index + 1),
          );
        }).toList(),
      ],
    );
  }

  /// Other users' reports arrive as summaries (type, category, status,
  /// date). No match score is shown: scores would let someone read sealed
  /// details off the ranking one guess at a time.
  Widget _buildMatchCard(
    BuildContext context,
    Map<String, dynamic> item,
    int rank,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
      ),
      child: InkWell(
        onTap: () {
          // Navigate to comparison page
          context.push(
            '/compare',
            extra: {
              'myItem': reportedItem,
              'theirItem': item,
              'myAnalysis': analysis,
            },
          );
        },
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceMD),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo
              _buildItemPhoto(item),
              const SizedBox(width: AppTheme.spaceMD),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['category'] ?? 'Unknown Item',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    _buildDetailRow(
                      Icons.label_outline,
                      item['type'] == 'found' ? 'Found item' : 'Lost item',
                    ),
                    const SizedBox(height: AppTheme.spaceXS),
                    _buildDetailRow(
                      Icons.calendar_today_outlined,
                      _formatDate(item['dateLostFound']),
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    Row(
                      children: [
                        const Icon(
                          Icons.compare_arrows,
                          size: 16,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(width: AppTheme.spaceXS),
                        Text(
                          'Tap to compare details',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: AppTheme.primaryColor,
                        ),
                      ],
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

  /// Another user's report shows its server-blurred image (imageUrl); your
  /// own report shows the photos you just took.
  Widget _buildItemPhoto(Map<String, dynamic> item) {
    final blurredUrl = item['imageUrl'] as String?;
    final imageUrls = item['imageUrls'] as List?;
    final hasImage =
        blurredUrl != null || (imageUrls != null && imageUrls.isNotEmpty);

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        border: Border.all(color: AppTheme.textLight.withOpacity(0.3)),
      ),
      child: hasImage
          ? ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              child: blurredUrl != null
                  ? Image.network(blurredUrl, fit: BoxFit.cover)
                  : Image.memory(
                      base64Decode(imageUrls!.first.split(',').last),
                      fit: BoxFit.cover,
                    ),
            )
          : const Icon(
              Icons.image_outlined,
              size: 40,
              color: AppTheme.textSecondary,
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

  Widget _buildNoMatchesSection(BuildContext context, String oppType) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceXL),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.textLight.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: AppTheme.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          Text(
            'No $oppType matches found yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            'Don\'t worry! We\'ll keep searching as new items are reported.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spaceLG),
          ElevatedButton.icon(
            onPressed: () {
              // Navigate to search
              // context.go('/search');
            },
            icon: const Icon(Icons.search),
            label: const Text('Search Manually'),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => context.go('/dashboard'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceLG),
            ),
            child: const Text('Back to Dashboard'),
          ),
        ),
        const SizedBox(width: AppTheme.spaceMD),
        Expanded(
          child: ElevatedButton(
            onPressed: () => context.go('/my-reports'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceLG),
            ),
            child: const Text('View My Reports'),
          ),
        ),
      ],
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Unknown date';
    try {
      final dt = date is DateTime ? date : DateTime.parse(date.toString());
      final now = DateTime.now();
      final diff = now.difference(dt);

      if (diff.inDays == 0) return 'Today';
      if (diff.inDays == 1) return 'Yesterday';
      if (diff.inDays < 7) return '${diff.inDays} days ago';
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (e) {
      return 'Unknown date';
    }
  }
}
