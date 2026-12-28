import 'package:flutter/material.dart';
import 'package:masader/domain/conflict.dart';
import 'package:masader/domain/pack_models.dart';
import 'package:masader/l10n/strings.dart';
import 'package:masader/theme.dart';
import 'package:masader/ui/gap_panel.dart';
import 'package:masader/ui/quote_card.dart';
import 'package:masader/ui/sheets.dart';
import 'package:masader/ui/widgets/common.dart';

class ClaimScreen extends StatelessWidget {
  final Pack pack;
  final Strings strings;
  const ClaimScreen({super.key, required this.pack, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final claimTitle = pack.claim(s.ar);
    final claimNote = pack.claimNote(s.ar);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPaper,
        elevation: 0,
        foregroundColor: kInk,
        title: Text(
          s.appTitle,
          style: TextStyle(
            fontFamily: s.ar ? 'Ruqaa' : null,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            tooltip: s.howRanked,
            icon: const Icon(Icons.balance, size: 20),
            onPressed: () => showModalBottomSheet(
              context: context,
              backgroundColor: kPaper,
              isScrollControlled: true,
              builder: (_) => RubricSheet(strings: s),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 48),
            children: [
              Text(
                claimTitle,
                style: TextStyle(
                  fontFamily: s.ar ? 'Ruqaa' : null,
                  fontSize: 26,
                  height: 1.55,
                  color: kInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (claimNote.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  claimNote,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.8,
                    color: kMuted,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              if (pack.subs.isEmpty)
                Text(
                  s.emptyPack,
                  style: const TextStyle(fontSize: 15, color: kMuted),
                )
              else
                for (var i = 0; i < pack.subs.length; i++)
                  _SubQBlock(
                    sub: pack.subs[i],
                    pack: pack,
                    strings: s,
                    index: s.ar
                        ? num_(i + 1, true)
                        : (i + 1).toString().padLeft(2, '0'),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubQBlock extends StatelessWidget {
  final SubQ sub;
  final Pack pack;
  final Strings strings;
  final String index;
  const _SubQBlock({
    required this.sub,
    required this.pack,
    required this.strings,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final cov = sub.coverage;
    final q = sub.question(s.ar);
    final positions = cov.positions;
    var maxCount = 1;
    for (final v in positions.values) {
      if (v > maxCount) maxCount = v;
    }
    const orderedKeys = [
      'supports',
      'contradicts',
      'mixed',
      'no_position',
      'assumes',
    ];
    final directSources =
        sub.sources.where((x) => x.bucket != 'related').toList();
    final relatedSources =
        sub.sources.where((x) => x.bucket == 'related').toList();

    final quoteParts = <String>[];
    for (final k in orderedKeys) {
      final count = cov.quotePositions[k] ?? 0;
      if (count > 0 || k == 'supports' || k == 'contradicts' || k == 'mixed') {
        final lbl = stanceLabel(pack, k, s.ar);
        final displayLbl = s.ar ? lbl : lbl.toLowerCase();
        quoteParts.add('$displayLbl ${num_(count, s.ar)}');
      }
    }
    final quoteCountLine =
        '${s.ar ? 'وبالاقتباس: ' : 'Per quote: '}${quoteParts.join(' · ')}';
    final total = positions.values.fold<int>(0, (a, b) => a + b);

    final oppositionNote = s.ar
        ? cov.oppositionNoteAr
        : (cov.oppositionNoteEn.isNotEmpty
            ? cov.oppositionNoteEn
            : cov.oppositionNoteAr);
    final assumesNote = s.ar
        ? cov.assumesNoteAr
        : (cov.assumesNoteEn.isNotEmpty ? cov.assumesNoteEn : cov.assumesNoteAr);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Rule(),
        const SizedBox(height: 22),
        SectionLabel(s.checkableQuestion, index: index),
        Text(
          q,
          style: const TextStyle(
            fontSize: 20,
            height: 1.6,
            fontWeight: FontWeight.w600,
            color: kInk,
          ),
        ),
        const SizedBox(height: 22),
        SectionLabel(s.whatSourcesSaid),
        Text(
          s.notOurVerdict,
          style: const TextStyle(fontSize: 13.5, height: 1.75, color: kMuted),
        ),
        const SizedBox(height: 14),
        for (final k in orderedKeys)
          if (positions.containsKey(k) || cov.sourcesReviewed > 0)
            PositionBar(
              label: stanceLabel(pack, k, s.ar),
              count: positions[k] ?? 0,
              max: maxCount,
              color: k == 'contradicts'
                  ? kConflict
                  : (k == 'supports' ? kCalm : kInk),
              ar: s.ar,
            ),
        const SizedBox(height: 8),
        Text(
          '${s.perSource} · ${num_(total, s.ar)} ${s.sources}',
          style: const TextStyle(
            fontSize: 12.5,
            color: kMuted,
            letterSpacing: 0.3,
          ),
        ),
        if (cov.quotePositions.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            quoteCountLine,
            style: const TextStyle(fontSize: 12, color: kMuted, height: 1.6),
          ),
        ],
        if (sub.gap != null) GapPanel(gap: sub.gap!, strings: s),
        if (oppositionNote.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: const BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: kConflict, width: 3),
                top: BorderSide(color: kHair),
                bottom: BorderSide(color: kHair),
              ),
            ),
            child: Text(
              oppositionNote,
              style: const TextStyle(fontSize: 14.5, height: 1.9, color: kInk),
            ),
          ),
        ],
        if (assumesNote.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            assumesNote,
            style: const TextStyle(fontSize: 13.5, height: 1.8, color: kMuted),
          ),
        ],
        const SizedBox(height: 26),
        SectionLabel(s.strongest),
        if (directSources.isNotEmpty) ...[
          BucketLabel(
            s.ar ? 'دليل مباشر' : 'Direct evidence',
            s.ar ? 'بيجاوب على السؤال نفسه' : 'answers this question',
          ),
          ...directSources.map((x) => QuoteCard(item: x, strings: s, pack: pack)),
        ],
        if (relatedSources.isNotEmpty) ...[
          BucketLabel(
            s.ar ? 'دليل قريب' : 'Related evidence',
            s.ar
                ? 'بيتكلم في حاجة قريبة، مش السؤال نفسه'
                : 'nearby, not the same question',
          ),
          ...relatedSources.map((x) => QuoteCard(item: x, strings: s, pack: pack)),
        ],
        SectionLabel(s.institutionalSection),
        if (sub.institutional.isEmpty)
          Text(
            s.noInstitutional,
            style: const TextStyle(fontSize: 14, height: 1.8, color: kMuted),
          )
        else ...[
          for (final it in sub.institutional)
            InstitutionalCard(item: it, strings: s),
          Text(
            s.institutionalRule,
            style: const TextStyle(fontSize: 12.5, height: 1.7, color: kMuted),
          ),
        ],
        const SizedBox(height: 14),
        SectionLabel(s.conflict),
        _ConflictBlock(sub: sub, pack: pack, strings: s),
        const SizedBox(height: 30),
      ],
    );
  }
}

class _ConflictBlock extends StatelessWidget {
  final SubQ sub;
  final Pack pack;
  final Strings strings;
  const _ConflictBlock({
    required this.sub,
    required this.pack,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final resolution = resolveConflict(sub.sources);
    if (!resolution.hasCrossStudyConflict) {
      final same = resolution.samePaperOnly;
      final message = same != null
          ? (s.ar
              ? 'الاقتباسات المتضادة الموجودة على السؤال ده كلها من نفس الورقة الواحدة (${same.title})، مش تعارض بين دراستين مختلفتين.'
              : 'The opposing quotes on this question all come from the same single paper (${same.title}), not a conflict between two independent studies.')
          : (s.ar
              ? 'المصادر المراجَعة على السؤال ده مفيش فيها اقتباسين على طرفين متضادين بشكل صريح، فمفيش تعارض نعرضه. غياب التعارض مش دليل إن الفكرة صح.'
              : 'The reviewed sources on this question contain no two quotes on opposite sides stated explicitly, so there is no conflict to show. The absence of conflict is not proof that the claim is right.');
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(border: Border.all(color: kHair)),
        child: Text(
          message,
          style: const TextStyle(fontSize: 14, height: 1.85, color: kInk),
        ),
      );
    }

    return Column(
      children: [
        _sideQuote(s, resolution.forQuote!, kCalm),
        const SizedBox(height: 10),
        _sideQuote(s, resolution.againstQuote!, kConflict),
      ],
    );
  }

  Widget _sideQuote(Strings s, AttributedQuote aq, Color color) {
    final src = aq.source;
    final q = aq.quote;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: color, width: 3),
          top: const BorderSide(color: kHair),
          bottom: const BorderSide(color: kHair),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            color: color,
            child: Text(
              stanceLabel(pack, q.label, s.ar),
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  src.title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${src.journal} · ${src.year}${src.doi.isNotEmpty ? ' · ${src.doi}' : ''}',
                  style: const TextStyle(fontSize: 11.5, color: kMuted),
                ),
                const SizedBox(height: 8),
                SelectableText(
                  '"${q.en}"',
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.7,
                    color: kInk,
                  ),
                ),
              ],
            ),
          ),
          if (s.ar && q.ar.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              q.ar,
              style: const TextStyle(
                fontSize: 14,
                height: 1.9,
                color: kMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
