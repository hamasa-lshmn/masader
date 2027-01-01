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
  final LiveScope scope;
  final List<String> recentQueries;

  const LiveState({
    this.loading = false,
    this.error = LiveErrorKind.none,
    this.result,
    this.englishQuery = '',
    this.unknownWords = const [],
    this.showEnglishStep = false,
    this.scope = LiveScope.all,
    this.recentQueries = const [],
  });

  LiveState copyWith({
    bool? loading,
    LiveErrorKind? error,
    LiveResult? result,
    bool clearResult = false,
    String? englishQuery,
    List<String>? unknownWords,
    bool? showEnglishStep,
    LiveScope? scope,
    List<String>? recentQueries,
  }) {
    return LiveState(
      loading: loading ?? this.loading,
      error: error ?? this.error,
      result: clearResult ? null : (result ?? this.result),
      englishQuery: englishQuery ?? this.englishQuery,
      unknownWords: unknownWords ?? this.unknownWords,
      showEnglishStep: showEnglishStep ?? this.showEnglishStep,
      scope: scope ?? this.scope,
      recentQueries: recentQueries ?? this.recentQueries,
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

  void setScope(LiveScope scope) {
    state = state.copyWith(scope: scope, showEnglishStep: false);
  }

  void setEnglishQuery(String value) {
    state = state.copyWith(englishQuery: value);
  }

  void dismissEnglishStep() {
    _searchGen++;
    state = state.copyWith(showEnglishStep: false);
  }

  List<String> _withRecent(String query) {
    final next = <String>[
      query,
      for (final q in state.recentQueries)
        if (q != query) q,
    ];
    return next.length > 6 ? next.sublist(0, 6) : next;
  }

  Future<void> submitRawQuery(String raw) async {
    if (state.loading) return;
    final typed = raw.trim();
    if (typed.isEmpty) return;

    final lexicon = ref.read(lexiconRepositoryProvider);
    await lexicon.ensureLoaded();
    final t = lexicon.translate(typed);

    // Only pause for editable English translation when the user explicitly chose
    // the academic-papers-only scope on an Arabic query. In all other scopes
    // (All, History/Literature/Media, Hadith/Arabic/Heritage), search Arabic directly!
    if (t.wasArabic && state.scope == LiveScope.academic) {
      state = state.copyWith(
        englishQuery: t.english,
        unknownWords: t.unknown,
        showEnglishStep: true,
        clearResult: true,
        error: LiveErrorKind.none,
        recentQueries: _withRecent(typed),
      );
      return;
    }

    await _execute(
      typed,
      scope: state.scope,
      englishQuery: (t.wasArabic && t.english.trim().isNotEmpty)
          ? t.english.trim()
          : null,
    );
  }

  Future<void> runEnglishQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    await _execute(trimmed, scope: state.scope, englishQuery: trimmed);
  }

  Future<void> _execute(
    String query, {
    required LiveScope scope,
    String? englishQuery,
  }) async {
    if (state.loading) return;
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final gen = ++_searchGen;

    state = state.copyWith(
      loading: true,
      error: LiveErrorKind.none,
      clearResult: true,
      showEnglishStep: false,
      englishQuery: englishQuery ?? trimmed,
      recentQueries: _withRecent(trimmed),
    );

    try {
      final result = await ref
          .read(evidenceSourceProvider)
          .search(trimmed, scope: scope, englishQuery: englishQuery);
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
