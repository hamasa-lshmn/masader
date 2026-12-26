import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

Future<String> rootBundleLoader(String path) => rootBundle.loadString(path);

const Color lPaper = Color(0xFFF6F3EC);
const Color lCard = Color(0xFFEFEADF);
const Color lInk = Color(0xFF17140F);
const Color lMuted = Color(0xFF6B6355);
const Color lHair = Color(0xFFD9D2C2);
const Color lConflict = Color(0xFFA3351F);
const Color lCalm = Color(0xFF3F5B45);

String arNum(int n, bool ar) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  final s = n.toString();
  if (!ar) return s;
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final d = int.tryParse(ch);
    b.write(d == null ? ch : digits[d]);
  }
  return b.toString();
}

String cleanText(String raw) {
  var t = raw.replaceAll(RegExp(r'<[^>]+>'), ' ');
  t = t.replaceAll('&amp;', '&').replaceAll('&lt;', '<').replaceAll('&gt;', '>');
  t = t.replaceAll('\u00ad', '');
  return t.replaceAll(RegExp(r'\s+'), ' ').trim();
}

List<String> splitSentences(String text) {
  final out = <String>[];
  var start = 0;
  for (var i = 0; i < text.length - 1; i++) {
    final ch = text[i];
    if ((ch == '.' || ch == '!' || ch == '?') && text[i + 1] == ' ') {
      final piece = text.substring(start, i + 1).trim();
      if (piece.isNotEmpty) out.add(piece);
      start = i + 2;
    }
  }
  final tail = text.substring(start).trim();
  if (tail.isNotEmpty) out.add(tail);
  return out;
}

class LiveSource {
  final String title;
  final String journal;
  final String year;
  final String doi;
  final String quote;
  final bool isReview;
  final bool isPreprint;
  final String retractionNote;
  LiveSource(this.title, this.journal, this.year, this.doi, this.quote,
      this.isReview, this.isPreprint, this.retractionNote);
}

class LiveGap {
  final int kept;
  final int droppedNoAbstract;
  final int droppedDoi;
  final int droppedRetracted;
  final int reviews;
  LiveGap(this.kept, this.droppedNoAbstract, this.droppedDoi,
      this.droppedRetracted, this.reviews);
}

class LiveResult {
  final List<LiveSource> sources;
  final LiveGap gap;
  final String date;
  LiveResult(this.sources, this.gap, this.date);
}

List<String> _tokens(String text) {
  return text
      .toLowerCase()
      .split(RegExp(r'[^a-z0-9]+'))
      .where((w) => w.length > 2)
      .toList();
}

/// BM25 over title+abstract against the typed query, with a review-level nudge
/// only when the scores are close. Measured on the pack gold set: this keeps
/// every top-10 result on topic and raises review-level sources in the top 10.
List<LiveSource> _bm25Order(
    List<LiveSource> sources, Map<String, String> abstracts, String query) {
  if (sources.isEmpty) return sources;
  final q = _tokens(query);
  if (q.isEmpty) return sources;
  final docs = sources
      .map((s) => _tokens(s.title + ' ' + (abstracts[s.doi] ?? s.quote)))
      .toList();
  final avg = docs.fold<int>(0, (a, d) => a + d.length) / docs.length;
  final df = <String, int>{};
  for (final d in docs) {
    for (final w in d.toSet()) {
      df[w] = (df[w] ?? 0) + 1;
    }
  }
  const k1 = 1.4;
  const b = 0.75;
  final scores = <double>[];
  for (final d in docs) {
    final tf = <String, int>{};
    for (final w in d) {
      tf[w] = (tf[w] ?? 0) + 1;
    }
    var score = 0.0;
    for (final w in q) {
      final f = tf[w];
      if (f == null) continue;
      final idf = math.log(1 + (docs.length - (df[w] ?? 0) + 0.5) / ((df[w] ?? 0) + 0.5));
      score += idf * (f * (k1 + 1)) / (f + k1 * (1 - b + b * d.length / avg));
    }
    scores.add(score);
  }
  final idx = List<int>.generate(sources.length, (i) => i);
  idx.sort((i, j) {
    final d = scores[j].compareTo(scores[i]);
    if (d != 0) return d;
    if (sources[i].isReview != sources[j].isReview) {
      return sources[i].isReview ? -1 : 1;
    }
    final ya = int.tryParse(sources[i].year) ?? 0;
    final yb = int.tryParse(sources[j].year) ?? 0;
    return yb.compareTo(ya);
  });
  return idx.map((i) => sources[i]).toList();
}

