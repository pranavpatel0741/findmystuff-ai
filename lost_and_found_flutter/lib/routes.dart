import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'screens/interactive_landing_page.dart'; // New interactive page
import 'screens/desks_page.dart';
import 'screens/how_it_works_page.dart';
import 'screens/how_the_ai_works_page.dart';
import 'screens/photo_credits_page.dart';
import 'screens/app_dashboard_page.dart';
import 'screens/report_lost_item_page.dart';
import 'screens/report_found_item_page.dart';
import 'screens/search_lost_items_page.dart';
import 'screens/my_reports_page.dart';
import 'screens/profile_page.dart';
import 'screens/sign_in_screen.dart';
import 'screens/search_results_page.dart';
import 'screens/challenge_page.dart';
import 'screens/admin_claims_page.dart';
import 'screens/report_results_page.dart';
import 'screens/inbox_page.dart';
import 'screens/people_page.dart';
import 'widgets/agent_access_panel.dart';
import 'widgets/role_gate.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'widgets/page_bar.dart';

/// GoRouter configuration for the application
final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    // Landing pages (public, no authentication required)
    GoRoute(
      path: '/',
      builder: (context, state) => const InteractiveLandingPage(),
    ),
    // Pages that were removed: old links land on How it works.
    GoRoute(path: '/about', redirect: (context, state) => '/how-it-works'),
    GoRoute(path: '/features', redirect: (context, state) => '/how-it-works'),
    GoRoute(
      path: '/how-it-works',
      builder: (context, state) => const HowItWorksPage(),
    ),
    GoRoute(
      path: '/how-the-ai-works',
      builder: (context, state) => const HowTheAiWorksPage(),
    ),
    GoRoute(
      path: '/desks',
      builder: (context, state) => const DesksPage(),
    ),
    GoRoute(
      path: '/photo-credits',
      builder: (context, state) => const PhotoCreditsPage(),
    ),

    // App routes (authentication required)
    // Desk staff and students each land on their own home.
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const SignInScreen(
        child: RoleGate(staff: AdminClaimsPage(), student: AppDashboardPage()),
      ),
    ),
    GoRoute(
      path: '/report-lost',
      builder: (context, state) =>
          const SignInScreen(child: ReportLostItemPage()),
    ),
    GoRoute(
      path: '/report-found',
      builder: (context, state) => const SignInScreen(
        child: RoleGate(
          staff: ReportFoundItemPage(),
          student: AppDashboardPage(),
        ),
      ),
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
      path: '/claim',
      // Reached only from a search result or My reports; a reload loses the
      // questions, which My reports can fetch again.
      redirect: (context, state) =>
          state.extra is ChallengeView ? null : '/my-reports',
      builder: (context, state) => SignInScreen(
        child: ChallengePage(challenge: state.extra as ChallengeView),
      ),
    ),
    GoRoute(
      // Where a campus agent's "open in the app" link lands.
      path: '/reports/:id',
      redirect: (context, state) =>
          int.tryParse(state.pathParameters['id'] ?? '') == null
          ? '/my-reports'
          : null,
      builder: (context, state) => SignInScreen(
        child: reportResultsFor(int.parse(state.pathParameters['id']!)),
      ),
    ),
    GoRoute(
      // From the profile: staff connect a staff assistant (MCP), students a
      // campus agent (A2A).
      path: '/assistants',
      builder: (context, state) => const SignInScreen(
        child: RoleGate(
          staff: Scaffold(
            appBar: PageBar(
              title: Text('AI assistant for staff'),
              parent: '/profile',
            ),
            body: AgentAccessPanel(kind: AgentKind.staff),
          ),
          student: Scaffold(
            appBar: PageBar(
              title: Text('Campus assistant'),
              parent: '/profile',
            ),
            body: AgentAccessPanel(kind: AgentKind.search),
          ),
        ),
      ),
    ),
    GoRoute(
      path: '/people',
      builder: (context, state) => const SignInScreen(
        child: RoleGate(staff: PeoplePage(), student: AppDashboardPage()),
      ),
    ),
    GoRoute(
      path: '/inbox',
      builder: (context, state) => const SignInScreen(child: InboxPage()),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const SignInScreen(
        child: RoleGate(staff: AdminClaimsPage(), student: AppDashboardPage()),
      ),
    ),
    GoRoute(
      path: '/results',
      redirect: (context, state) =>
          state.extra is LossReportResult ? null : '/my-reports',
      builder: (context, state) => SignInScreen(
        child: SearchResultsPage(result: state.extra as LossReportResult),
      ),
    ),
  ],
  errorBuilder: (context, state) => const InteractiveLandingPage(),
);

/// Wrapper widget that requires authentication
