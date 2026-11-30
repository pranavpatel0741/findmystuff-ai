import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import '../config/theme.dart';
import 'package:google_fonts/google_fonts.dart';

import '../main.dart';
import '../services/google_places_service.dart';
import '../widgets/page_bar.dart';
import '../widgets/smooth_scroll.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<UserProfile?> _profileFuture;
  late final GooglePlacesService _places;

  bool _isEditing = false;
  bool _isSaving = false;
  String? _saveError;

  bool _addressDetailsFilled = false;
  bool _prefillAddressAutocomplete = false;

  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _places = GooglePlacesService(client);
    _profileFuture = client.userProfile.getMyProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _countryCtrl.dispose();
    super.dispose();
  }

  void _reloadProfile() {
    setState(() {
      _profileFuture = client.userProfile.getMyProfile();
    });
  }

  void _startEditing(UserProfile profile) {
    setState(() {
      _isEditing = true;
      _saveError = null;
      _nameCtrl.text = profile.name;
      _addressCtrl.text = profile.fullAddress ?? '';
      _cityCtrl.text = profile.city;
      _stateCtrl.text = profile.state;
      _countryCtrl.text = profile.country;
      _addressDetailsFilled = true;
      _prefillAddressAutocomplete = true;
    });
  }

  void _cancelEditing() {
    setState(() {
      _isEditing = false;
      _isSaving = false;
      _saveError = null;
      _addressDetailsFilled = false;
      _prefillAddressAutocomplete = false;
    });
  }

  Future<void> _saveProfile() async {
    final name = _nameCtrl.text.trim();
    final fullAddress = _addressCtrl.text.trim();
    final city = _cityCtrl.text.trim();
    final state = _stateCtrl.text.trim();
    final country = _countryCtrl.text.trim();

    if (name.isEmpty || city.isEmpty || state.isEmpty || country.isEmpty) {
      setState(() {
        _saveError = 'Please fill name, city, state, and country.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    try {
      await client.userProfile.upsertMyProfile(
        name: name,
        fullAddress: fullAddress.isEmpty ? null : fullAddress,
        city: city,
        state: state,
        country: country,
      );
      if (!mounted) return;
      setState(() {
        _isEditing = false;
      });
      _reloadProfile();
    } catch (e) {
      debugPrint('Saving the profile failed: $e');
      if (mounted) {
        setState(() {
          _saveError = 'Couldn’t save your profile. Try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _initialsFromName(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\\s+'))
        .where((p) => p.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'U';

    final first = parts.first.characters.first;
    final second = parts.length > 1 ? parts[1].characters.first : '';
    return (first + second).toUpperCase();
  }

  String _addressLine(UserProfile profile) {
    final full = (profile.fullAddress ?? '').trim();
    if (full.isNotEmpty) return full;
    return '${profile.city}, ${profile.state}, ${profile.country}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PageBar(
        title: const Text('My profile'),
        actions: [
          if (_isEditing) ...[
            IconButton(
              tooltip: 'Cancel',
              onPressed: _isSaving ? null : _cancelEditing,
              icon: const Icon(Icons.close),
            ),
            IconButton(
              tooltip: 'Save',
              onPressed: _isSaving ? null : _saveProfile,
              icon: const Icon(Icons.check),
            ),
          ] else ...[
            IconButton(
              tooltip: 'Refresh',
              onPressed: _reloadProfile,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ],
      ),
      body: FutureBuilder<UserProfile?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spaceLG),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Failed to load profile.',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    Text(
                      'Check your connection and try again.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceLG),
                    ElevatedButton(
                      onPressed: _reloadProfile,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final profile = snapshot.data;
          if (profile == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spaceLG),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Profile not found.',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    Text(
                      'Please complete your profile details.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final initials = _initialsFromName(profile.name);
          final address = _addressLine(profile);

          return SmoothScroll(
            builder: (context, scroll) => SingleChildScrollView(
              controller: scroll,
              padding: AppTheme.pagePadding(context, maxWidth: 720).copyWith(
                top: AppTheme.spaceXL,
                bottom: AppTheme.space2XL,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Avatar Section
                      Center(
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 60,
                              backgroundColor: AppTheme.primaryColor.withValues(
                                alpha: 0.1,
                              ),
                              child: Text(
                                initials,
                                style: GoogleFonts.poppins(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceLG),
                      if (_isEditing) ...[
                        TextField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceMD),
                        Autocomplete<GooglePlacePrediction>(
                          optionsBuilder:
                              (TextEditingValue textEditingValue) async {
                                return _places.searchPredictions(
                                  textEditingValue.text,
                                );
                              },
                          displayStringForOption:
                              (GooglePlacePrediction option) =>
                                  option.description,
                          onSelected: (GooglePlacePrediction selection) async {
                            _addressCtrl.text = selection.description;
                            final details = await _places.getDetailsSafe(
                              selection.placeId,
                            );
                            if (!mounted) return;
                            if (details == null) return;
                            setState(() {
                              if (details.city != null) {
                                _cityCtrl.text = details.city!;
                              }
                              if (details.state != null) {
                                _stateCtrl.text = details.state!;
                              }
                              if (details.country != null) {
                                _countryCtrl.text = details.country!;
                              }
                              _addressDetailsFilled = true;
                            });
                          },
                          fieldViewBuilder:
                              (
                                context,
                                textEditingController,
                                focusNode,
                                onFieldSubmitted,
                              ) {
                                if (_prefillAddressAutocomplete) {
                                  textEditingController.text =
                                      _addressCtrl.text;
                                  _prefillAddressAutocomplete = false;
                                }

                                return TextField(
                                  controller: textEditingController,
                                  focusNode: focusNode,
                                  decoration: const InputDecoration(
                                    labelText: 'Address (optional)',
                                    prefixIcon: Icon(
                                      Icons.location_on_outlined,
                                    ),
                                    hintText: 'Start typing your address...',
                                  ),
                                  onChanged: (value) {
                                    _addressCtrl.text = value;
                                    if (_addressDetailsFilled) {
                                      setState(() {
                                        _addressDetailsFilled = false;
                                      });
                                    }
                                  },
                                );
                              },
                          optionsViewBuilder: (context, onSelected, options) {
                            return Align(
                              alignment: Alignment.topLeft,
                              child: Material(
                                elevation: 4.0,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 420,
                                  constraints: const BoxConstraints(
                                    maxHeight: 250,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListView.builder(
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    itemCount: options.length,
                                    itemBuilder: (BuildContext context, int i) {
                                      final option = options.elementAt(i);
                                      return ListTile(
                                        leading: const Icon(
                                          Icons.location_on,
                                          size: 20,
                                          color: AppTheme.textSecondary,
                                        ),
                                        title: Text(
                                          option.description,
                                          style: GoogleFonts.inter(
                                            fontSize: 14,
                                          ),
                                        ),
                                        onTap: () => onSelected(option),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: AppTheme.spaceMD),
                        AnimatedCrossFade(
                          firstChild: Container(
                            padding: const EdgeInsets.all(AppTheme.spaceMD),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusSM,
                              ),
                              border: Border.all(
                                color: AppTheme.primaryColor.withValues(
                                  alpha: 0.2,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: AppTheme.successColor,
                                ),
                                const SizedBox(width: AppTheme.spaceSM),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Location Details',
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        '${_cityCtrl.text}, ${_stateCtrl.text}, ${_countryCtrl.text}',
                                        style: GoogleFonts.inter(
                                          fontWeight: FontWeight.w500,
                                          color: AppTheme.darkColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Edit Details',
                                  onPressed: () => setState(
                                    () => _addressDetailsFilled = false,
                                  ),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 20,
                                  ),
                                  color: AppTheme.primaryColor,
                                ),
                              ],
                            ),
                          ),
                          secondChild: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _cityCtrl,
                                      decoration: const InputDecoration(
                                        labelText: 'City',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppTheme.spaceMD),
                                  Expanded(
                                    child: TextField(
                                      controller: _stateCtrl,
                                      decoration: const InputDecoration(
                                        labelText: 'State',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTheme.spaceMD),
                              TextField(
                                controller: _countryCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Country',
                                ),
                              ),
                            ],
                          ),
                          crossFadeState: _addressDetailsFilled
                              ? CrossFadeState.showFirst
                              : CrossFadeState.showSecond,
                          duration: const Duration(milliseconds: 300),
                        ),
                        if (_saveError != null) ...[
                          const SizedBox(height: AppTheme.spaceMD),
                          Container(
                            padding: const EdgeInsets.all(AppTheme.spaceMD),
                            decoration: BoxDecoration(
                              color: AppTheme.errorColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusSM,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: AppTheme.errorColor,
                                  size: 20,
                                ),
                                const SizedBox(width: AppTheme.spaceSM),
                                Expanded(
                                  child: Text(
                                    _saveError!,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: AppTheme.errorColor),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: AppTheme.spaceLG),
                        ElevatedButton(
                          onPressed: _isSaving ? null : _saveProfile,
                          child: _isSaving
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Save Changes'),
                        ),
                      ] else ...[
                        Text(
                          profile.name,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          address,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                        ),
                        const SizedBox(height: AppTheme.spaceLG),
                        OutlinedButton(
                          onPressed: () => _startEditing(profile),
                          child: const Text('Edit Profile'),
                        ),
                        const SizedBox(height: AppTheme.spaceSM),
                        TextButton.icon(
                          onPressed: () => context.go('/assistants'),
                          icon: const Icon(Icons.smart_toy_outlined),
                          label: const Text('Campus assistant'),
                        ),
                      ],
                      const SizedBox(height: AppTheme.space2XL),

                      // Stats Cards
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              context,
                              '0',
                              'Lost Items',
                              Colors.red,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spaceMD),
                          Expanded(
                            child: _buildStatCard(
                              context,
                              '0',
                              'Found Items',
                              Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceXL),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String value,
    String label,
    Color color,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
