import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../widgets/photo_gallery.dart';

/// Item Detail Page - shows full details of a lost/found item
class ItemDetailPage extends StatefulWidget {
  final int itemId;

  const ItemDetailPage({
    super.key,
    required this.itemId,
  });

  @override
  State<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends State<ItemDetailPage> {
  bool _isLoading = true;
  Map<String, dynamic>? _itemData;

  @override
  void initState() {
    super.initState();
    _loadItemDetails();
  }

  Future<void> _loadItemDetails() async {
    setState(() => _isLoading = true);

    // Mock data - backend will load real data
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _itemData = {
        'id': widget.itemId,
        'title': 'Lost iPhone 13 Pro',
        'category': 'Electronics',
        'description':
            'Black iPhone 13 Pro with a cracked screen protector. Has a blue case with a cat sticker on the back. Last seen in the library on the 2nd floor near the study area.',
        'location': 'Library - 2nd Floor Study Area',
        'date': '2025-12-20',
        'photoUrls': [], // Will have real URLs from backend
        'status': 'active',
        'type': 'lost',
        'contactInfo': 'Contact via app messaging',
      };
      _isLoading = false;
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'claimed':
        return Colors.orange;
      case 'matched':
        return AppTheme.accentColor;
      case 'closed':
        return Colors.grey;
      default:
        return AppTheme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Item Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: AppTheme.getResponsivePadding(context).copyWith(
                top: AppTheme.spaceXL,
                bottom: AppTheme.space2XL,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Status Badge
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                _itemData!['status'],
                              ).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _getStatusColor(_itemData!['status']),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              _itemData!['status'].toString().toUpperCase(),
                              style: TextStyle(
                                color: _getStatusColor(_itemData!['status']),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _itemData!['type'] == 'lost'
                                  ? Colors.red.withOpacity(0.1)
                                  : Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _itemData!['type'] == 'lost'
                                      ? Icons.search
                                      : Icons.check_circle_outline,
                                  size: 16,
                                  color: _itemData!['type'] == 'lost'
                                      ? Colors.red
                                      : Colors.green,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _itemData!['type'] == 'lost'
                                      ? 'LOST'
                                      : 'FOUND',
                                  style: TextStyle(
                                    color: _itemData!['type'] == 'lost'
                                        ? Colors.red
                                        : Colors.green,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceLG),

                      // Title
                      Text(
                        _itemData!['title'],
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: AppTheme.spaceXL),

                      // Photos
                      if (_itemData!['photoUrls'] != null &&
                          (_itemData!['photoUrls'] as List).isNotEmpty)
                        Column(
                          children: [
                            PhotoGallery(
                              photoUrls: List<String>.from(
                                _itemData!['photoUrls'],
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXL),
                          ],
                        )
                      else
                        Column(
                          children: [
                            Container(
                              height: 200,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusMD,
                                ),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.image_outlined,
                                      size: 64,
                                      color: Colors.grey.shade400,
                                    ),
                                    const SizedBox(height: AppTheme.spaceSM),
                                    Text(
                                      'No photos available',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXL),
                          ],
                        ),

                      // Details Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.spaceLG),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildDetailRow(
                                Icons.category_outlined,
                                'Category',
                                _itemData!['category'],
                              ),
                              const Divider(height: AppTheme.spaceLG * 2),
                              _buildDetailRow(
                                Icons.location_on_outlined,
                                'Location',
                                _itemData!['location'],
                              ),
                              const Divider(height: AppTheme.spaceLG * 2),
                              _buildDetailRow(
                                Icons.calendar_today_outlined,
                                'Date',
                                _itemData!['date'],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceXL),

                      // Description
                      Text(
                        'Description',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceMD),
                      Text(
                        _itemData!['description'],
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: AppTheme.space2XL),

                      // Action Button
                      if (_itemData!['status'] == 'active')
                        ElevatedButton.icon(
                          onPressed: () {
                            // Show claim dialog or navigate to claim page
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Claim This Item'),
                                content: const Text(
                                  'Do you want to claim this item? You\'ll need to provide proof of ownership.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      // Navigate to claim form
                                    },
                                    child: const Text('Continue'),
                                  ),
                                ],
                              ),
                            );
                          },
                          icon: const Icon(Icons.how_to_reg),
                          label: Text(
                            _itemData!['type'] == 'lost'
                                ? 'I Found This!'
                                : 'This is Mine!',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppTheme.spaceLG,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 24, color: AppTheme.primaryColor),
        const SizedBox(width: AppTheme.spaceMD),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
