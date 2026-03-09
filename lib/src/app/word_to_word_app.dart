import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';
import '../ui/screens/home_screen.dart';
import '../ui/screens/study_screen.dart';

class WordToWordApp extends StatelessWidget {
  const WordToWordApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/study/:deckId',
          builder: (context, state) {
            final deckId = int.tryParse(state.pathParameters['deckId'] ?? '') ?? 0;
            final deckName = state.uri.queryParameters['name'] ?? 'Deck';
            return StudyScreen(deckId: deckId, deckName: deckName);
          },
        ),
      ],
    );

    return MaterialApp.router(
      title: 'Word to Word',
      theme: AppTheme.light(),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
