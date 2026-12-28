import 'package:flutter/material.dart';
import 'package:masader/domain/pack_models.dart';
import 'package:masader/l10n/strings.dart';
import 'package:masader/theme.dart';

class BucketLabel extends StatelessWidget {
  final String title;
  final String subtitle;
  const BucketLabel(this.title, this.subtitle, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: kInk,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12.5, color: kMuted),
          ),
        ],
      ),
    );
  }
}

class GapPanel extends StatelessWidget {
  final GapInfo gap;
  final Strings strings;
  const GapPanel({super.key, required this.gap, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final parts = [
      '${num_(gap.direct, s.ar)} ${s.ar ? 'مصدر مباشر' : 'direct'}',
      '${num_(gap.related, s.ar)} ${s.ar ? 'قريب' : 'related'}',
      '${num_(gap.institutional, s.ar)} ${s.ar ? 'مؤسسي' : 'institutional'}',
    ];
    final counts = parts.join(' · ');
    final statements = s.ar
        ? gap.statements
        : (gap.statementsEn.isNotEmpty ? gap.statementsEn : gap.statements);
    final searchedLine = s.ar
        ? 'بحثنا: ${num_(gap.queries, true)} استعلام على ${gap.databases.join('، ')}${gap.date.isEmpty ? '' : ' بتاريخ ${gap.date}'}.'
        : 'Searched: ${gap.queries} queries across ${gap.databases.join(', ')}${gap.date.isEmpty ? '' : ' on ${gap.date}'}.';
    return Container(
      margin: const EdgeInsets.only(top: 18, bottom: 4),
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
            s.gapTitle,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: kInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            counts,
            style: const TextStyle(
              fontSize: 13,
              color: kMuted,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 10),
          for (final st in statements)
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
                      st,
                      style: const TextStyle(fontSize: 14, height: 1.8),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text(
            searchedLine,
            style: const TextStyle(fontSize: 12, color: kMuted, height: 1.6),
          ),
          const SizedBox(height: 6),
          Text(
            s.absenceLine,
            style: const TextStyle(fontSize: 12.5, color: kMuted, height: 1.7),
          ),
        ],
      ),
    );
  }
}

class InstitutionalCard extends StatelessWidget {
  final InstItem item;
  final Strings strings;
  const InstitutionalCard({
    super.key,
    required this.item,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final note = s.ar
        ? item.noteAr
        : (item.noteEn.isNotEmpty ? item.noteEn : '');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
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
          Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.year.isEmpty
                      ? item.publisher
                      : '${item.publisher} · ${item.year}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: kMuted,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                    color: kInk,
                  ),
                ),
              ],
            ),
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              note,
              style: const TextStyle(fontSize: 13.5, height: 1.8, color: kInk),
            ),
          ],
          const SizedBox(height: 6),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SelectableText(
              item.url,
              style: const TextStyle(fontSize: 11.5, color: kMuted),
            ),
          ),
          if (item.url.isNotEmpty)
            Wrap(
              spacing: 4,
              children: [
                EditorialActionButton(
                  icon: Icons.copy_outlined,
                  label: s.copyUrl,
                  semanticLabel: s.copyUrl,
                  onTap: () => copyToClipboard(
                    context,
                    item.url,
                    ar: s.ar,
                    labelAr: 'اتنسخ الرابط',
                    labelEn: 'Link copied',
                  ),
                ),
                EditorialActionButton(
                  icon: Icons.open_in_new,
                  label: s.openSource,
                  semanticLabel: s.openSource,
                  onTap: () => openSourceUrl(context, item.url, ar: s.ar),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
