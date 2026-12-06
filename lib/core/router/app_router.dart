import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/app_user.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/notes/presentation/pages/note_editor_page.dart';
import '../../features/notes/presentation/pages/subject_notes_page.dart';
import '../../features/study_tools/presentation/pages/study_hub_page.dart';
import '../../features/subjects/presentation/pages/subjects_page.dart';

/// Centralized route path constants for StudyBuddy.
abstract final class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String subjects = '/subjects';
  static const String profile = '/profile';

  static String subjectNotes(String subjectId) => '/subjects/$subjectId';

  static String newNote(String subjectId) => '/subjects/$subjectId/notes/new';

  static String editNote(String subjectId, String noteId) =>
      '/subjects/$subjectId/notes/$noteId';

  static String studyHub(String subjectId, String noteId) =>
      '/subjects/$subjectId/notes/$noteId/study';
}

const Set<String> _publicAuthRoutes = {
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
};

/// Builds the [GoRouter] wired with auth redirects and auth-stream refresh.
GoRouter createAppRouter({
  required GetCurrentUser getCurrentUser,
  required WatchAuthState watchAuthState,
}) {
  final refreshNotifier = _AuthRefreshNotifier(watchAuthState());

  return GoRouter(
    initialLocation: AppRoutes.subjects,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final isSignedIn = getCurrentUser() != null;
      final isPublicRoute = _publicAuthRoutes.contains(state.matchedLocation);

      if (!isSignedIn && !isPublicRoute) {
        return AppRoutes.login;
      }
      if (isSignedIn && isPublicRoute) {
        return AppRoutes.subjects;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.subjects,
        builder: (context, state) => const SubjectsPage(),
        routes: [
          GoRoute(
            path: ':subjectId',
            builder: (context, state) => SubjectNotesPage(
              subjectId: state.pathParameters['subjectId'] ?? '',
            ),
            routes: [
              GoRoute(
                path: 'notes/new',
                builder: (context, state) => NoteEditorPage(
                  subjectId: state.pathParameters['subjectId'] ?? '',
                ),
              ),
              GoRoute(
                path: 'notes/:noteId',
                builder: (context, state) => NoteEditorPage(
                  subjectId: state.pathParameters['subjectId'] ?? '',
                  noteId: state.pathParameters['noteId'],
                ),
                routes: [
                  GoRoute(
                    path: 'study',
                    builder: (context, state) => StudyHubPage(
                      subjectId: state.pathParameters['subjectId'] ?? '',
                      noteId: state.pathParameters['noteId'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Stream<AppUser?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AppUser?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
