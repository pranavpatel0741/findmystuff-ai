import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../config/theme.dart';
import '../main.dart';
import '../services/google_places_service.dart';
import '../widgets/particle_network_bg.dart';
import '../widgets/show_message.dart';
import '../widgets/smooth_scroll.dart';
import '../widgets/surface_card.dart';
import '../utils/sign_in_messages.dart';
import '../widgets/demo_sign_in_form.dart';

class SignInScreen extends StatefulWidget {
  final Widget child;
  const SignInScreen({super.key, required this.child});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  late ScrollController _scrollController;
  late final GooglePlacesService _places;
  bool _isSignedIn = false;
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  bool _needsProfile = false;
  bool _savingProfile = false;
  bool _addressDetailsFilled = false;
  String? _profileError;

  @override
  void initState() {
    super.initState();
    _scrollController = SmoothScrollController();
    _places = GooglePlacesService(client);

    client.auth.authInfoListenable.addListener(_updateSignedInState);
    _isSignedIn = client.auth.isAuthenticated;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    client.auth.authInfoListenable.removeListener(_updateSignedInState);

    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _countryCtrl.dispose();

    super.dispose();
  }

  void _updateSignedInState() {
    setState(() {
      _isSignedIn = client.auth.isAuthenticated;
    });
  }

  /// After sign-in, asks for the details a new account has not given yet.
  /// If they can't be read now, sign-in carries on without asking.
  Future<void> _askForProfileIfMissing() async {
    try {
      final profile = await client.userProfile.getMyProfile();
      if (mounted && profile == null) setState(() => _needsProfile = true);
    } catch (e) {
      debugPrint('Reading the profile failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isSignedIn) {
      return _needsProfile ? _completeProfilePage() : widget.child;
    }

    // On a phone the sign-in form needs every pixel: it adds its own 24px
    // sides, so it gets the card's full width (only the heading is inset),
    // the page gutter shrinks, and the content starts below the back button
    // instead of under it.
    final mobile = AppTheme.isMobile(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 1. Particle Background
          Positioned.fill(
            child: ParticleNetworkBackground(
              scrollController: _scrollController,
            ),
          ),

          // 2. Back Button (Top Left). On a phone it scrolls with the
          // page instead, so the logo never slides under it.
          if (!mobile)
            Positioned(
              top: 40,
              left: 20,
              child: SafeArea(child: _backHome(context)),
            ),

          // 3. Centered Content with Frosted Glass
          Center(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: mobile
                  ? const EdgeInsets.fromLTRB(
                      AppTheme.spaceSM,
                      AppTheme.spaceLG,
                      AppTheme.spaceSM,
                      0,
                    )
                  : const EdgeInsets.symmetric(horizontal: AppTheme.spaceLG),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (mobile)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppTheme.spaceLG,
                        ),
                        child: _backHome(context),
                      ),
                    ),
                  _logo(),
                  _signInCard(mobile: mobile),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Logo with Glow
  Widget _logo() =>
      Container(
        width: 140,
        height: 140,
        margin: const EdgeInsets.only(bottom: AppTheme.space2XL),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withValues(alpha: 0.4),
              blurRadius: 40,
              spreadRadius: -10,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          child: Image.asset(
            'assets/images/logo.png',
            fit: BoxFit.contain,
            // The only place the app's name is on this page.
            semanticLabel: 'FindMyStuff AI',
          ),
        ),
      ).animate().scale(
        duration: 800.ms,
        curve: Curves.easeOutBack,
      );

  /// Frosted Glass Card: a heading over the sign-in form.
  Widget _signInCard({required bool mobile}) => SurfaceCard(
    constraints: const BoxConstraints(maxWidth: 420),
    padding: mobile
        ? const EdgeInsets.symmetric(vertical: AppTheme.spaceXL)
        : const EdgeInsets.all(40),
    radius: 20,
    child: Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: mobile ? AppTheme.spaceLG : 0,
          ),
          child: Column(
            children: [
              Text(
                'Welcome Back',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Securely sign in to manage your items.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: mobile ? AppTheme.spaceMD : 40),

        // Serverpod Sign In Widget
        // Wrapping it to ensure it fits the theme
        Theme(
          data: Theme.of(context).copyWith(
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          child: appConfig.signUp
              ? SignInWidget(
                  client: client,
                  onError: _signInFailed,
                  onAuthenticated: _askForProfileIfMissing,
                )
              : DemoSignInForm(
                  client: client,
                  onError: _signInFailed,
                  onAuthenticated: _askForProfileIfMissing,
                ),
        ),
      ],
    ),
  ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0);

  /// Without this a wrong password, an expired code or a lockout fails
  /// silently.
  void _signInFailed(Object error) {
    if (!mounted) return;
    debugPrint('Sign-in failed: $error');
    showMessage(context, signInMessage(error), replace: true);
  }

