import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:masader/application/live_controller.dart';
import 'package:masader/application/providers.dart';
import 'package:masader/theme.dart';
import 'package:masader/ui/live_result_view.dart';
import 'package:masader/ui/notice.dart';

class LiveScreen extends ConsumerStatefulWidget {
  final bool arabic;
  final VoidCallback onToggleLang;
  const LiveScreen({
    super.key,
    required this.arabic,
    required this.onToggleLang,
  });

  @override
  ConsumerState<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends ConsumerState<LiveScreen> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _englishController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(liveControllerProvider.notifier).preloadLexicon(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _englishController.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    await ref
        .read(liveControllerProvider.notifier)
        .submitRawQuery(_controller.text);
  }

  Future<void> _runEnglish() async {
    final q = _englishController.text.trim();
    if (q.isEmpty) return;
    await ref.read(liveControllerProvider.notifier).runEnglishQuery(q);
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.arabic;
    final state = ref.watch(liveControllerProvider);

    ref.listen<LiveState>(liveControllerProvider, (prev, next) {
      if (next.showEnglishStep &&
          _englishController.text != next.englishQuery) {
        _englishController.text = next.englishQuery;
      }
    });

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
                        if (!state.loading) _start();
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
                      color: state.loading ? kHair : kInk,
                      child: InkWell(
                        onTap: state.loading ? null : _start,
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
              if (state.showEnglishStep)
                EnglishStepPanel(
                  ar: ar,
                  controller: _englishController,
                  loading: state.loading,
                  unknownWords: state.unknownWords,
                  onChanged: (v) => ref
                      .read(liveControllerProvider.notifier)
                      .setEnglishQuery(v),
                  onSearch: _runEnglish,
                  onBack: () => ref
                      .read(liveControllerProvider.notifier)
                      .dismissEnglishStep(),
                ),
              if (state.loading)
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
              if (state.error == LiveErrorKind.offline)
                Notice(
                  title: ar
                      ? 'الوضع المباشر محتاج إنترنت'
                      : 'Live mode needs a network',
                  body: ar
                      ? 'مفيش اتصال دلوقتي. التبويب التاني (مراجَع) شغال من غير إنترنت عادي.'
                      : 'No connection right now. The reviewed tab works offline.',
                ),
              if (state.error == LiveErrorKind.failed)
                Notice(
                  title: ar ? 'البحث مارجعش' : 'The search did not return',
                  body: ar
                      ? 'حاول تاني بعد شوية. لو استمر، المشكلة في الاتصال أو في الخدمة نفسها.'
                      : 'Try again shortly. If it keeps failing, the connection or the service is the problem.',
                ),
              if (state.result != null)
                LiveResultView(ar: ar, result: state.result!),
            ],
          ),
        ),
      ),
    );
  }
}
