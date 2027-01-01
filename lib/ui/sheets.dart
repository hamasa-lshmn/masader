import 'package:flutter/material.dart';
import 'package:masader/l10n/strings.dart';
import 'package:masader/theme.dart';
import 'package:masader/ui/widgets/common.dart';

class RubricSheet extends StatelessWidget {
  final Strings strings;
  const RubricSheet({super.key, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final rows = s.ar
        ? const [
            ['٦', 'مراجعة منهجية أو تحليل مجمّع أو مراجعة شاملة'],
            ['٥', 'تجربة عشوائية محكّمة'],
            ['٤', 'مراجعة عامة'],
            ['٣', 'دراسة رصدية (أتراب أو حالات وشواهد) أو ورقة بحثية'],
            ['٢', 'دراسة مقطعية أو نمذجة'],
            ['١', 'رأي أو افتتاحية'],
            ['٠', 'مسوّدة بحث مش محكّمة (تتحسب بس، وتتعلّم)'],
          ]
        : const [
            ['6', 'Systematic review, meta-analysis, or umbrella review'],
            ['5', 'Randomised controlled trial'],
            ['4', 'Review (narrative / general)'],
            ['3', 'Observational study (cohort, case-control) or research article'],
            ['2', 'Cross-sectional or modelling'],
            ['1', 'Opinion or editorial'],
            ['0', 'Preprint, not peer reviewed (counted, marked)'],
          ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.howRanked,
              style: TextStyle(
                fontFamily: s.ar ? 'Ruqaa' : null,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: kInk,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              s.ar
                  ? 'الترتيب مش رأينا، دي قواعد منشورة: نوع الدراسة الأول (من ٦ لـ٠)، وبعدها حداثة النشر، وبعدها عدد الاستشهادات. القواعد دي مكتوبة هنا عشان تقدر تعترض عليها.'
                  : 'The order is not our opinion; it is a published rule: study design first (rank 6 down to 0), then recency, then citation count. The rule is written here so you can argue with it.',
              style: const TextStyle(
                fontSize: 14,
                height: 1.85,
                color: kMuted,
              ),
            ),
            const SizedBox(height: 16),
            const Rule(),
            const SizedBox(height: 12),
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text(
                        r[0],
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: kMuted,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        r[1],
                        style: const TextStyle(fontSize: 14.5, height: 1.7),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  final Strings strings;
  const AboutScreen({super.key, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final refusals = s.ar
        ? const [
            'مش بنقول إن الفكرة صح أو غلط.',
            'لو المصادر أقل من ٣، بننبّه إن التغطية ضعيفة ومبنطلعش خلاصة.',
            'مفيش نص متولّد: كل اقتباس حرفي من مصدره.',
            'مفيش نصايح طبية أو قانونية أو مالية.',
            'مفيش كلام عن أشخاص بأسمائهم.',
            'مفيش ترجمة بدل الأصل: الأصل دايماً ظاهر.',
          ]
        : const [
            'We never say a claim is true or false.',
            'Fewer than 3 verified sources: we flag thin coverage and draw no conclusion.',
            'No generated text: every quote is verbatim from its source.',
            'No medical, legal or financial advice.',
            'Nothing about named individuals.',
            'No translation instead of the original: the original is always shown.',
          ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPaper,
        elevation: 0,
        foregroundColor: kInk,
        title: Text(s.about, style: const TextStyle(fontSize: 16)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
            children: [
              SectionLabel(s.appTitle),
              Text(
                s.aboutBody,
                style: const TextStyle(fontSize: 15, height: 1.9, color: kInk),
              ),
              const SizedBox(height: 24),
              SectionLabel(s.refusals),
              for (final r in refusals)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '— ',
                        style: TextStyle(fontSize: 15, color: kConflict),
                      ),
                      Expanded(
                        child: Text(
                          r,
                          style: const TextStyle(fontSize: 15, height: 1.8),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 22),
              SectionLabel(s.sourcesLine),
              Text(
                s.sourcesBody,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.9,
                  color: kMuted,
                ),
              ),
              const SizedBox(height: 28),
              const Rule(),
              const SizedBox(height: 12),
              const Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '0.8.0 · build 8',
                  style: TextStyle(
                    fontSize: 12,
                    color: kMuted,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
