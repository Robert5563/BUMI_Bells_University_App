import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/home/home_placeholder_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/dashboard/student_dashboard.dart';
import '../screens/dashboard/staff_dashboard.dart';
import '../screens/dashboard/secretary_dashboard.dart';
import '../screens/dashboard/admin_dashboard.dart';
import '../models/group_model.dart';
import '../screens/announcements/create_announcement_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/groups/groups_screen.dart';
import '../screens/groups/create_group_screen.dart';
import '../screens/resources/resource_hub_screen.dart';
import '../screens/resources/upload_resource_screen.dart';
import '../screens/events/events_screen.dart';
import '../screens/events/create_event_screen.dart';
import '../screens/admin/users_screen.dart';
import '../screens/secretary/student_records_screen.dart';

// ─── Router notifier ──────────────────────────────────────────────────────────
// Plain ChangeNotifier — GoRouter calls notifyListeners() to re-run redirect.
// Lives inside routerProvider so it's never recreated.

class _RouterNotifier extends ChangeNotifier {
  bool isLoggedIn = false;
  UserModel? currentUser;

  void refresh() => notifyListeners();
}

// ─── Router provider ─────────────────────────────────────────────────────────
// Uses ref.listen (NOT ref.watch) so the provider body never re-runs,
// meaning GoRouter is created exactly once. Auth state changes trigger
// notifyListeners() → GoRouter re-evaluates redirect in place.

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier();
  ref.onDispose(notifier.dispose);

  void syncState() {
    final firebaseUser = ref.read(authStateProvider).valueOrNull;
    notifier.isLoggedIn = firebaseUser != null;
    notifier.currentUser = ref.read(currentUserProvider).valueOrNull ??
        ref.read(authNotifierProvider).user;
    notifier.refresh();
  }

  // ref.listen runs callback on change but does NOT rebuild this provider.
  ref.listen<AsyncValue<User?>>(authStateProvider, (_, __) => syncState());
  ref.listen<AsyncValue<UserModel?>>(currentUserProvider, (_, __) => syncState());

  // authNotifierProvider holds the UserModel immediately after login/register
  // — before the Firestore stream has a chance to emit. This ensures the
  // router knows the correct role at the moment context.go('/dashboard') fires.
  ref.listen<AuthState>(authNotifierProvider, (_, next) {
    if (next.user != null) {
      notifier.isLoggedIn = true;
      notifier.currentUser = next.user;
      notifier.refresh();
    }
  });

  return GoRouter(
    initialLocation: '/',
    refreshListenable: notifier,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/login' || loc == '/register';

      if (notifier.isLoggedIn && isAuthRoute) {
        return _dashboardRouteForUser(notifier.currentUser);
      }
      if (!notifier.isLoggedIn && loc.startsWith('/dashboard')) return '/login';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomePlaceholderScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),

      GoRoute(
        path: '/dashboard',
        redirect: (_, __) {
          // If user hasn't loaded yet, stay here and wait for next refresh.
          if (notifier.currentUser == null) return null;
          return _dashboardRouteForUser(notifier.currentUser);
        },
      ),
      GoRoute(
        path: '/dashboard/student',
        builder: (_, __) => const StudentDashboard(),
      ),
      GoRoute(
        path: '/dashboard/staff',
        builder: (_, __) => const StaffDashboard(),
      ),
      GoRoute(
        path: '/dashboard/secretary',
        builder: (_, __) => const SecretaryDashboard(),
      ),
      GoRoute(
        path: '/dashboard/admin',
        builder: (_, __) => const AdminDashboard(),
      ),

      GoRoute(
        path: '/announcements/create',
        builder: (_, __) => const CreateAnnouncementScreen(),
      ),
      GoRoute(
        path: '/groups',
        builder: (_, __) => const GroupsScreen(),
      ),
      GoRoute(
        path: '/groups/create',
        builder: (_, __) => const CreateGroupScreen(),
      ),
      GoRoute(
        path: '/resources',
        builder: (_, __) => const ResourceHubScreen(),
      ),
      GoRoute(
        path: '/resources/upload',
        builder: (_, __) => const UploadResourceScreen(),
      ),
      GoRoute(
        path: '/events',
        builder: (_, __) => const EventsScreen(),
      ),
      GoRoute(
        path: '/events/create',
        builder: (_, __) => const CreateEventScreen(),
      ),
      GoRoute(
        path: '/users',
        builder: (_, state) {
          final tab = state.extra is int ? state.extra as int : 0;
          return UsersScreen(initialTab: tab);
        },
      ),
      GoRoute(
        path: '/secretary/students',
        builder: (_, __) => const StudentRecordsScreen(),
      ),
      GoRoute(
        path: '/chat/:groupId',
        builder: (_, state) {
          final extra = state.extra;
          final group = extra is GroupModel ? extra : null;
          final groupName = group?.name ??
              (extra is String ? extra : 'Group Chat');
          return ChatScreen(
            groupId: state.pathParameters['groupId']!,
            groupName: groupName,
            group: group,
          );
        },
      ),
    ],
    errorBuilder: (_, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 48),
            const SizedBox(height: 12),
            Text('Page not found: ${state.uri}'),
          ],
        ),
      ),
    ),
  );
});

String _dashboardRouteForUser(UserModel? user) {
  if (user == null) return '/login';
  if (user.isSecretary) return '/dashboard/secretary';
  return switch (user.role) {
    UserRole.student => '/dashboard/student',
    UserRole.staff => '/dashboard/staff',
    UserRole.secretary => '/dashboard/secretary',
    UserRole.admin => '/dashboard/admin',
    _ => '/home',
  };
}
