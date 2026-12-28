import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:masader/application/providers.dart';
import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/repositories.dart';

enum LiveErrorKind { none, offline, failed }

class LiveState {
  final bool loading;
  final LiveErrorKind error;
  final LiveResult? result;
  final String englishQuery;
  final List<String> unknownWords;
  final bool showEnglishStep;

  const LiveState({
    this.loading = false,
    this.error = LiveErrorKind.none,
    this.result,
    this.englishQuery = '',
    this.unknownWords = const [],
    this.showEnglishStep = false,
  });

  LiveState copyWith({
    bool? loading,
    LiveErrorKind? error,
    LiveResult? result,
    bool clearResult = false,
    String? englishQuery,
    List<String>? unknownWords,
    bool? showEnglishStep,
  }) {
    return LiveState(
      loading: loading ?? this.loading,
      error: error ?? this.error,
      result: clearResult ? null : (result ?? this.result),
      englishQuery: englishQuery ?? this.englishQuery,
      unknownWords: unknownWords ?? this.unknownWords,
      showEnglishStep: showEnglishStep ?? this.showEnglishStep,
    );
  }
}

class LiveController extends Notifier<LiveState> {
  int _searchGen = 0;

  @override
  LiveState build() => const LiveState();

  Future<void> preloadLexicon() async {
    try {
      await ref.read(lexiconRepositoryProvider).ensureLoaded();
    } catch (_) {
      // Lexicon load failures are handled again on submit.
    }
  }

  void setEnglishQuery(String value) {
    state = state.copyWith(englishQuery: value);
  }

  void dismissEnglishStep() {
    _searchGen++;
    state = state.copyWith(showEnglishStep: false);
  }

  Future<void> submitRawQuery(String raw) async {
    if (state.loading) return;
    final typed = raw.trim();
    if (typed.isEmpty) return;

    final lexicon = ref.read(lexiconRepositoryProvider);
    await lexicon.ensureLoaded();
    final t = lexicon.translate(typed);
    if (t.wasArabic) {
      state = state.copyWith(
        englishQuery: t.english,
        unknownWords: t.unknown,
        showEnglishStep: true,
        clearResult: true,
        error: LiveErrorKind.none,
      );
      return;
    }
    await runEnglishQuery(t.english);
  }

  Future<void> runEnglishQuery(String query) async {
    if (state.loading) return;
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final gen = ++_searchGen;

    state = state.copyWith(
      loading: true,
      error: LiveErrorKind.none,
      clearResult: true,
      showEnglishStep: false,
      englishQuery: trimmed,
    );

    try {
      final result = await ref.read(evidenceSourceProvider).search(trimmed);
      if (gen != _searchGen) return;
      state = state.copyWith(
        loading: false,
        result: result,
        error: LiveErrorKind.none,
      );
    } on EvidenceOfflineException {
      if (gen != _searchGen) return;
      state = state.copyWith(
        loading: false,
        error: LiveErrorKind.offline,
      );
    } catch (_) {
      if (gen != _searchGen) return;
      state = state.copyWith(
        loading: false,
        error: LiveErrorKind.failed,
      );
    }
  }
}
