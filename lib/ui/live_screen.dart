import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:masader/data/asset_loader.dart';
import 'package:masader/data/lexicon.dart';
import 'package:masader/data/live_engine.dart';
import 'package:masader/domain/live_models.dart';
import 'package:masader/theme.dart';
import 'package:masader/ui/live_source_card.dart';
import 'package:masader/ui/notice.dart';

class LiveScreen extends StatefulWidget {
  final bool arabic;
  final VoidCallback onToggleLang;
  const LiveScreen({
    super.key,
    required this.arabic,
    required this.onToggleLang,
  });

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _englishController = TextEditingController();
  bool _loading = false;
  String _error = '';
  LiveResult? _result;
  String _englishQuery = '';
  List<String> _unknownWords = const [];
  bool _showEnglishStep = false;
  int _searchGen = 0;

  @override
  void initState() {
    super.initState();
    Lexicon.load(rootBundleLoader);
  }

  @override
  void dispose() {
    _controller.dispose();
    _englishController.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (_loading) return;
    final typed = _controller.text.trim();
    if (typed.isEmpty) return;
    await Lexicon.load(rootBundleLoader);
    if (!mounted) return;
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
    if (_loading) return;
    final trimmed = q.trim();
    if (trimmed.isEmpty) return;
    final gen = ++_searchGen;
    setState(() {
      _loading = true;
      _error = '';
      _result = null;
      _showEnglishStep = false;
    });
    try {
      final r = await LiveEngine.search(trimmed);
      if (!mounted || gen != _searchGen) return;
      setState(() {
        _result = r;
        _loading = false;
      });
    } on SocketException {
      if (!mounted || gen != _searchGen) return;
      setState(() {
        _loading = false;
        _error = 'offline';
      });
    } catch (_) {
      if (!mounted || gen != _searchGen) return;
      setState(() {
        _loading = false;
        _error = 'failed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.arabic;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ar ? 'بحث مباشر' : 'Live search',
                      style: TextStyle(
                        fontFamily: ar ? 'Ruqaa' : null,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: kInk,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: ar ? 'التبديل للإنجليزية' : 'Switch to Arabic',
                    child: Material(
                      color: kPaper,
                      child: InkWell(
                        onTap: widget.onToggleLang,
                        borderRadius: BorderRadius.circular(2),
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: kHair),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            ar ? 'EN' : 'ع',
                            style: const TextStyle(fontSize: 13, color: kInk),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: const BoxDecoration(
                  color: kCard,
                  border: BorderDirectional(
                    start: BorderSide(color: kConflict, width: 3),
                  ),
                ),
                child: Text(
                  ar
                      ? 'بيبحث دلوقتي في Europe PMC وOpenAlex، وبيتشيك على كل مصدر في Crossref قبل ما يعرضه. النتايج دي مش مراجَعة: مفيش مواقف مصنّفة، ومفيش ملخص متولّد.'
                      : 'Searches Europe PMC and OpenAlex now, and checks each source in Crossref before showing it. These results are not reviewed: no stance labels, no generated summary.',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.75,
                    color: kInk,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ar
                    ? 'ليه مش بحث جوجل: جوجل بيرجع أي حاجة من أي حد. هنا بندور في أوراق ليها DOI ومجلة، وبنقولك لما مفيش بدل ما نطلّع حاجة شكلها إجابة.'
                    : 'Why not a web search: a web search returns anything from anyone. Here we search papers with a DOI and a journal, and we say nothing was found rather than produce something that looks like an answer.',
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.7,
                  color: kMuted,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) {
                        if (!_loading) _start();
                      },
                      style: const TextStyle(fontSize: 15, color: kInk),
                      decoration: InputDecoration(
                        hintText: ar
                            ? 'اكتب الموضوع، زي: القهوة وأمراض القلب'
                            : 'Type a subject, e.g. coffee and heart disease',
                        hintStyle: const TextStyle(fontSize: 14, color: kMuted),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.5),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                          borderSide: BorderSide(color: kHair),
                        ),
                        enabledBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                          borderSide: BorderSide(color: kHair),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                          borderSide: BorderSide(color: kInk),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Semantics(
                    button: true,
                    label: ar ? 'ابحث' : 'Search',
                    child: Material(
                      color: _loading ? kHair : kInk,
                      child: InkWell(
                        onTap: _loading ? null : _start,
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: 48,
                            minWidth: 64,
                          ),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          child: Text(
                            ar ? 'دوّر' : 'Search',
                            style: const TextStyle(fontSize: 14, color: kPaper),
                          ),
                        ),
                      ),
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
                        strokeWidth: 1.6,
                        color: kMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      ar ? 'بندوّر وبنشيك…' : 'Searching and checking…',
                      style: const TextStyle(fontSize: 13, color: kMuted),
                    ),
                  ],
                ),
              if (_error == 'offline')
                Notice(
                  title: ar
                      ? 'الوضع المباشر محتاج إنترنت'
                      : 'Live mode needs a network',
                  body: ar
                      ? 'مفيش اتصال دلوقتي. التبويب التاني (مراجَع) شغال من غير إنترنت عادي.'
                      : 'No connection right now. The reviewed tab works offline.',
                ),
              if (_error == 'failed')
                Notice(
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
    );
  }

  Widget _englishStep(bool ar) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: const BoxDecoration(
        color: kCard,
        border: BorderDirectional(
          start: BorderSide(color: kInk, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ar ? 'الاستعلام اللي هيتدوّر بيه' : 'The query that will be searched',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: kInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            ar
                ? 'قواعد البحث العلمي كلها إنجليزي، فبنترجم كلامك الأول. عدّل الإنجليزية لو الترجمة مش دقيقة، والبحث بيمشي على اللي مكتوب هنا بالظبط.'
                : 'Scientific indexes are English, so your words are translated first. Edit the English if the translation is off; the search uses exactly what is written here.',
            style: const TextStyle(fontSize: 13, height: 1.75, color: kMuted),
          ),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: _englishController,
              onChanged: (v) => _englishQuery = v,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) {
                if (!_loading && _englishQuery.trim().isNotEmpty) {
                  _run(_englishQuery.trim());
                }
              },
              style: const TextStyle(fontSize: 15, color: kInk),
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: kHair),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: kHair),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: kInk),
                ),
              ),
            ),
          ),
          if (_unknownWords.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              '${ar ? 'كلمات مالقيناش ليها ترجمة: ' : 'Words with no translation: '}${_unknownWords.join(ar ? '، ' : ', ')}',
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.7,
                color: kConflict,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Semantics(
                button: true,
                label: ar ? 'دوّر بالإنجليزي ده' : 'Search this English',
                child: Material(
                  color: _loading ? kHair : kInk,
                  child: InkWell(
                    onTap: _loading
                        ? null
                        : () {
                            final q = _englishQuery.trim();
                            if (q.isNotEmpty) _run(q);
                          },
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Text(
                        ar ? 'دوّر بالإنجليزي ده' : 'Search this English',
                        style: const TextStyle(fontSize: 13.5, color: kPaper),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    _searchGen++;
                    setState(() => _showEnglishStep = false);
                  },
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: 48,
                      minWidth: 48,
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      ar ? 'رجوع' : 'Back',
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: kMuted,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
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
      lines.add(
        ar
            ? 'مفيش ولا مصدر عدّى الفحص على البحث ده. ده مش معناه إن مفيش دليل موجود، معناه إن اللي رجع مكنش كفاية.'
            : 'No source passed the checks for this search. That does not mean no evidence exists; it means what came back was not enough.',
      );
    } else {
      if (g.kept < 3) {
        lines.add(
          ar
              ? 'أقل من ٣ مصادر عدّت الفحص، فالتغطية ضعيفة على البحث ده.'
              : 'Fewer than 3 sources passed the checks, so coverage is thin for this search.',
        );
      }
      if (g.reviews == 0) {
        lines.add(
          ar
              ? 'مفيش مراجعة منهجية أو تحليل مجمّع في اللي رجع، فأقوى مستوى دليل ناقص.'
              : 'No systematic review or meta-analysis came back, so the strongest level of evidence is missing.',
        );
      }
      if (lines.isEmpty) {
        lines.add(
          ar
              ? 'اللي رجع فيه مصادر كفاية ومراجعات. ده وصف للي لقيناه، مش حكم على صحة الفكرة.'
              : 'What came back includes enough sources and reviews. That describes what we found, not whether the claim is true.',
        );
      }
    }
    final dropped = g.droppedNoAbstract + g.droppedDoi + g.droppedRetracted;
    final summaryLine = ar
        ? 'عدّى الفحص ${num_(g.kept, true)} مصدر · مراجعات ${num_(g.reviews, true)} · اتشال ${num_(dropped, true)} (مفيش ملخص ${num_(g.droppedNoAbstract, true)}، مسحوب ${num_(g.droppedRetracted, true)}، DOI غير متاح ${num_(g.droppedDoi, true)})'
        : 'Passed ${g.kept} · reviews ${g.reviews} · dropped $dropped (no abstract ${g.droppedNoAbstract}, retracted ${g.droppedRetracted}, unresolved/no DOI ${g.droppedDoi})';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
          decoration: const BoxDecoration(
            color: kCard,
            border: BorderDirectional(
              start: BorderSide(color: kInk, width: 3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ar ? 'الفجوة في الدليل' : 'Evidence gap',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                summaryLine,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.7,
                  color: kMuted,
                ),
              ),
              const SizedBox(height: 10),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '— ',
                        style: TextStyle(fontSize: 14, color: kConflict),
                      ),
                      Expanded(
                        child: Text(
                          line,
                          style: const TextStyle(fontSize: 14, height: 1.8),
                        ),
                      ),
                    ],
                  ),
                ),
              Text(
                ar
                    ? 'بحثنا: استعلام واحد على Europe PMC وOpenAlex وCrossref بتاريخ ${r.date}.'
                    : 'Searched: one query across Europe PMC, OpenAlex and Crossref on ${r.date}.',
                style: const TextStyle(
                  fontSize: 12,
                  color: kMuted,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                ar
                    ? 'عدم وجود دليل مش دليل على عدم الوجود. إحنا بنقول اللي لقيناه واللي ملقيناهوش، مش أكتر.'
                    : 'Absence of evidence is not evidence of absence. We report what we found and what we did not.',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: kMuted,
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        for (final s in r.sources) LiveSourceCard(ar: ar, source: s),
      ],
    );
  }
}
