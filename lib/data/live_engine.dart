import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/live_pipeline.dart' as pipeline;
import 'package:masader/domain/repositories.dart';
import 'package:masader/domain/specialized_parsers.dart';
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

  static String mediaWikiExtractUrl(String host, String query, {int limit = 6}) =>
      Uri.https(host, '/w/api.php', {
        'action': 'query',
        'generator': 'search',
        'gsrsearch': query,
        'gsrlimit': '$limit',
        'prop': 'extracts|info|revisions',
        'exintro': '1',
        'explaintext': '1',
        'exchars': '700',
        'exlimit': 'max',
        'redirects': '1',
        'inprop': 'url',
        'rvprop': 'timestamp',
        'format': 'json',
      }).toString();

  static String mediaWikiListSearchUrl(String host, String query, {int limit = 5}) =>
      Uri.https(host, '/w/api.php', {
        'action': 'query',
        'list': 'search',
        'srsearch': query,
        'srlimit': '$limit',
        'srprop': 'snippet|timestamp',
        'utf8': '1',
        'format': 'json',
      }).toString();

  static String wikidataUrl(String query, {required bool arabic, int limit = 4}) {
    final lang = arabic ? 'ar' : 'en';
    return Uri.https('www.wikidata.org', '/w/api.php', {
      'action': 'wbsearchentities',
      'search': query,
      'language': lang,
      'uselang': lang,
      'limit': '$limit',
      'format': 'json',
    }).toString();
  }

  static Future<LiveResult> search(
    String query, {
    LiveScope scope = LiveScope.all,
    String? englishQuery,
  }) async {
    final isAr = containsArabic(query);
    final hasTranslatedEn = englishQuery != null &&
        englishQuery.trim().isNotEmpty &&
        !containsArabic(englishQuery);
    final academicQuery = hasTranslatedEn ? englishQuery.trim() : query;
    final hasEnglishAcademic = !containsArabic(academicQuery);
    final intent = detectQueryIntent(query, hasTranslatedScience: isAr && hasTranslatedEn);

    final wantWiki = scope != LiveScope.academic;
    final wantWikidata = scope == LiveScope.all || scope == LiveScope.general;
    final wantHadith = isAr &&
        (scope == LiveScope.heritage ||
            (scope == LiveScope.all && intent == QueryIntent.hadith));
    final wantWiktionary = isAr &&
        (scope == LiveScope.heritage ||
            (scope == LiveScope.general && intent == QueryIntent.language) ||
            (scope == LiveScope.all && intent == QueryIntent.language));
    final wantWikisource = isAr &&
        (scope == LiveScope.heritage ||
            scope == LiveScope.general ||
            (scope == LiveScope.all &&
                (intent == QueryIntent.hadith ||
                    intent == QueryIntent.language ||
                    intent == QueryIntent.mediaOrArts)));
    final wantAcademic = scope == LiveScope.academic ||
        (scope == LiveScope.all &&
            hasEnglishAcademic &&
            intent != QueryIntent.hadith &&
            intent != QueryIntent.language);

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      dynamic wikiJson, wikidataJson, wikisourceJson, wiktionaryJson;
      dynamic hdithJson, dorarJson, epmcJson, oaJson;
      final errors = <Object>[];
      final providers = <String>[];
      final jobs = <Future<void>>[];

      void fetch(String label, String url, void Function(dynamic) onData) {
        providers.add(label);
        jobs.add(_getJson(client, url).then(onData, onError: (Object e) => errors.add(e)));
      }

      if (wantHadith) {
        final hq = cleanHadithQuery(query);
        fetch(
          'الدرر السنية (Dorar)',
          Uri.https('hdith.com', '/api/v1/hadiths/check', {'q': hq}).toString(),
          (v) => dorarJson = v,
        );
        fetch(
          'موسوعة الحديث (hdith.com)',
          Uri.https('hdith.com', '/api/v1/hadiths/search', {'q': hq, 'per_page': '5'}).toString(),
          (v) => hdithJson = v,
        );
      }
      if (wantWiktionary) {
        fetch('ويكاموس العربي', mediaWikiListSearchUrl('ar.wiktionary.org', query, limit: 4),
            (v) => wiktionaryJson = v);
      }
      if (wantWiki) {
        final host = isAr ? 'ar.wikipedia.org' : 'en.wikipedia.org';
        fetch(isAr ? 'ويكيبيديا العربية' : 'Wikipedia', mediaWikiExtractUrl(host, query),
            (v) => wikiJson = v);
      }
      if (wantWikidata) {
        fetch(isAr ? 'ويكي بيانات' : 'Wikidata', wikidataUrl(query, arabic: isAr),
            (v) => wikidataJson = v);
      }
      if (wantWikisource) {
        fetch('ويكي مصدر', mediaWikiListSearchUrl('ar.wikisource.org', query, limit: 4),
            (v) => wikisourceJson = v);
      }
      if (wantAcademic) {
        final oaParams = <String, String>{
          'search': academicQuery,
          'filter': 'has_abstract:true,has_doi:true',
          'per-page': scope == LiveScope.academic ? '15' : '8',
          if (openAlexApiKey.isNotEmpty) 'api_key': openAlexApiKey,
          if (contactEmail.isNotEmpty) 'mailto': contactEmail,
        };
        fetch('OpenAlex', 'https://api.openalex.org/works?${Uri(queryParameters: oaParams).query}',
            (v) => oaJson = v);
        if (hasEnglishAcademic) {
          final escaped = escapeEuropePmcQuery(academicQuery);
          fetch(
            'Europe PMC',
            'https://www.ebi.ac.uk/europepmc/webservices/rest/search?${Uri(queryParameters: {
              'query': '($escaped) AND HAS_ABSTRACT:y',
              'format': 'json',
              'resultType': 'core',
              'pageSize': '12',
            }).query}',
            (v) => epmcJson = v,
          );
        }
      }

      await Future.wait(jobs);

      if ([wikiJson, wikidataJson, wikisourceJson, wiktionaryJson, hdithJson, dorarJson, epmcJson, oaJson]
          .every((v) => v == null)) {
        if (errors.any((e) => e is SocketException)) {
          throw const EvidenceOfflineException('no network');
        }
        throw EvidenceFetchException('Search failed: $errors');
      }

      final dorarSources = wantHadith ? parseHdithVerdictCheck(dorarJson) : const <LiveSource>[];
      final hdithSources = wantHadith ? parseHdithSearch(hdithJson) : const <LiveSource>[];
      final wiktionarySources = wantWiktionary
          ? parseMediaWikiListSearch(wiktionaryJson,
              host: 'ar.wiktionary.org', journal: 'ويكاموس العربي (معجم ولغة)', sourceKind: 'lexicon')
          : const <LiveSource>[];
      final wikiSources = wantWiki
          ? parseMediaWikiSearch(wikiJson,
              query: query,
              journal: isAr ? 'ويكيبيديا العربية' : 'Wikipedia',
              sourceKind: 'encyclopedia')
          : const <LiveSource>[];
      final wikidataSources =
          wantWikidata ? parseWikidataSearch(wikidataJson, arabic: isAr) : const <LiveSource>[];
      final heritageSources = wantWikisource
          ? parseMediaWikiListSearch(wikisourceJson,
              host: 'ar.wikisource.org', journal: 'ويكي مصدر (نص أصلي)', sourceKind: 'primary_text')
          : const <LiveSource>[];

      final academicResult = wantAcademic
          ? await processCandidates(
              europePmc: fromEuropePmc(epmcJson),
              openAlex: fromOpenAlex(oaJson),
              query: academicQuery,
              verifyDoi: (doi) => _retractionCheck(client, doi),
            )
          : LiveResult(const [], const LiveGap(0, 0, 0, 0, 0), _today());

      final combined = <LiveSource>[];
      if (scope == LiveScope.academic) {
        combined.addAll(academicResult.sources);
      } else if (scope == LiveScope.heritage || intent == QueryIntent.hadith) {
        combined
          ..addAll(dorarSources.take(3))
          ..addAll(hdithSources.take(4))
          ..addAll(wiktionarySources.take(3))
          ..addAll(heritageSources.take(3))
          ..addAll(wikiSources.take(3));
      } else if (intent == QueryIntent.language) {
        combined
          ..addAll(wiktionarySources.take(4))
          ..addAll(wikiSources.take(4))
          ..addAll(heritageSources.take(2))
          ..addAll(wikidataSources.take(2));
      } else if (scope == LiveScope.general) {
        combined
          ..addAll(wikiSources.take(5))
          ..addAll(wikidataSources.take(3))
          ..addAll(heritageSources.take(2))
          ..addAll(wiktionarySources.take(2));
      } else if (intent == QueryIntent.science && academicResult.sources.isNotEmpty) {
        combined
          ..addAll(academicResult.sources.take(6))
          ..addAll(wikiSources.take(4))
          ..addAll(wikidataSources.take(2));
      } else {
        combined
          ..addAll(wikiSources.take(5))
          ..addAll(wikidataSources.take(3))
          ..addAll(heritageSources.take(2))
          ..addAll(academicResult.sources.take(5));
      }

      final g = academicResult.gap;
      return LiveResult(
        combined,
        LiveGap(combined.length, g.droppedNoAbstract, g.droppedDoi, g.droppedRetracted, g.reviews),
        academicResult.date,
        searchedProviders: providers,
        scope: scope,
        summary: buildExtractiveSummary(combined, query),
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
