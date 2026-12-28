import 'package:flutter/material.dart';
import 'package:masader/domain/live_models.dart';
import 'package:masader/theme.dart';

class LiveSourceCard extends StatefulWidget {
  final bool ar;
  final LiveSource source;
  const LiveSourceCard({super.key, required this.ar, required this.source});

  @override
  State<LiveSourceCard> createState() => _LiveSourceCardState();
}

class _LiveSourceCardState extends State<LiveSourceCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final ar = widget.ar;
    final s = widget.source;
    final hasLongAbstract =
        s.abstractText.isNotEmpty && s.abstractText.length > s.quote.length + 20;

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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                color: kMuted,
                child: Text(
                  ar ? 'مش مراجَع' : 'not reviewed',
                  style: const TextStyle(fontSize: 11, color: kPaper),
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
            textDirection: TextDirection.ltr,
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
                  '${s.journal} · ${s.year}',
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
                          ? (ar ? 'إخفاء الملخص الكامل' : 'Hide full abstract')
                          : (ar ? 'اعرض الملخص كامل' : 'Show full abstract'),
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
          Directionality(
            textDirection: TextDirection.ltr,
            child: SelectableText(
              s.doi,
              style: const TextStyle(fontSize: 11.5, color: kMuted),
            ),
          ),
          if (s.doi.isNotEmpty)
            Wrap(
              spacing: 4,
              children: [
                EditorialActionButton(
                  icon: Icons.copy_outlined,
                  label: ar ? 'نسخ DOI' : 'Copy DOI',
                  semanticLabel: ar ? 'نسخ رقم المصدر DOI' : 'Copy DOI',
                  onTap: () => copyToClipboard(
                    context,
                    s.doi,
                    ar: ar,
                    labelAr: 'اتنسخ رقم المصدر (DOI)',
                    labelEn: 'DOI copied',
                  ),
                ),
                EditorialActionButton(
                  icon: Icons.open_in_new,
                  label: ar ? 'افتح المصدر' : 'Open',
                  semanticLabel: ar ? 'افتح رابط المصدر' : 'Open source link',
                  onTap: () => openSourceUrl(context, s.doiUrl, ar: ar),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
