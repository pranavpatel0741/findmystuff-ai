import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../widgets/photo_capture_widget.dart';
import '../services/api_service.dart';
import 'package:image_picker/image_picker.dart';

/// Search Lost Items Page
class SearchLostItemsPage extends StatefulWidget {
  const SearchLostItemsPage({super.key});

  @override
  State<SearchLostItemsPage> createState() => _SearchLostItemsPageState();
}

class _SearchLostItemsPageState extends State<SearchLostItemsPage> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All Categories';
  String _selectedLocation = 'All Locations';
  List<XFile> _photos = [];

  final List<String> _categories = [
    'All Categories',
    'Electronics',
    'Wallet/Purse',
    'Keys',
    'Phone',
    'Jewelry',
    'Documents',
    'Bag/Backpack',
    'Clothing',
    'Pet',
    'Other',
  ];

  final List<String> _locations = [
    'All Locations',
    'Downtown',
    'University Campus',
    'Shopping Mall',
    'Public Transport',
    'Park',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    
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
            const Text('Search Lost Items'),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/app/dashboard'),
        ),
      ),
      body: Column(
        children: [
          // Search header
          Container(
            padding: AppTheme.getResponsivePadding(context).copyWith(
              top: AppTheme.spaceLG,
              bottom: AppTheme.spaceLG,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search for lost items...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                              });
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) => setState(() {}),
                ),
                const SizedBox(height: AppTheme.spaceMD),
                
                // Photo upload
                PhotoCaptureWidget(
                  maxPhotos: 1,
                  onPhotosChanged: (photos) {
                    setState(() => _photos = photos);
                  },
                ),
                const SizedBox(height: AppTheme.spaceMD),
                
                if (isMobile)
                  Column(
                    children: [
                      _buildCategoryDropdown(),
                      const SizedBox(height: AppTheme.spaceSM),
                      _buildLocationDropdown(),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(child: _buildCategoryDropdown()),
                      const SizedBox(width: AppTheme.spaceMD),
                      Expanded(child: _buildLocationDropdown()),
                    ],
                  ),
              ],
            ),
          ),
          
          // Results
          Expanded(
            child: _buildSearchResults(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedCategory,
      decoration: const InputDecoration(
        labelText: 'Category',
        prefixIcon: Icon(Icons.category_outlined),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMD,
          vertical: AppTheme.spaceSM,
        ),
      ),
      items: _categories.map((category) {
        return DropdownMenuItem(
          value: category,
          child: Text(category),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedCategory = value!;
        });
      },
    );
  }
  
  Widget _buildLocationDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedLocation,
      decoration: const InputDecoration(
        labelText: 'Location',
        prefixIcon: Icon(Icons.location_on_outlined),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMD,
          vertical: AppTheme.spaceSM,
        ),
      ),
      items: _locations.map((location) {
        return DropdownMenuItem(
          value: location,
          child: Text(location),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedLocation = value!;
        });
      },
    );
  }
  
  Widget _buildSearchResults() {
    return Center(
      child: Padding(
        padding: AppTheme.getResponsivePadding(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: AppTheme.spaceLG),
            Text(
              'No items found',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            Text(
              'Try adjusting your search filters',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textLight,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}