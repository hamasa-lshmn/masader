import 'package:flutter/material.dart';
import 'package:masader/domain/live_models.dart';
import 'package:masader/theme.dart';
import 'package:masader/ui/live_source_card.dart';

class EnglishStepPanel extends StatelessWidget {
  final bool ar;
  final TextEditingController controller;
  final bool loading;
  final List<String> unknownWords;
  final ValueChanged<String> onChanged;
  final VoidCallback onSearch;
  final VoidCallback onBack;

  const EnglishStepPanel({
    super.key,
    required this.ar,
    required this.controller,
    required this.loading,
    required this.unknownWords,
    required this.onChanged,
    required this.onSearch,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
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
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) {
                if (!loading) onSearch();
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
          if (unknownWords.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              '${ar ? 'كلمات مالقيناش ليها ترجمة: ' : 'Words with no translation: '}${unknownWords.join(ar ? '، ' : ', ')}',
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
                  color: loading ? kHair : kInk,
                  child: InkWell(
                    onTap: loading ? null : onSearch,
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
                  onTap: onBack,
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
}

class LiveResultView extends StatelessWidget {
  final bool ar;
  final LiveResult result;
  const LiveResultView({super.key, required this.ar, required this.result});

  @override
  Widget build(BuildContext context) {
    final g = result.gap;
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
                    ? 'بحثنا: استعلام واحد على Europe PMC وOpenAlex وCrossref بتاريخ ${result.date}.'
                    : 'Searched: one query across Europe PMC, OpenAlex and Crossref on ${result.date}.',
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
        for (final s in result.sources) LiveSourceCard(ar: ar, source: s),
      ],
    );
  }
}