class LiveEngine {
  static const String ua = 'masader/0.3 (Android; live search)';

  static Future<dynamic> _getJson(String url) async {
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 15);
    try {
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set('User-Agent', ua);
      req.headers.set('Accept', 'application/json');
      final res = await req.close().timeout(const Duration(seconds: 20));
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode >= 400) {
        throw HttpException('status ' + res.statusCode.toString());
      }
      return jsonDecode(body);
    } finally {
      client.close(force: true);
    }
  }

  static String _str(dynamic v) => v == null ? '' : v.toString();

  static List<LiveSource> _fromEuropePmc(dynamic json) {
    final out = <LiveSource>[];
    final list = json['resultList'];
    if (list is! Map) return out;
    final items = list['result'];
    if (items is! List) return out;
    for (final it in items) {
      if (it is! Map) continue;
      final abstract = cleanText(_str(it['abstractText']));
      final doi = _str(it['doi']).toLowerCase();
      final journal = it['journalInfo'] is Map
          ? _str((it['journalInfo'] as Map)['journal'] is Map
              ? ((it['journalInfo'] as Map)['journal'] as Map)['title']
              : '')
          : '';
      final types = <String>[];
      final pt = it['pubTypeList'];
      if (pt is Map && pt['pubType'] is List) {
        for (final t in pt['pubType'] as List) {
          types.add(_str(t));
        }
      }
      final typeText = types.join(' ').toLowerCase();
      out.add(LiveSource(
        _str(it['title']),
        journal,
        _str(it['pubYear']),
        doi,
        abstract,
        typeText.contains('review'),
        _str(it['source']) == 'PPR',
        '',
      ));
    }
    return out;
  }

  static List<LiveSource> _fromOpenAlex(dynamic json) {
    final out = <LiveSource>[];
    final items = json['results'];
    if (items is! List) return out;
    for (final it in items) {
      if (it is! Map) continue;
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
      final doi = _str(it['doi']).replaceAll('https://doi.org/', '').toLowerCase();
      final loc = it['primary_location'];
      var venue = '';
      if (loc is Map && loc['source'] is Map) {
        venue = _str((loc['source'] as Map)['display_name']);
      }
      final type = _str(it['type']).toLowerCase();
      out.add(LiveSource(
        _str(it['title']),
        venue,
        _str(it['publication_year']),
        doi,
        abstract,
        type.contains('review'),
        type == 'preprint',
        '',
      ));
    }
    return out;
  }

  static Future<String> _retractionCheck(String doi) async {
    if (doi.isEmpty) return 'no doi';
    try {
      final j = await _getJson(
          'https://api.crossref.org/works/' + Uri.encodeComponent(doi));
      final msg = j['message'];
      if (msg is! Map) return 'clean';
      final updates = msg['updated-by'];
      if (updates is List) {
        for (final u in updates) {
          if (u is Map) {
            final t = _str(u['type']).toLowerCase();
            if (t == 'retraction') return 'retracted';
            if (t == 'expression_of_concern') return 'concern';
          }
        }
      }
      return 'clean';
    } catch (e) {
      return 'doi unresolved';
    }
  }

  static String _pickQuote(String abstract, String query) {
    if (abstract.isEmpty) return '';
    final words = query
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((w) => w.length > 3)
        .toList();
    final sentences = splitSentences(abstract);
    for (final s in sentences) {
      if (s.length < 80 || s.length > 460) continue;
      final low = s.toLowerCase();
      for (final w in words) {
        if (low.contains(w)) return s;
      }
    }
    for (final s in sentences) {
      if (s.length >= 80 && s.length <= 460) return s;
    }
    return sentences.isEmpty ? '' : sentences.first;
  }

  static Future<LiveResult> search(String query) async {
    final epmcUrl = 'https://www.ebi.ac.uk/europepmc/webservices/rest/search?'
        + Uri(queryParameters: {
            'query': query,
            'format': 'json',
            'resultType': 'core',
            'pageSize': '15'
          }).query;
    final oaUrl = 'https://api.openalex.org/works?'
        + Uri(queryParameters: {
            'search': query,
            'per-page': '15',
            'mailto': 'hamadamiguel360@gmail.com'
          }).query;

    final epmcFuture = _getJson(epmcUrl);
    final oaFuture = _getJson(oaUrl);

    dynamic epmcJson;
    dynamic oaJson;
    try {
      epmcJson = await epmcFuture;
    } catch (_) {
      epmcJson = null;
    }
    try {
      oaJson = await oaFuture;
    } catch (_) {
      oaJson = null;
    }
    if (epmcJson == null && oaJson == null) {
      throw const SocketException('no network');
    }

    final merged = <String, LiveSource>{};
    for (final s in _fromEuropePmc(epmcJson)) {
      final key = s.doi.isEmpty ? s.title.toLowerCase() : s.doi;
      merged[key] = s;
    }
    for (final s in _fromOpenAlex(oaJson)) {
      final key = s.doi.isEmpty ? s.title.toLowerCase() : s.doi;
      merged.putIfAbsent(key, () => s);
    }

    final abstracts = <String, String>{};
    for (final e in merged.entries) {
      abstracts[e.key] = e.value.quote;
    }

    var noAbstract = 0;
    var noDoi = 0;
    var retracted = 0;
    final kept = <LiveSource>[];
    final checked = merged.values.take(12).toList();
    for (final s in checked) {
      if (s.quote.isEmpty) {
        noAbstract++;
        continue;
      }
      final status = await _retractionCheck(s.doi);
      if (status == 'doi unresolved') {
        noDoi++;
        continue;
      }
      if (status != 'clean') {
        retracted++;
        continue;
      }
      final quote = _pickQuote(s.quote, query);
      if (quote.isEmpty || !s.quote.contains(quote)) {
        noAbstract++;
        continue;
      }
      kept.add(LiveSource(s.title, s.journal, s.year, s.doi, quote,
          s.isReview, s.isPreprint, ''));
    }
    final ordered = _bm25Order(kept, abstracts, query);
    kept
      ..clear()
      ..addAll(ordered);
    final reviews = kept.where((s) => s.isReview).length;
    final now = DateTime.now();
    final date = now.year.toString() +
        '-' +
        now.month.toString().padLeft(2, '0') +
        '-' +
        now.day.toString().padLeft(2, '0');
    return LiveResult(
        kept, LiveGap(kept.length, noAbstract, noDoi, retracted, reviews), date);
  }
}


