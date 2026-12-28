import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/live_pipeline.dart' as pipeline;
import 'package:masader/domain/repositories.dart';
import 'package:masader/domain/text_clean.dart';
import 'package:masader/domain/tokenize.dart';
import 'package:masader/domain/wiki_parser.dart';

class _HttpStatusException implements Exception {
  final int statusCode;
  final String message;
  const _HttpStatusException(this.statusCode, this.message);
  @override
  String toString() => 'HTTP $statusCode: $message';
}

/// Concrete [EvidenceSource] backed by Arabic/English Wikipedia, Arabic
/// Wikisource, OpenAlex, Europe PMC, and Crossref.
class RemoteEvidenceSource implements EvidenceSource {
  const RemoteEvidenceSource();

  @override
  Future<LiveResult> search(
    String query, {
    LiveScope scope = LiveScope.all,
    String? englishQuery,
  }) =>
      LiveEngine.search(query, scope: scope, englishQuery: englishQuery);
}

class LiveEngine {
  static const String openAlexApiKey =
      String.fromEnvironment('OPENALEX_API_KEY');
  static const String contactEmail = String.fromEnvironment('CONTACT_EMAIL');

  static String get userAgent {
    if (contactEmail.isNotEmpty) {
      return 'masader/0.9 (Android; https://github.com/hamasa-lshmn/masader; mailto:$contactEmail)';
    }
    return 'masader/0.9 (Android; https://github.com/hamasa-lshmn/masader)';
  }

  static String normalizeDoi(String raw) => pipeline.normalizeDoi(raw);

  static String escapeEuropePmcQuery(String query) =>
      pipeline.escapeEuropePmcQuery(query);

  static ({bool isReview, bool isSystematicReview}) classifyReview({
    required List<String> pubTypes,
    required String title,
    required String abstractText,
  }) =>
      pipeline.classifyReview(
        pubTypes: pubTypes,
        title: title,
        abstractText: abstractText,
      );

  static String inspectCrossrefMessage(dynamic msg) =>
      pipeline.inspectCrossrefMessage(msg);

  static String pickQuote(String abstract, String query) =>
      pipeline.pickQuote(abstract, query);

  static Future<LiveResult> processCandidates({
    required List<LiveSource> europePmc,
    required List<LiveSource> openAlex,
    required String query,
    required Future<String> Function(String doi) verifyDoi,
    int maxVerify = 12,
    int concurrency = 5,
    String? dateOverride,
  }) =>
      pipeline.processLiveCandidates(
        europePmc: europePmc,
        openAlex: openAlex,
        query: query,
        verifyDoi: verifyDoi,
        maxVerify: maxVerify,
        concurrency: concurrency,
        dateOverride: dateOverride,
      );

