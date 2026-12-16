import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/project_entity.dart';
import '../../domain/entities/pipeline_entity.dart';
import '../../features/authentication/presentation/screens/splash_screen.dart';
import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/registration_screen.dart';
import '../../features/authentication/presentation/screens/forgot_password_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/projects/presentation/screens/projects_screen.dart';
import '../../features/projects/presentation/screens/project_details_screen.dart';
import '../../features/pipelines/presentation/screens/pipelines_screen.dart';
import '../../features/pipelines/presentation/screens/pipeline_details_screen.dart';
import '../../features/deployments/presentation/screens/deployments_screen.dart';
import '../../features/activity/presentation/screens/activity_history_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/about/presentation/screens/about_screen.dart';
import '../../features/github/presentation/screens/github_connect_screen.dart';
import '../../features/github/presentation/screens/github_repos_screen.dart';
import '../../features/navigation/presentation/app_scaffold.dart';

final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      // 1. Splash Screen
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // 2. Authentication Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegistrationScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot_password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // 3. Stateful Shell Route for BottomNavigationBar Branches
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppScaffold(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Dashboard
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                name: 'dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),

          // Branch 1: Projects
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/projects',
                name: 'projects',
                builder: (context, state) => const ProjectsScreen(),
              ),
            ],
          ),

          // Branch 2: Activity
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/activity',
                name: 'activity',
                builder: (context, state) => const ActivityHistoryScreen(),
              ),
            ],
          ),

          // Branch 3: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // 4. Detail and Sub-Screens with Navigation Arguments
      GoRoute(
        path: '/projects/:id',
        name: 'project_details',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final project = state.extra as ProjectEntity?;
          return ProjectDetailsScreen(projectId: id, initialProject: project);
        },
      ),

      GoRoute(
        path: '/pipelines',
        name: 'pipelines',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PipelinesScreen(),
      ),

      GoRoute(
        path: '/pipelines/:id',
        name: 'pipeline_details',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final pipeline = state.extra as PipelineEntity?;
          return PipelineDetailsScreen(pipelineId: id, initialPipeline: pipeline);
        },
      ),

      GoRoute(
        path: '/deployments',
        name: 'deployments',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DeploymentsScreen(),
      ),

      GoRoute(
        path: '/notifications',
        name: 'notifications',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),

      GoRoute(
        path: '/settings',
        name: 'settings',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),

      GoRoute(
        path: '/about',
        name: 'about',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AboutScreen(),
      ),

      // 5. Part 2: GitHub Routes
      GoRoute(
        path: '/github/connect',
        name: 'github_connect',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const GithubConnectScreen(),
      ),

      GoRoute(
        path: '/github/repos',
        name: 'github_repos',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const GithubReposScreen(),
      ),
    ],
  );
});
