import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/bookmarks/bookmarks_screen.dart';
import 'features/highlights/highlights_screen.dart';
import 'features/home/home_screen.dart';
import 'features/index/abbreviation_screen.dart';
import 'features/index/index_screen.dart';
import 'features/misc/placeholder_screen.dart';
import 'features/more/more_screen.dart';
import 'features/plan/plan_screen.dart';
import 'features/reader/reader_screen.dart';
import 'features/search/search_screen.dart';
import 'features/shell/root_shell.dart';

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            RootShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/bible', builder: (_, __) => const ReaderScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/plan', builder: (_, __) => const PlanScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/more', builder: (_, __) => const MoreScreen()),
            ],
          ),
        ],
      ),
      // Full-screen routes pushed over the shell (back-button screens).
      GoRoute(path: '/index', builder: (_, __) => const IndexScreen()),
      GoRoute(path: '/search', builder: (_, __) => const SearchScreen()),
      GoRoute(path: '/bookmarks', builder: (_, __) => const BookmarksScreen()),
      GoRoute(path: '/highlights', builder: (_, __) => const HighlightsScreen()),
      GoRoute(
        path: '/abbreviation',
        builder: (_, __) => const AbbreviationScreen(),
      ),
      GoRoute(
        path: '/notes',
        builder: (_, __) => const PlaceholderScreen(
          title: 'Notes',
          icon: Icons.edit_note,
          message: 'Your notes will appear here.',
        ),
      ),
      GoRoute(
        path: '/history',
        builder: (_, __) => const PlaceholderScreen(
          title: 'Reading history',
          icon: Icons.history,
          message: 'Chapters you read will appear here.',
        ),
      ),
    ],
  );
});