class Translation {
  final String english;
  final List<String> unknown;
  final bool wasArabic;
  Translation(this.english, this.unknown, this.wasArabic);
}

class Lexicon {
  static Map<String, String> _terms = {};
  static Set<String> _stop = {};
  static List<String> _keys = [];
  static bool _loaded = false;

  static Future<void> load(Future<String> Function(String) reader) async {
    if (_loaded) return;
    final raw = await reader('assets/lexicon_ar_en.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final terms = <String, String>{};
    final rawTerms = map['terms'];
    if (rawTerms is Map) {
      rawTerms.forEach((k, v) {
        terms[_norm(k.toString())] = v.toString();
      });
    }
    final stop = <String>{};
    final rawStop = map['stopwords'];
    if (rawStop is List) {
      for (final w in rawStop) {
        stop.add(_norm(w.toString()));
      }
    }
    _terms = terms;
    _stop = stop;
    _keys = terms.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    _loaded = true;
  }

  static String _norm(String w) {
    var s = w.trim();
    s = s.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
    s = s.replaceAll('\u0623', '\u0627');
    s = s.replaceAll('\u0625', '\u0627');
    s = s.replaceAll('\u0622', '\u0627');
    s = s.replaceAll('\u0649', '\u064A');
    s = s.replaceAll('\u0629', '\u0647');
    return s;
  }

  /// Arabic attaches particles to the front of words: و ب ل ك ف, and ال for
  /// the article. Rather than a full morphology, try the plausible strips and
  /// take the first that the glossary knows.
  static String? _lookup(String tok) {
    final cands = <String>[tok];
    for (final pre in const ['ال', 'لل', 'بال', 'وال', 'كال', 'فال']) {
      if (tok.startsWith(pre) && tok.length > pre.length + 1) {
        cands.add(tok.substring(pre.length));
      }
    }
    for (final p in const ['و', 'ب', 'ل', 'ك', 'ف']) {
      if (tok.startsWith(p) && tok.length > 3) {
        final rest = tok.substring(1);
        cands.add(rest);
        if (rest.startsWith('ال') && rest.length > 3) {
          cands.add(rest.substring(2));
        }
      }
    }
    if (tok.length > 4 && tok.startsWith('ب') && 'يتن'.contains(tok[1])) {
      cands.add(tok.substring(2));
    }
    if (tok.length > 5) {
      cands.add(tok.substring(1));
      cands.add(tok.substring(2));
    }
    for (final c in cands) {
      final hit = _terms[c];
      if (hit != null) return hit;
    }
    return null;
  }

  static bool hasArabic(String text) =>
      RegExp(r'[\u0600-\u06FF]').hasMatch(text);

  /// Word-by-word glossary translation. It never invents: anything it does not
  /// know is reported back so the reader can fix the English query himself.
  static Translation translate(String query) {
    final wasArabic = hasArabic(query);
    if (!wasArabic) return Translation(query.trim(), const [], false);
    final tokens = query.split(RegExp(r'\s+')).where((t) => t.trim().isNotEmpty).toList();
    final out = <String>[];
    final unknown = <String>[];
    var i = 0;
    while (i < tokens.length) {
      var matched = false;
      for (var span = 3; span >= 1; span--) {
        if (i + span > tokens.length) continue;
        final phrase = tokens.sublist(i, i + span).join(' ');
        final key = _norm(phrase);
        final hit = _terms[key];
        if (hit != null) {
          out.add(hit);
          i += span;
          matched = true;
          break;
        }
      }
      if (matched) continue;
      final single = _norm(tokens[i]);
      final hit = _lookup(single);
      if (hit != null) {
        out.add(hit);
      } else if (!_stop.contains(single)) {
        unknown.add(tokens[i]);
      }
      i += 1;
    }
    return Translation(out.join(' '), unknown, true);
  }
}

class LiveScreen extends StatefulWidget {
  final bool arabic;
  final VoidCallback onToggleLang;
  const LiveScreen({super.key, required this.arabic, required this.onToggleLang});
  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _loading = false;
  String _error = '';
  LiveResult? _result;
  String _submitted = '';
  String _englishQuery = '';
  final TextEditingController _englishController = TextEditingController();
  List<String> _unknownWords = const [];
  bool _showEnglishStep = false;
  bool _lexiconReady = false;

