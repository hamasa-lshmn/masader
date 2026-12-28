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

  bool get _isAcademicOnly =>
      result.scope == LiveScope.academic ||
      (result.sources.isNotEmpty &&
          result.sources.every((s) => s.sourceKind == 'paper'));

  String _breakdownLine() {
    final counts = <String, int>{};
    for (final s in result.sources) {
      counts[s.sourceKind] = (counts[s.sourceKind] ?? 0) + 1;
    }
    String label(String kind) => switch (kind) {
          'hadith' => ar ? 'أحاديث وتخريج' : 'hadith',
          'lexicon' => ar ? 'معاجم ولغة' : 'lexicon',
          'primary_text' => ar ? 'نصوص أصلية' : 'primary texts',
          'fact_card' => ar ? 'حقائق موثقة' : 'structured facts',
          'encyclopedia' => ar ? 'موسوعات' : 'encyclopedia',
          _ => ar ? 'أبحاث علمية' : 'papers',
        };
    final parts = <String>[
      for (final e in counts.entries)
        '${label(e.key)} ${num_(e.value, ar)}',
    ];
    final total = '${ar ? 'إجمالي المصادر' : 'Total sources'} ${num_(result.sources.length, ar)}';
    return parts.isEmpty ? total : '$total · ${parts.join(' · ')}';
  }

  @override
  Widget build(BuildContext context) {
    final g = result.gap;
    final academicMode = _isAcademicOnly;
    final lines = <String>[];

    if (g.kept == 0) {
      lines.add(
        ar
            ? 'مفيش ولا مصدر رجع على البحث ده. جرّب تقصّر الجملة لكلمات أساسية أو تغيّر النطاق فوق.'
            : 'No sources returned for this query. Try shorter keywords or switch the scope above.',
      );
    } else if (academicMode) {
      if (g.kept < 3) {
        lines.add(
          ar
              ? 'أقل من ٣ أبحاث عدّت الفحص، فالتغطية العلمية محدودة على الاستعلام ده.'
              : 'Fewer than 3 papers passed the checks, so scientific coverage is thin.',
        );
      }
      if (g.reviews == 0) {
        lines.add(
          ar
              ? 'مفيش مراجعة منهجية أو تحليل مجمّع في اللي رجع، فأقوى مستوى دليل علمي ناقص.'
              : 'No systematic review or meta-analysis came back, so the strongest tier of scientific evidence is missing.',
        );
      }
      if (lines.isEmpty) {
        lines.add(
          ar
              ? 'اللي رجع فيه أبحاث ومراجعات كفاية. ده وصف للي لقيناه، مش حكم نهائي.'
              : 'What came back includes enough papers and reviews. That describes what we found, not a final verdict.',
        );
      }
    } else {
      final hasHadith = result.sources.any((s) => s.sourceKind == 'hadith');
      final hasPrimary = result.sources.any(
        (s) => s.sourceKind == 'primary_text' || s.sourceKind == 'lexicon',
      );
      if (hasHadith) {
        lines.add(
          ar
              ? 'نتائج الحديث منقولة من كتب الحديث وموسوعة الدرر السنية كما هي — راجع حكم المحدّث واسمه المرفق مع كل حديث. عدم ظهور حديث لا يعني أنه موضوع.'
              : 'Hadith excerpts are fetched from primary collections and Dorar.net verdicts — check the named scholar grading on each card.',
        );
      } else if (hasPrimary) {
        lines.add(
          ar
              ? 'في النتائج نصوص أصلية أو معاجم لغوية إلى جانب الموسوعات — النصوص الأصلية والمعاجم أقوى توثيقاً من المقالات العامة.'
              : 'Results include primary texts or lexicon entries alongside encyclopedia summaries.',
        );
      } else {
        lines.add(
          ar
              ? 'النتائج الحالية مراجع عامة وحقائق موثقة؛ للبحث التخصصي اضغط "افتح المصدر" وراجع المراجع الأصلية أسفل الصفحة.'
              : 'These are general reference & structured-fact sources; open any card to check its underlying citations.',
        );
      }
    }

    final dropped = g.droppedNoAbstract + g.droppedDoi + g.droppedRetracted;
    final summaryLine = academicMode
        ? (ar
            ? 'عدّى الفحص ${num_(g.kept, true)} بحث · مراجعات ${num_(g.reviews, true)} · اتشال ${num_(dropped, true)} (مفيش ملخص ${num_(g.droppedNoAbstract, true)}، مسحوب ${num_(g.droppedRetracted, true)}، DOI غير متاح ${num_(g.droppedDoi, true)})'
            : 'Passed ${g.kept} · reviews ${g.reviews} · dropped $dropped (no abstract ${g.droppedNoAbstract}, retracted ${g.droppedRetracted}, unresolved/no DOI ${g.droppedDoi})')
        : _breakdownLine();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (result.summary.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 11),
            decoration: const BoxDecoration(
              color: kCard,
              border: BorderDirectional(
                start: BorderSide(color: kCalm, width: 3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ar ? 'خلاصة سريعة من المصادر' : 'Quick summary from sources',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ar
                      ? 'مقتطفة حرفياً من أعلى المصادر تحت — كل نقطة مربوطة برقم مصدرها.'
                      : 'Extracted verbatim from the top sources below — each point is tied to its source number.',
                  style: const TextStyle(fontSize: 11.5, color: kMuted),
                ),
                const SizedBox(height: 10),
                for (final pt in result.summary)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 3),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          color: kInk,
                          child: Text(
                            num_(pt.sourceIndex, ar),
                            style: const TextStyle(
                              fontSize: 11,
                              color: kPaper,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (pt.grade.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Text(
                                    '${ar ? 'الحكم: ' : 'Grade: '}${pt.grade}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: kCalm,
                                    ),
                                  ),
                                ),
                              SelectableText(
                                pt.text,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  height: 1.7,
                                  color: kInk,
                                ),
                              ),
                              Text(
                                pt.sourceLabel,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: kMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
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
                academicMode
                    ? (ar ? 'الفجوة في الدليل العلمي' : 'Scientific evidence gap')
                    : (ar ? 'خريطة المصادر' : 'Source coverage'),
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
                    ? 'بحثنا في: ${result.searchedProviders.join('، ')} بتاريخ ${result.date}.'
                    : 'Searched: ${result.searchedProviders.join(', ')} on ${result.date}.',
                style: const TextStyle(
                  fontSize: 12,
                  color: kMuted,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < result.sources.length; i++)
          LiveSourceCard(ar: ar, source: result.sources[i], index: i + 1),
      ],
    );
  }
}
