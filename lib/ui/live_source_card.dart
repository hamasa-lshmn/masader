import 'package:flutter/material.dart';
import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/tokenize.dart';
import 'package:masader/theme.dart';

class LiveSourceCard extends StatefulWidget {
  final bool ar;
  final LiveSource source;
  final int? index;
  const LiveSourceCard({
    super.key,
    required this.ar,
    required this.source,
    this.index,
  });

  @override
  State<LiveSourceCard> createState() => _LiveSourceCardState();
}

class _LiveSourceCardState extends State<LiveSourceCard> {
  bool _expanded = false;

  String _formatCitation(LiveSource s) {
    final parts = <String>[
      s.title,
      if (s.journal.isNotEmpty) s.journal,
      if (s.year.isNotEmpty) '(${s.year})',
      if (s.grade.isNotEmpty) '[${s.grade}]',
      if (s.linkUrl.isNotEmpty) s.linkUrl,
    ];
    return parts.join(' — ');
  }

  Widget _kindBadge(LiveSource s, bool ar) {
    switch (s.sourceKind) {
      case 'hadith':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          color: kInk,
          child: Text(
            ar ? 'حديث · مصدر حديثي' : 'hadith source',
            style: const TextStyle(fontSize: 11, color: kPaper),
          ),
        );
      case 'lexicon':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(border: Border.all(color: kCalm)),
          child: Text(
            ar ? 'معجم ولغة · ويكاموس' : 'lexicon',
            style: const TextStyle(fontSize: 11, color: kCalm),
          ),
        );
      case 'fact_card':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(border: Border.all(color: kInk)),
          child: Text(
            ar ? 'حقائق موثقة · ويكي بيانات' : 'structured facts',
            style: const TextStyle(fontSize: 11, color: kInk),
          ),
        );
      case 'primary_text':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          color: kInk,
          child: Text(
            ar ? 'نص أصلي · ويكي مصدر' : 'primary text',
            style: const TextStyle(fontSize: 11, color: kPaper),
          ),
        );
      case 'encyclopedia':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(border: Border.all(color: kInk)),
          child: Text(
            ar ? 'موسوعة · مرجع عام' : 'encyclopedia',
            style: const TextStyle(fontSize: 11, color: kInk),
          ),
        );
      default:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          color: kMuted,
          child: Text(
            ar ? 'بحث غير مراجَع يدوياً' : 'unreviewed paper',
            style: const TextStyle(fontSize: 11, color: kPaper),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.ar;
    final s = widget.source;
    final hasLongAbstract =
        s.abstractText.isNotEmpty && s.abstractText.length > s.quote.length + 20;
    final contentRtl = containsArabic(s.title) || containsArabic(s.quote);
    final url = s.linkUrl;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: const BoxDecoration(
        border: BorderDirectional(
          top: BorderSide(color: kHair),
          bottom: BorderSide(color: kHair),
          start: BorderSide(color: kMuted, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (widget.index != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(border: Border.all(color: kInk)),
                  child: Text(
                    num_(widget.index!, ar),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: kInk,
                    ),
                  ),
                ),
              _kindBadge(s, ar),
              if (s.grade.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  color: kCalm,
                  child: Text(
                    s.grade,
                    style: const TextStyle(
                      fontSize: 11,
                      color: kPaper,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (s.isSystematicReview)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(border: Border.all(color: kCalm)),
                  child: Text(
                    ar ? 'مراجعة منهجية / تحليل مجمّع' : 'systematic review',
                    style: const TextStyle(fontSize: 11, color: kCalm),
                  ),
                )
              else if (s.isReview)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(border: Border.all(color: kCalm)),
                  child: Text(
                    ar ? 'مراجعة' : 'review',
                    style: const TextStyle(fontSize: 11, color: kCalm),
                  ),
                ),
              if (s.isPreprint)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: kConflict),
                  ),
                  child: Text(
                    ar ? 'مسوّدة بحث' : 'preprint',
                    style: const TextStyle(fontSize: 11, color: kConflict),
                  ),
                ),
              if (s.retractionNote == 'concern')
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  color: kConflict,
                  child: Text(
                    ar ? 'تنبيه تحريري' : 'expression of concern',
                    style: const TextStyle(fontSize: 11, color: kPaper),
                  ),
                ),
              if (s.retractionNote == 'unverified')
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(border: Border.all(color: kMixed)),
                  child: Text(
                    ar ? 'تعذّر فحص السحب' : 'retraction check unavailable',
                    style: const TextStyle(fontSize: 11, color: kMixed),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: contentRtl ? TextDirection.rtl : TextDirection.ltr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.year.isNotEmpty ? '${s.journal} · ${s.year}' : s.journal,
                  style: const TextStyle(fontSize: 12.5, color: kMuted),
                ),
                const SizedBox(height: 10),
                SelectableText(
                  '"${s.quote}"',
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.75,
                    color: kInk,
                  ),
                ),
                if (_expanded && hasLongAbstract) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    color: kCard,
                    child: SelectableText(
                      s.abstractText,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.7,
                        color: kInk,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (hasLongAbstract) ...[
            const SizedBox(height: 4),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => setState(() => _expanded = !_expanded),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      _expanded
                          ? (ar ? 'إخفاء النص الكامل' : 'Hide full excerpt')
                          : (ar ? 'اعرض النص كامل' : 'Show full excerpt'),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: kMuted,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          if (s.doi.isNotEmpty)
            Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(
                s.doi,
                style: const TextStyle(fontSize: 11.5, color: kMuted),
              ),
            ),
          Wrap(
            spacing: 4,
            children: [
              EditorialActionButton(
                icon: Icons.format_quote_outlined,
                label: ar ? 'نسخ التوثيق' : 'Copy citation',
                semanticLabel: ar ? 'نسخ توثيق المصدر' : 'Copy formatted citation',
                onTap: () => copyToClipboard(
                  context,
                  _formatCitation(s),
                  ar: ar,
                  labelAr: 'اتنسخ التوثيق الكامل',
                  labelEn: 'Citation copied',
                ),
              ),
              if (url.isNotEmpty)
                EditorialActionButton(
                  icon: Icons.open_in_new,
                  label: ar ? 'افتح المصدر' : 'Open',
                  semanticLabel: ar ? 'افتح رابط المصدر' : 'Open source link',
                  onTap: () => openSourceUrl(context, url, ar: ar),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
