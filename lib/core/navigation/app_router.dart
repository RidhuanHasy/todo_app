import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../features/auth/presentation/login_screen.dart';
import '../../../features/tasks/presentation/todo_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    // Redirect logic acts as our App Gateway Guard
    redirect: (BuildContext context, GoRouterState state) {
      final session = Supabase.instance.client.auth.currentSession;
      final loggingIn = state.matchedLocation == '/login';

      // If the user is not logged in, force them to the login screen
      if (session == null) {
        return '/login';
      }

      // If the user is logged in and tries to go to login, redirect to home
      if (loggingIn) {
        return '/todo';
      }

      // No redirect needed, proceed to target destination
      return null;
    },
    routes: [
      GoRoute(
        path: '/todo',
        builder: (context, state) => const TodoScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
    ],
  );
}