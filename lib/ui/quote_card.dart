import 'package:flutter/material.dart';
import 'package:masader/domain/pack_models.dart';
import 'package:masader/l10n/strings.dart';
import 'package:masader/theme.dart';
import 'package:masader/ui/widgets/common.dart';

Color _stanceColor(String key) {
  switch (key) {
    case 'contradicts':
      return kConflict;
    case 'supports':
      return kCalm;
    case 'mixed':
      return kMixed;
    default:
      return kMuted;
  }
}

String stanceLabel(Pack pack, String key, bool ar) {
  final def = pack.labels[key];
  if (def == null) return key;
  return ar ? def.ar : def.en;
}

class QuoteCard extends StatelessWidget {
  final SourceItem item;
  final Strings strings;
  final Pack pack;
  const QuoteCard({
    super.key,
    required this.item,
    required this.strings,
    required this.pack,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final citationWord = s.ar
        ? 'استشهاد'
        : (item.citedBy == 1 ? 'citation' : 'citations');
    final citationTag = '${num_(item.citedBy, s.ar)} $citationWord';
    final labelText = stanceLabel(pack, item.label, s.ar);
    final multiQuote = item.quotes.length > 1;
    final quoteTextNote = s.ar
        ? item.quoteTextNoteAr
        : (item.quoteTextNoteEn.isNotEmpty
            ? item.quoteTextNoteEn
            : item.quoteTextNoteAr);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.45),
        border: BorderDirectional(
          top: const BorderSide(color: kHair),
          bottom: const BorderSide(color: kHair),
          start: BorderSide(color: _stanceColor(item.label), width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                color: _stanceColor(item.label),
                child: Text(
                  labelText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '${item.journal} · ${item.year}',
                    style: const TextStyle(fontSize: 12.5, color: kMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          if (item.title.isNotEmpty) ...[
            const SizedBox(height: 10),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                item.title,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                  color: kInk,
                ),
              ),
            ),
          ],
          for (var i = 0; i < item.quotes.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(height: 12),
              const Rule(),
            ],
            const SizedBox(height: 12),
            if (multiQuote) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(color: _stanceColor(item.quotes[i].label)),
                ),
                child: Text(
                  stanceLabel(pack, item.quotes[i].label, s.ar),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _stanceColor(item.quotes[i].label),
                  ),
                ),
              ),
            ],
            Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(
                '"${item.quotes[i].en}"',
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.75,
                  color: kInk,
                  letterSpacing: 0.1,
                ),
              ),
            ),
            if (s.ar && item.quotes[i].ar.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    color: kCard,
                    child: Text(
                      s.translation,
                      style: const TextStyle(fontSize: 11, color: kMuted),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.quotes[i].ar,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.9,
                        color: kInk,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
          if (item.labelNoteAr.isNotEmpty && s.ar) ...[
            const SizedBox(height: 10),
            Text(
              item.labelNoteAr,
              style: const TextStyle(
                fontSize: 13,
                height: 1.75,
                color: kMuted,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _Tag(item.designLabel),
              if (item.isPreprint) _Tag(s.preprint, warn: true),
              _Tag(citationTag),
            ],
          ),
          if (quoteTextNote.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              '* $quoteTextNote',
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.7,
                color: kMuted,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SelectableText(
              item.doi,
              style: const TextStyle(
                fontSize: 12,
                color: kMuted,
                letterSpacing: 0.2,
              ),
            ),
          ),
          if (item.doi.isNotEmpty || item.resolvedUrl.isNotEmpty)
            Wrap(
              spacing: 4,
              children: [
                if (item.doi.isNotEmpty)
                  EditorialActionButton(
                    icon: Icons.copy_outlined,
                    label: s.copyDoi,
                    semanticLabel: '${s.copyDoi} ${s.doi}',
                    onTap: () => copyToClipboard(
                      context,
                      item.doi,
                      ar: s.ar,
                      labelAr: 'اتنسخ رقم المصدر (DOI)',
                      labelEn: 'DOI copied',
                    ),
                  ),
                if (item.resolvedUrl.isNotEmpty)
                  EditorialActionButton(
                    icon: Icons.open_in_new,
                    label: s.openSource,
                    semanticLabel: s.openSource,
                    onTap: () => openSourceUrl(
                      context,
                      item.resolvedUrl,
                      ar: s.ar,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final bool warn;
  const _Tag(this.text, {this.warn = false});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: warn ? kConflict : kHair),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11.5, color: warn ? kConflict : kMuted),
      ),
    );
  }
}
