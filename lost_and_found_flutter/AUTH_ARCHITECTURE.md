# Authentication Architecture Documentation

## Overview
This document explains the authentication architecture implemented in the Lost & Found Flutter application to ensure that protected routes are only accessible to authenticated users.

## Problem Statement
Previously, the application had the following security vulnerabilities:
1. **No route protection**: Routes like `/app/report-lost`, `/app/dashboard`, and other app routes were directly accessible without authentication
2. **Demo mode bypass**: A "Demo Mode" button on the sign-in screen allowed users to bypass authentication entirely
3. **No reactive auth state**: Routes didn't update when authentication state changed

## Solution Implemented

### 1. Global Authentication Guard (routes.dart)

Added a global `redirect` callback to GoRouter that checks authentication status before allowing access to protected routes:

```dart
final GoRouter router = GoRouter(
  initialLocation: '/',
  refreshListenable: client.auth.authInfoListenable,
  redirect: (BuildContext context, GoRouterState state) {
    final isAuthenticated = client.auth.isAuthenticated;
    final isGoingToLogin = state.matchedLocation == '/login';
    final isGoingToAppRoute = state.matchedLocation.startsWith('/app');
    
    // If user is not authenticated and trying to access app routes, redirect to login
    if (!isAuthenticated && isGoingToAppRoute) {
      return '/login';
    }
    
    // If user is authenticated and trying to access login, redirect to dashboard
    if (isAuthenticated && isGoingToLogin) {
      return '/app/dashboard';
    }
    
    // No redirect needed
    return null;
  },
  routes: [...]
);
```

#### Key Features:
- **Route Protection**: All routes starting with `/app` require authentication
- **Smart Redirects**: 
  - Unauthenticated users accessing `/app/*` → redirected to `/login`
  - Authenticated users accessing `/login` → redirected to `/app/dashboard`
- **Reactive Updates**: `refreshListenable: client.auth.authInfoListenable` ensures routes rebuild when auth state changes

### 2. Removed Demo Mode Bypass (sign_in_screen.dart)

Removed the "Demo Mode" button that previously allowed users to navigate to `/app/dashboard` without authentication:

```dart
// REMOVED:
// TextButton(
//   onPressed: () => context.go('/app/dashboard'), 
//   child: Text('Explore Demo Mode'),
// ),
```

### 3. Route Categories

#### Public Routes (No Authentication Required):
- `/` - Landing page
- `/about` - About page
- `/features` - Features page
- `/how-it-works` - How it works page
- `/contact` - Contact page
- `/login` - Sign in screen

#### Protected Routes (Authentication Required):
- `/app/dashboard` - Main dashboard
- `/app/search` - Search lost items
- `/app/report-lost` - **Report lost item** (primary concern)
- `/app/report-found` - Report found item
- `/app/my-reports` - User's reports
- `/app/profile` - User profile

## Testing Authentication Flow

### Scenario 1: Unauthenticated User Tries to Access Protected Route
1. User navigates to `/app/report-lost`
2. GoRouter checks `client.auth.isAuthenticated` → returns `false`
3. Redirect callback returns `/login`
4. User is redirected to sign-in screen

### Scenario 2: Authenticated User Accesses Protected Route
1. User is signed in
2. User navigates to `/app/report-lost`
3. GoRouter checks `client.auth.isAuthenticated` → returns `true`
4. No redirect, user sees the report lost item page

### Scenario 3: Authenticated User Tries to Access Login
1. User is already signed in
2. User navigates to `/login`
3. GoRouter checks `client.auth.isAuthenticated` → returns `true`
4. Redirect callback returns `/app/dashboard`
5. User is redirected to dashboard

### Scenario 4: User Signs Out
1. User clicks sign out
2. `client.auth.authInfoListenable` notifies listeners
3. GoRouter rebuilds routes
4. User is automatically redirected to public pages if on protected route

## Security Benefits

1. **Defense in Depth**: Authentication is checked at the routing level before any page loads
2. **Prevents Direct Navigation**: Users cannot bypass authentication by typing URLs directly
3. **Session Continuity**: Reactive auth state ensures proper redirects on login/logout
4. **No Bypass Methods**: Removed all methods to access protected routes without authentication

## Authentication Provider

The application uses Serverpod's authentication system:
- **Client**: Global `client` instance from `main.dart`
- **Auth Manager**: `client.auth` provides authentication state and methods
- **State Listener**: `client.auth.authInfoListenable` for reactive updates
- **Session Management**: `FlutterAuthSessionManager` handles session persistence

## Future Improvements

1. **Role-Based Access Control (RBAC)**: Add user roles and permissions
2. **Route-Specific Permissions**: Different routes may require different permission levels
3. **Session Timeout**: Implement automatic logout after inactivity
4. **Remember Me**: Optional persistent authentication
5. **Multi-Factor Authentication**: Add 2FA for enhanced security

## Conclusion

The authentication architecture now properly protects all routes under `/app/*`, ensuring that only authenticated users can access sensitive features like reporting lost items. This eliminates the security vulnerabilities that previously existed in the application.
