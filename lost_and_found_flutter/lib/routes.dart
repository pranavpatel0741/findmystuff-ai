import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'screens/interactive_landing_page.dart';  // New interactive page
import 'screens/about_page.dart';
import 'screens/features_page.dart';
import 'screens/how_it_works_page.dart';
import 'screens/contact_page.dart';
import 'screens/app_dashboard_page.dart';
import 'screens/report_lost_item_page.dart';
import 'screens/report_found_item_page.dart';
import 'screens/search_lost_items_page.dart';
import 'screens/my_reports_page.dart';
import 'screens/profile_page.dart';
import 'screens/sign_in_screen.dart';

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
    GoRoute(
      path: '/contact',
      builder: (context, state) => const ContactPage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const SignInScreen(
        child: AppDashboardPage(),
      ),
    ),
    
    // App routes (authentication required)
    GoRoute(
      path: '/app',
      redirect: (context, state) => '/app/dashboard',
    ),
    GoRoute(
      path: '/app/dashboard',
      builder: (context, state) => const AppDashboardPage(),
    ),
    GoRoute(
      path: '/app/search',
      builder: (context, state) => const SearchLostItemsPage(),
    ),
    GoRoute(
      path: '/app/report-lost',
      builder: (context, state) => const ReportLostItemPage(),
    ),
    GoRoute(
      path: '/app/report-found',
      builder: (context, state) => const ReportFoundItemPage(),
    ),
    GoRoute(
      path: '/app/my-reports',
      builder: (context, state) => const MyReportsPage(),
    ),
    GoRoute(
      path: '/app/profile',
      builder: (context, state) => const ProfilePage(),
    ),
  ],
  errorBuilder: (context, state) => const InteractiveLandingPage(),
);

/// Wrapper widget that requires authentication