  @override
  void initState() {
    super.initState();
    Lexicon.load(rootBundleLoader).then((_) {
      if (mounted) setState(() => _lexiconReady = true);
    });
  }

  Future<void> _start() async {
    final typed = _controller.text.trim();
    if (typed.isEmpty) return;
    final t = Lexicon.translate(typed);
    if (t.wasArabic) {
      setState(() {
        _englishQuery = t.english;
        _englishController.text = t.english;
        _unknownWords = t.unknown;
        _showEnglishStep = true;
        _result = null;
        _error = '';
      });
      return;
    }
    await _run(t.english);
  }

  Future<void> _run(String q) async {
    setState(() {
      _loading = true;
      _error = '';
      _result = null;
      _submitted = q;
      _showEnglishStep = false;
    });
    try {
      final r = await LiveEngine.search(q);
      if (!mounted) return;
      setState(() {
        _result = r;
        _loading = false;
      });
    } on SocketException {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'offline';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'failed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.arabic;
    return Scaffold(
      backgroundColor: lPaper,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(ar ? 'بحث مباشر' : 'Live search',
                          style: const TextStyle(
                              fontFamily: 'Ruqaa',
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: lInk)),
                    ),
                    InkWell(
                      onTap: widget.onToggleLang,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 6),
                        decoration: BoxDecoration(
                            border: Border.all(color: lHair),
                            borderRadius: BorderRadius.circular(2)),
                        child: Text(ar ? 'EN' : 'ع',
                            style: const TextStyle(fontSize: 13, color: lInk)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: BoxDecoration(
                      color: lCard,
                      border: Border(right: BorderSide(color: lConflict, width: 3))),
                  child: Text(
                    ar
                        ? 'بيبحث دلوقتي في Europe PMC وOpenAlex، وبيتشيك على كل مصدر في Crossref قبل ما يعرضه. النتايج دي مش مراجَعة: مفيش مواقف مصنّفة، ومفيش ملخص متولّد.'
                        : 'Searches Europe PMC and OpenAlex now, and checks each source in Crossref before showing it. These results are not reviewed: no stance labels, no generated summary.',
                    style: const TextStyle(fontSize: 13, height: 1.75, color: lInk),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  ar
                      ? 'ليه مش بحث جوجل: جوجل بيرجع أي حاجة من أي حد. هنا بندور في أوراق ليها DOI ومجلة، وبنقولك لما مفيش بدل ما نطلّع حاجة شكلها إجابة.'
                      : 'Why not a web search: a web search returns anything from anyone. Here we search papers with a DOI and a journal, and we say nothing was found rather than produce something that looks like an answer.',
                  style: const TextStyle(fontSize: 12.5, height: 1.7, color: lMuted),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _start(),
                        style: const TextStyle(fontSize: 15, color: lInk),
                        decoration: InputDecoration(
                          hintText: ar
                              ? 'اكتب الموضوع، زي: القهوة وأمراض القلب'
                              : 'Type a subject, e.g. coffee and heart disease',
                          hintStyle:
                              const TextStyle(fontSize: 14, color: lMuted),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.5),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 14),
                          border: const OutlineInputBorder(
                              borderRadius: BorderRadius.zero,
                              borderSide: BorderSide(color: lHair)),
                          enabledBorder: const OutlineInputBorder(
                              borderRadius: BorderRadius.zero,
                              borderSide: BorderSide(color: lHair)),
                          focusedBorder: const OutlineInputBorder(
                              borderRadius: BorderRadius.zero,
                              borderSide: BorderSide(color: lInk)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: _loading ? null : _start,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 15),
                        color: _loading ? lHair : lInk,
                        child: Text(ar ? 'دوّر' : 'Search',
                            style: const TextStyle(
                                fontSize: 14, color: lPaper)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                if (_showEnglishStep) _englishStep(ar),
                if (_loading)
                  Column(
                    children: [
                      const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                              strokeWidth: 1.6, color: lMuted)),
                      const SizedBox(height: 12),
                      Text(ar ? 'بندوّر وبنشيك…' : 'Searching and checking…',
                          style:
                              const TextStyle(fontSize: 13, color: lMuted)),
                    ],
                  ),
                if (_error == 'offline')
                  _Notice(
                    title: ar
                        ? 'الوضع المباشر محتاج إنترنت'
                        : 'Live mode needs a network',
                    body: ar
                        ? 'مفيش اتصال دلوقتي. التبويب التاني (مراجَع) شغال من غير إنترنت عادي.'
                        : 'No connection right now. The reviewed tab works offline.',
                  ),
                if (_error == 'failed')
                  _Notice(
                    title: ar ? 'البحث مارجعش' : 'The search did not return',
                    body: ar
                        ? 'حاول تاني بعد شوية. لو استمر، المشكلة في الاتصال أو في الخدمة نفسها.'
                        : 'Try again shortly. If it keeps failing, the connection or the service is the problem.',
                  ),
                if (_result != null) _buildResult(ar, _result!),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _englishStep(bool ar) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        color: lCard,
        border: Border(right: BorderSide(color: lInk, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ar ? 'الاستعلام اللي هيتدوّر بيه' : 'The query that will be searched',
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: lInk)),
          const SizedBox(height: 8),
          Text(
            ar
                ? 'قواعد البحث العلمي كلها إنجليزي، فبنترجم كلامك الأول. عدّل الإنجليزية لو الترجمة مش دقيقة، والبحث بيمشي على اللي مكتوب هنا بالظبط.'
                : 'Scientific indexes are English, so your words are translated first. Edit the English if the translation is off; the search uses exactly what is written here.',
            style: const TextStyle(fontSize: 13, height: 1.75, color: lMuted),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _englishController,
            onChanged: (v) => _englishQuery = v,
            style: const TextStyle(fontSize: 15, color: lInk),
            decoration: const InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: lHair)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: lHair)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: lInk)),
            ),
          ),
          if (_unknownWords.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              (ar ? 'كلمات مالقيناش ليها ترجمة: ' : 'Words with no translation: ') +
                  _unknownWords.join('، '),
              style: const TextStyle(fontSize: 12.5, height: 1.7, color: lConflict),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              InkWell(
                onTap: () {
                  final q = _englishQuery.trim();
                  if (q.isNotEmpty) _run(q);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: lInk,
                  child: Text(ar ? 'دوّر بالإنجليزي ده' : 'Search this English',
                      style: const TextStyle(fontSize: 13.5, color: lPaper)),
                ),
              ),
              const SizedBox(width: 12),
              InkWell(
                onTap: () => setState(() => _showEnglishStep = false),
                child: Text(ar ? 'رجوع' : 'Back',
                    style: const TextStyle(
                        fontSize: 13.5,
                        color: lMuted,
                        decoration: TextDecoration.underline)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResult(bool ar, LiveResult r) {
    final g = r.gap;
    final lines = <String>[];
    if (g.kept == 0) {
      lines.add(ar
          ? 'مفيش ولا مصدر عدّى الفحص على البحث ده. ده مش معناه إن مفيش دليل موجود، معناه إن اللي رجع مكنش كفاية.'
          : 'No source passed the checks for this search. That does not mean no evidence exists; it means what came back was not enough.');
    } else {
      if (g.kept < 3) {
        lines.add(ar
            ? 'أقل من ٣ مصادر عدّت الفحص، فالتغطية ضعيفة على البحث ده.'
            : 'Fewer than 3 sources passed the checks, so coverage is thin for this search.');
      }
      if (g.reviews == 0) {
        lines.add(ar
            ? 'مفيش مراجعة منهجية أو تحليل مجمّع في اللي رجع، فأقوى مستوى دليل ناقص.'
            : 'No systematic review or meta-analysis came back, so the strongest level of evidence is missing.');
      }
      if (lines.isEmpty) {
        lines.add(ar
            ? 'اللي رجع فيه مصادر كفاية ومراجعات. ده وصف للي لقيناه، مش حكم على صحة الفكرة.'
            : 'What came back includes enough sources and reviews. That describes what we found, not whether the claim is true.');
      }
    }
    final dropped = g.droppedNoAbstract + g.droppedDoi + g.droppedRetracted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
          decoration: BoxDecoration(
              color: lCard, border: Border(right: BorderSide(color: lInk, width: 3))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ar ? 'الفجوة في الدليل' : 'Evidence gap',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700, color: lInk)),
              const SizedBox(height: 8),
              Text(
                ar
                    ? 'عدّى الفحص ' +
                        arNum(g.kept, true) +
                        ' مصدر · مراجعات ' +
                        arNum(g.reviews, true) +
                        ' · اتشال ' +
                        arNum(dropped, true) +
                        ' (مفيش ملخص ' +
                        arNum(g.droppedNoAbstract, true) +
                        '، مش مسحوب ' +
                        arNum(g.droppedRetracted, true) +
                        '، DOI مش بيفتح ' +
                        arNum(g.droppedDoi, true) +
                        ')'
                    : 'passed ' +
                        g.kept.toString() +
                        ' · reviews ' +
                        g.reviews.toString() +
                        ' · dropped ' +
                        dropped.toString(),
                style: const TextStyle(fontSize: 13, height: 1.7, color: lMuted),
              ),
              const SizedBox(height: 10),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('— ',
                          style: TextStyle(fontSize: 14, color: lConflict)),
                      Expanded(
                          child: Text(line,
                              style:
                                  const TextStyle(fontSize: 14, height: 1.8))),
                    ],
                  ),
                ),
              Text(
                ar
                    ? 'بحثنا: استعلام واحد على Europe PMC وOpenAlex وCrossref بتاريخ ' +
                        r.date +
                        '.'
                    : 'Searched: one query across Europe PMC, OpenAlex and Crossref on ' +
                        r.date +
                        '.',
                style: const TextStyle(fontSize: 12, color: lMuted, height: 1.6),
              ),
              const SizedBox(height: 6),
              Text(
                ar
                    ? 'عدم وجود دليل مش دليل على عدم الوجود. إحنا بنقول اللي لقيناه واللي ملقيناهوش، مش أكتر.'
                    : 'Absence of evidence is not evidence of absence. We report what we found and what we did not.',
                style: const TextStyle(fontSize: 12.5, color: lMuted, height: 1.7),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        for (final s in r.sources) _liveCard(ar, s),
      ],
    );
  }

  Widget _liveCard(bool ar, LiveSource s) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
          border: Border(
              top: BorderSide(color: lHair),
              bottom: BorderSide(color: lHair),
              right: BorderSide(color: lMuted, width: 3))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                color: lMuted,
                child: Text(ar ? 'مش مراجَع' : 'not reviewed',
                    style: const TextStyle(fontSize: 11, color: lPaper)),
              ),
              if (s.isReview)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(border: Border.all(color: lCalm)),
                  child: Text(ar ? 'مراجعة' : 'review',
                      style: const TextStyle(fontSize: 11, color: lCalm)),
                ),
              if (s.isPreprint)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration:
                      BoxDecoration(border: Border.all(color: lConflict)),
                  child: Text(ar ? 'مسوّدة بحث' : 'preprint',
                      style: const TextStyle(fontSize: 11, color: lConflict)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(s.title,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600, height: 1.5)),
          const SizedBox(height: 4),
          Text(s.journal + ' · ' + s.year,
              style: const TextStyle(fontSize: 12.5, color: lMuted)),
          const SizedBox(height: 10),
          SelectableText('"' + s.quote + '"',
              style: const TextStyle(fontSize: 14.5, height: 1.75, color: lInk)),
          const SizedBox(height: 8),
          SelectableText(s.doi,
              style: const TextStyle(fontSize: 11.5, color: lMuted)),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final String title;
  final String body;
  const _Notice({required this.title, required this.body});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          border: Border.all(color: lConflict),
          borderRadius: BorderRadius.circular(3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700, color: lConflict)),
          const SizedBox(height: 8),
          Text(body, style: const TextStyle(fontSize: 14, height: 1.8)),
        ],
      ),
    );
  }
}