  static Future<dynamic> _getJson(HttpClient client, String url) async {
    final req = await client.getUrl(Uri.parse(url));
    req.headers.set('User-Agent', userAgent);
    req.headers.set('Accept', 'application/json');
    final res = await req.close().timeout(const Duration(seconds: 20));
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode >= 400) {
      throw _HttpStatusException(res.statusCode, 'status ${res.statusCode}');
    }
    return jsonDecode(body);
  }

  static String str(dynamic v) => v == null ? '' : v.toString();

  static List<LiveSource> fromEuropePmc(dynamic json) {
    final out = <LiveSource>[];
    if (json is! Map) return out;
    final list = json['resultList'];
    if (list is! Map) return out;
    final items = list['result'];
    if (items is! List) return out;
    for (final it in items) {
      if (it is! Map) continue;
      final title = cleanText(str(it['title']));
      final abstract = cleanText(str(it['abstractText']));
      final doi = normalizeDoi(str(it['doi']));
      final journal = it['journalInfo'] is Map
          ? cleanText(str((it['journalInfo'] as Map)['journal'] is Map
              ? ((it['journalInfo'] as Map)['journal'] as Map)['title']
              : ''))
          : '';
      final types = <String>[];
      final pt = it['pubTypeList'];
      if (pt is Map && pt['pubType'] is List) {
        for (final t in pt['pubType'] as List) {
          types.add(str(t));
        }
      }
      final rev = classifyReview(
        pubTypes: types,
        title: title,
        abstractText: abstract,
      );
      out.add(LiveSource(
        title,
        journal,
        str(it['pubYear']),
        doi,
        abstract,
        rev.isReview,
        str(it['source']) == 'PPR',
        '',
        abstractText: abstract,
        isSystematicReview: rev.isSystematicReview,
      ));
    }
    return out;
  }

  static List<LiveSource> fromOpenAlex(dynamic json) {
    final out = <LiveSource>[];
    if (json is! Map) return out;
    final items = json['results'];
    if (items is! List) return out;
    for (final it in items) {
      if (it is! Map) continue;
      final title = cleanText(str(it['title']));
      final inv = it['abstract_inverted_index'];
      final buf = <int, String>{};
      if (inv is Map) {
        inv.forEach((word, positions) {
          if (positions is List) {
            for (final p in positions) {
              if (p is int) buf[p] = word.toString();
            }
          }
        });
      }
      final keys = buf.keys.toList()..sort();
      final abstract = cleanText(keys.map((k) => buf[k] ?? '').join(' '));
      final doi = normalizeDoi(str(it['doi']));
      final loc = it['primary_location'];
      var venue = '';
      if (loc is Map && loc['source'] is Map) {
        venue = cleanText(str((loc['source'] as Map)['display_name']));
      }
      final type = str(it['type']).toLowerCase();
      final rev = classifyReview(
        pubTypes: [type],
        title: title,
        abstractText: abstract,
      );
      out.add(LiveSource(
        title,
        venue,
        str(it['publication_year']),
        doi,
        abstract,
        rev.isReview,
        type == 'preprint',
        '',
        abstractText: abstract,
        isSystematicReview: rev.isSystematicReview,
        isRetracted: it['is_retracted'] == true,
      ));
    }
    return out;
  }

  static Future<String> _retractionCheck(HttpClient client, String doi) async {
    if (doi.isEmpty) return 'no doi';
    try {
      final params = <String, String>{};
      if (contactEmail.isNotEmpty) params['mailto'] = contactEmail;
      final uri = Uri.https(
        'api.crossref.org',
        '/works/$doi',
        params.isEmpty ? null : params,
      );
      final j = await _getJson(client, uri.toString());
      return inspectCrossrefMessage(j is Map ? j['message'] : null);
    } on _HttpStatusException catch (e) {
      if (e.statusCode == 404) return 'doi unresolved';
      return 'unverified';
    } on TimeoutException {
      return 'unverified';
    } on SocketException {
      return 'unverified';
    } catch (_) {
      return 'unverified';
    }
  }

  static String _mediaWikiUrl(String host, String query, {int limit = 5}) {
    return Uri.https(host, '/w/api.php', {
      'action': 'query',
      'generator': 'search',
      'gsrsearch': query,
      'gsrlimit': '$limit',
      'prop': 'extracts|info|revisions',
      'exintro': '1',
      'explaintext': '1',
      'exchars': '700',
      'inprop': 'url',
      'rvprop': 'timestamp',
      'format': 'json',
    }).toString();
  }

  static Future<LiveResult> search(
    String query, {
    LiveScope scope = LiveScope.all,
    String? englishQuery,
  }) async {
    final isAr = containsArabic(query);
    final academicQuery =
        (englishQuery != null && englishQuery.trim().isNotEmpty)
            ? englishQuery.trim()
            : query;
    final hasEnglishAcademic = !containsArabic(academicQuery);

    final wantWiki = scope == LiveScope.all ||
        scope == LiveScope.general ||
        scope == LiveScope.heritage;
    final wantWikisource =
        (scope == LiveScope.all || scope == LiveScope.heritage) && isAr;
    final wantOpenAlex = scope == LiveScope.all ||
        scope == LiveScope.general ||
        scope == LiveScope.academic;
    final wantEpmc = (scope == LiveScope.all || scope == LiveScope.academic) &&
        hasEnglishAcademic;

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      dynamic wikiJson;
      dynamic wikisourceJson;
      dynamic epmcJson;
      dynamic oaJson;
      final errors = <Object>[];
      final providers = <String>[];
      final jobs = <Future<void>>[];

      if (wantWiki) {
        final host = isAr ? 'ar.wikipedia.org' : 'en.wikipedia.org';
        providers.add(isAr ? 'ويكيبيديا العربية' : 'Wikipedia');
        jobs.add(_getJson(client, _mediaWikiUrl(host, query, limit: 6)).then(
          (v) => wikiJson = v,
          onError: (Object e) => errors.add(e),
        ));
      }
      if (wantWikisource) {
        providers.add('ويكي مصدر');
        jobs.add(
          _getJson(
            client,
            _mediaWikiUrl('ar.wikisource.org', query, limit: 4),
          ).then(
            (v) => wikisourceJson = v,
            onError: (Object e) => errors.add(e),
          ),
        );
      }
      if (wantOpenAlex) {
        final oaParams = <String, String>{
          'search': academicQuery,
          'filter': 'has_abstract:true,has_doi:true',
          'per-page': scope == LiveScope.academic ? '15' : '8',
        };
        if (openAlexApiKey.isNotEmpty) oaParams['api_key'] = openAlexApiKey;
        if (contactEmail.isNotEmpty) oaParams['mailto'] = contactEmail;
        final oaUrl =
            'https://api.openalex.org/works?${Uri(queryParameters: oaParams).query}';
        providers.add('OpenAlex');
        jobs.add(_getJson(client, oaUrl).then(
          (v) => oaJson = v,
          onError: (Object e) => errors.add(e),
        ));
      }
      if (wantEpmc) {
        final escaped = escapeEuropePmcQuery(academicQuery);
        final epmcUrl =
            'https://www.ebi.ac.uk/europepmc/webservices/rest/search?'
            '${Uri(queryParameters: {
              'query': '($escaped) AND HAS_ABSTRACT:y',
              'format': 'json',
              'resultType': 'core',
              'pageSize': '12',
            }).query}';
        providers.add('Europe PMC');
        jobs.add(_getJson(client, epmcUrl).then(
          (v) => epmcJson = v,
          onError: (Object e) => errors.add(e),
        ));
      }

      await Future.wait(jobs);

      final allNull = wikiJson == null &&
          wikisourceJson == null &&
          epmcJson == null &&
          oaJson == null;
      if (allNull) {
        if (errors.any((e) => e is SocketException)) {
          throw const EvidenceOfflineException('no network');
        }
        throw EvidenceFetchException('Search failed: $errors');
      }

      final wikiSources = wantWiki
          ? parseMediaWikiSearch(
              wikiJson,
              query: query,
              journal: isAr ? 'ويكيبيديا العربية' : 'Wikipedia',
              sourceKind: 'encyclopedia',
            )
          : const <LiveSource>[];
      final heritageSources = wantWikisource
          ? parseMediaWikiSearch(
              wikisourceJson,
              query: query,
              journal: 'ويكي مصدر (نص أصلي)',
              sourceKind: 'primary_text',
            )
          : const <LiveSource>[];

      final academicResult = (wantEpmc || wantOpenAlex)
          ? await processCandidates(
              europePmc: fromEuropePmc(epmcJson),
              openAlex: fromOpenAlex(oaJson),
              query: academicQuery,
              verifyDoi: (doi) => _retractionCheck(client, doi),
            )
          : LiveResult(const [], const LiveGap(0, 0, 0, 0, 0), _today());

      final combined = <LiveSource>[
        if (scope == LiveScope.heritage) ...heritageSources,
        if (scope == LiveScope.general) ...wikiSources,
        if (scope == LiveScope.all) ...[
          ...wikiSources.take(4),
          ...heritageSources.take(3),
          ...academicResult.sources,
        ] else if (scope == LiveScope.heritage) ...[
          ...wikiSources.take(3),
        ] else if (scope == LiveScope.general) ...[
          ...academicResult.sources.take(5),
        ] else ...[
          ...academicResult.sources,
        ],
      ];

      final g = academicResult.gap;
      return LiveResult(
        combined,
        LiveGap(
          combined.length,
          g.droppedNoAbstract,
          g.droppedDoi,
          g.droppedRetracted,
          g.reviews,
        ),
        academicResult.date,
        searchedProviders: providers,
      );
    } finally {
      client.close(force: true);
    }
  }

  static String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
