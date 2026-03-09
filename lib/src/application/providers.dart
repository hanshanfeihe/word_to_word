import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../data/models/deck.dart';
import '../data/models/review_enums.dart';
import '../data/models/review_log.dart';
import '../data/models/word_entry.dart';
import '../data/repositories/deck_repository.dart';
import '../data/repositories/sql_deck_repository.dart';
import '../data/repositories/sql_review_repository.dart';
import '../data/repositories/sql_word_repository.dart';
import '../data/repositories/word_repository.dart';
import '../domain/srs/srs_engine.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

final deckRepositoryProvider = Provider<DeckRepository>(
  (ref) => SqlDeckRepository(ref.watch(appDatabaseProvider)),
);

final wordRepositoryProvider = Provider<WordRepository>(
  (ref) => SqlWordRepository(ref.watch(appDatabaseProvider)),
);

final reviewRepositoryProvider = Provider<SqlReviewRepository>(
  (ref) => SqlReviewRepository(ref.watch(appDatabaseProvider)),
);

final srsEngineProvider = Provider<SrsEngine>((ref) => const SrsEngine());

final deckListProvider = FutureProvider<List<Deck>>((ref) async {
  return ref.watch(deckRepositoryProvider).fetchDecks();
});

final todayDoneProvider = FutureProvider<int>((ref) async {
  return ref.watch(reviewRepositoryProvider).todayDoneCount();
});

final deckDueCountProvider = FutureProvider.family<int, int>((ref, deckId) async {
  return ref.watch(reviewRepositoryProvider).dueCountByDeck(deckId);
});

class StudySessionState {
  const StudySessionState({
    required this.words,
    required this.index,
    required this.completed,
    required this.isLoading,
  });

  final List<WordEntry> words;
  final int index;
  final int completed;
  final bool isLoading;

  WordEntry? get current => index < words.length ? words[index] : null;
  bool get isFinished => words.isEmpty || index >= words.length;

  StudySessionState copyWith({
    List<WordEntry>? words,
    int? index,
    int? completed,
    bool? isLoading,
  }) {
    return StudySessionState(
      words: words ?? this.words,
      index: index ?? this.index,
      completed: completed ?? this.completed,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  static const initial = StudySessionState(words: [], index: 0, completed: 0, isLoading: true);
}

class StudySessionController extends AutoDisposeAsyncNotifier<StudySessionState> {
  late final WordRepository _wordRepo;
  late final SqlReviewRepository _reviewRepo;
  late final SrsEngine _srsEngine;

  @override
  Future<StudySessionState> build() async {
    _wordRepo = ref.watch(wordRepositoryProvider);
    _reviewRepo = ref.watch(reviewRepositoryProvider);
    _srsEngine = ref.watch(srsEngineProvider);
    return StudySessionState.initial;
  }

  Future<void> loadDeck(int deckId) async {
    state = const AsyncLoading();
    final words = await _wordRepo.fetchDueWordsByDeck(deckId, limit: 40);
    words.shuffle(Random());
    state = AsyncData(
      StudySessionState(
        words: words,
        index: 0,
        completed: 0,
        isLoading: false,
      ),
    );
  }

  Future<void> gradeCurrent(ReviewGrade grade, {int responseMs = 1200}) async {
    final currentState = state.value;
    if (currentState == null || currentState.isFinished) {
      return;
    }

    final word = currentState.current!;
    final now = DateTime.now();
    final baseCard = await _reviewRepo.findByWordId(word.id) ?? _reviewRepo.newCardForWord(word.id, now);

    final result = _srsEngine.grade(card: baseCard, grade: grade, now: now);
    await _reviewRepo.upsertCard(result.card);
    await _reviewRepo.addLog(
      ReviewLog(wordId: word.id, reviewedAt: now, grade: grade, responseMs: responseMs),
    );

    state = AsyncData(
      currentState.copyWith(
        index: currentState.index + 1,
        completed: currentState.completed + 1,
      ),
    );
  }
}

final studySessionProvider = AutoDisposeAsyncNotifierProvider<StudySessionController, StudySessionState>(
  StudySessionController.new,
);
