import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/pack_models.dart';

/// Thrown when a live evidence source cannot reach the network.
class EvidenceOfflineException implements Exception {
  final String message;
  const EvidenceOfflineException([this.message = 'no network']);
  @override
  String toString() => 'EvidenceOfflineException: $message';
}

/// Thrown when an upstream evidence API fails or returns an invalid payload.
class EvidenceFetchException implements Exception {
  final String message;
  const EvidenceFetchException(this.message);
  @override
  String toString() => 'EvidenceFetchException: $message';
}

/// Searches external reference, heritage, and scientific indexes and returns
/// verified verbatim excerpts.
abstract interface class EvidenceSource {
  Future<LiveResult> search(
    String query, {
    LiveScope scope = LiveScope.all,
    String? englishQuery,
  });
}

/// Loads bundled or persisted reviewed claim packs.
abstract interface class PackRepository {
  Future<List<Pack>> loadAll();
}

/// Translates Arabic scientific queries into editable English search terms.
abstract interface class LexiconRepository {
  Future<void> ensureLoaded();
  Translation translate(String input);
}
