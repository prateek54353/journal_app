import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:journal_app/features/auth/screens/auth_screen.dart';
import 'package:journal_app/features/journal/screens/home_screen.dart';
import 'package:journal_app/features/journal/screens/journal_editor_screen.dart';
import 'package:journal_app/features/journal/screens/calendar_view_screen.dart';
import 'package:journal_app/features/journal/screens/timeline_view_screen.dart';
import 'package:journal_app/features/journal/screens/mood_history_screen.dart';
import 'package:journal_app/features/journal/screens/entry_detail_screen.dart';
import 'package:journal_app/features/settings/screens/settings_screen.dart';
import 'package:journal_app/features/export/screens/export_screen.dart';
import 'package:journal_app/features/backup/screens/backup_screen.dart';
import 'package:journal_app/core/providers/auth_provider.dart';

class AppRouter {
  static GoRouter createRouter(bool isAuthenticated) {
    return GoRouter(
      initialLocation: isAuthenticated ? '/home' : '/auth',
      routes: [
        GoRoute(
          path: '/auth',
          name: 'auth',
          builder: (context, state) => const AuthScreen(),
        ),
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/editor',
          name: 'editor',
          builder: (context, state) {
            final entryId = state.uri.queryParameters['id'];
            return JournalEditorScreen(entryId: entryId != null ? int.parse(entryId) : null);
          },
        ),
        GoRoute(
          path: '/entry/:id',
          name: 'entry_detail',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return EntryDetailScreen(entryId: id);
          },
        ),
        GoRoute(
          path: '/calendar',
          name: 'calendar',
          builder: (context, state) => const CalendarViewScreen(),
        ),
        GoRoute(
          path: '/timeline',
          name: 'timeline',
          builder: (context, state) => const TimelineViewScreen(),
        ),
        GoRoute(
          path: '/mood-history',
          name: 'mood_history',
          builder: (context, state) => const MoodHistoryScreen(),
        ),
        GoRoute(
          path: '/settings',
          name: 'settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/export',
          name: 'export',
          builder: (context, state) => const ExportScreen(),
        ),
        GoRoute(
          path: '/backup',
          name: 'backup',
          builder: (context, state) => const BackupScreen(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Text('Page not found: ${state.uri}'),
        ),
      ),
    );
  }
}
