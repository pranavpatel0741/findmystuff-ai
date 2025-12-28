import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'screens/interactive_landing_page.dart'; // New interactive page
import 'screens/about_page.dart';
import 'screens/features_page.dart';
import 'screens/how_it_works_page.dart';
import 'screens/app_dashboard_page.dart';
import 'screens/report_lost_item_page.dart';
import 'screens/report_found_item_page.dart';
import 'screens/search_lost_items_page.dart';
import 'screens/my_reports_page.dart';
import 'screens/profile_page.dart';
import 'screens/sign_in_screen.dart';
import 'screens/matching_results_page.dart';
import 'screens/item_comparison_page.dart';

/// GoRouter configuration for the application
final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    // Landing pages (public, no authentication required)
    GoRoute(
      path: '/',
      builder: (context, state) => const InteractiveLandingPage(),
    ),
    GoRoute(
      path: '/about',
      builder: (context, state) => const AboutPage(),
    ),
    GoRoute(
      path: '/features',
      builder: (context, state) => const FeaturesPage(),
    ),
    GoRoute(
      path: '/how-it-works',
      builder: (context, state) => const HowItWorksPage(),
    ),

    // App routes (authentication required)
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const SignInScreen(
        child: AppDashboardPage(),
      ),
    ),
    GoRoute(
      path: '/report-lost',
      builder: (context, state) =>
          const SignInScreen(child: ReportLostItemPage()),
    ),
    GoRoute(
      path: '/report-found',
      builder: (context, state) =>
          const SignInScreen(child: ReportFoundItemPage()),
    ),
    GoRoute(
      path: '/search',
      builder: (context, state) =>
          const SignInScreen(child: SearchLostItemsPage()),
    ),
    GoRoute(
      path: '/my-reports',
      builder: (context, state) => const SignInScreen(child: MyReportsPage()),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const SignInScreen(child: ProfilePage()),
    ),
    GoRoute(
      path: '/matching-results',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return SignInScreen(
          child: MatchingResultsPage(
            reportedItem: extra['reportedItem'],
            analysis: extra['analysis'],
            matchingSuggestions: extra['matchingSuggestions']?.cast<Map<String, dynamic>>() ?? [],
          ),
        );
      },
    ),
    GoRoute(
      path: '/compare',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return SignInScreen(
          child: ItemComparisonPage(
            myItem: extra['myItem'],
            theirItem: extra['theirItem'],
            myAnalysis: extra['myAnalysis'],
          ),
        );
      },
    ),
  ],
  errorBuilder: (context, state) => const InteractiveLandingPage(),
);

/// Wrapper widget that requires authentication