  /// Asks a new account for its name and address before going on.
  Widget _completeProfilePage() => Scaffold(
    extendBodyBehindAppBar: true,
    body: Stack(
      children: [
        // Background
        Positioned.fill(
          child: ParticleNetworkBackground(scrollController: _scrollController),
        ),
        Center(
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.all(24),
            child: SurfaceCard(
              constraints: const BoxConstraints(maxWidth: 480),
              padding: const EdgeInsets.all(40),
              radius: 20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Complete Profile',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please provide your details to continue.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _addressField(),
                  const SizedBox(height: 20),
                  _locationDetails(),
                  if (_profileError case final error?) ...[
                    const SizedBox(height: 16),
                    _profileErrorBox(error),
                  ],
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _savingProfile ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _savingProfile
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Save & Continue'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  /// The address, with suggestions from Google Places; picking one fills
  /// in the city, state and country.
  Widget _addressField() => Autocomplete<GooglePlacePrediction>(
    optionsBuilder: (TextEditingValue textEditingValue) async {
      return _places.searchPredictions(textEditingValue.text);
    },
    displayStringForOption: (GooglePlacePrediction option) =>
        option.description,
    onSelected: (GooglePlacePrediction selection) async {
      _addressCtrl.text = selection.description;
      final details = await _places.getDetailsSafe(selection.placeId);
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
          return TextField(
            controller: textEditingController,
            focusNode: focusNode,
            decoration: const InputDecoration(
              labelText: 'Address',
              prefixIcon: Icon(Icons.location_on_outlined),
              hintText: 'Start typing your address...',
            ),
            onChanged: (value) {
              if (_addressDetailsFilled) {
                setState(() {
                  _addressDetailsFilled = false;
                });
              }
            },
          );
        },
    optionsViewBuilder: (context, onSelected, options) =>
        _addressOptions(onSelected, options),
  );

  /// The suggestions under the address field.
  Widget _addressOptions(
    AutocompleteOnSelected<GooglePlacePrediction> onSelected,
    Iterable<GooglePlacePrediction> options,
  ) => Align(
    alignment: Alignment.topLeft,
    child: Material(
      elevation: 4.0,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 340, // Adjust width as needed
        constraints: const BoxConstraints(maxHeight: 250),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          itemCount: options.length,
          itemBuilder: (BuildContext context, int index) {
            final option = options.elementAt(index);
            return ListTile(
              leading: const Icon(
                Icons.location_on,
                size: 20,
                color: AppTheme.textSecondary,
              ),
              title: Text(
                option.description,
                style: GoogleFonts.inter(fontSize: 14),
              ),
              onTap: () => onSelected(option),
            );
          },
        ),
      ),
    ),
  );

  /// The city, state and country: a summary once a suggestion filled
  /// them in, fields to type them otherwise.
  Widget _locationDetails() => AnimatedCrossFade(
    firstChild: _locationSummary(),
    secondChild: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _cityCtrl,
                decoration: const InputDecoration(labelText: 'City'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                controller: _stateCtrl,
                decoration: const InputDecoration(labelText: 'State'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _countryCtrl,
          decoration: const InputDecoration(labelText: 'Country'),
        ),
      ],
    ),
    crossFadeState: _addressDetailsFilled
        ? CrossFadeState.showFirst
        : CrossFadeState.showSecond,
    duration: 300.ms,
  );

  /// Where a suggestion put them, with a way to change them.
  Widget _locationSummary() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppTheme.primaryColor.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: AppTheme.primaryColor.withValues(alpha: 0.2),
      ),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.check_circle,
          color: AppTheme.successColor,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
          icon: const Icon(
            Icons.edit_outlined,
            size: 20,
          ),
          color: AppTheme.primaryColor,
          onPressed: () => setState(() => _addressDetailsFilled = false),
          tooltip: 'Edit Details',
        ),
      ],
    ),
  );

  Widget _profileErrorBox(String error) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppTheme.errorColor.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.error_outline,
          color: AppTheme.errorColor,
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            error,
            style: const TextStyle(
              color: AppTheme.errorColor,
              fontSize: 13,
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _saveProfile() async {
    setState(() {
      _savingProfile = true;
      _profileError = null;
    });
    final router = GoRouter.of(context);
    try {
      await client.userProfile.upsertMyProfile(
        name: _nameCtrl.text.trim(),
        fullAddress: _addressCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        state: _stateCtrl.text.trim(),
        country: _countryCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() => _needsProfile = false);
      router.go('/dashboard');
    } catch (e) {
      debugPrint('Saving the profile failed: $e');
      if (!mounted) return;
      setState(
        () => _profileError =
            'Couldn’t save your details. '
            'Try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _savingProfile = false);
      }
    }
  }
}

/// Back to the landing page. A button a keyboard can reach: its pill is
/// drawn with [Ink] so focus and hover show on it.
Widget _backHome(BuildContext context) => Semantics(
  container: true,
  button: true,
  child: Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: () => context.go('/'),
      borderRadius: BorderRadius.circular(30),
      child: Ink(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.arrow_back,
              size: 18,
              color: AppTheme.primaryColor,
            ),
            const SizedBox(width: 8),
            Text(
              'Back to Home',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);
