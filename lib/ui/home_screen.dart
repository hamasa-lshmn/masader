import 'package:flutter/material.dart';
import 'package:masader/domain/pack_models.dart';
import 'package:masader/l10n/strings.dart';
import 'package:masader/theme.dart';
import 'package:masader/ui/claim_screen.dart';
import 'package:masader/ui/no_pack_screen.dart';
import 'package:masader/ui/sheets.dart';
import 'package:masader/ui/widgets/common.dart';

class HomeScreen extends StatelessWidget {
  final List<Pack> packs;
  final Strings strings;
  final VoidCallback onToggleLang;
  final VoidCallback? onOpenLive;

  /// Topics kept off the list the app opens with. They stay in the app and are
  /// still listed on the "something else on your mind?" screen.
  static const hiddenFromHome = {'evolution'};

  const HomeScreen({
    super.key,
    required this.packs,
    required this.strings,
    required this.onToggleLang,
    this.onOpenLive,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 40),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.appTitle,
                      style: TextStyle(
                        fontFamily: s.ar ? 'Ruqaa' : null,
                        fontSize: 34,
                        height: 1.25,
                        color: kInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: s.ar ? 'التبديل للإنجليزية' : 'Switch to Arabic',
                    child: Material(
                      color: kPaper,
                      child: InkWell(
                        onTap: onToggleLang,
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
                            s.langToggle,
                            style: const TextStyle(fontSize: 13, color: kInk),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                s.tagline,
                style: const TextStyle(
                  fontSize: 15.5,
                  height: 1.85,
                  color: kMuted,
                ),
              ),
              const SizedBox(height: 26),
              const Rule(),
              const SizedBox(height: 22),
              SectionLabel(s.covered),
              ...packs
                  .where((p) => !hiddenFromHome.contains(p.claimId))
                  .map((p) => _ClaimCard(pack: p, strings: s)),
              const SizedBox(height: 6),
              Semantics(
                button: true,
                label: s.askOther,
                child: Material(
                  color: kPaper,
                  borderRadius: BorderRadius.circular(3),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(3),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => NoPackScreen(
                          strings: s,
                          packs: packs,
                          onOpenLive: onOpenLive,
                        ),
                      ),
                    ),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 52),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: kHair),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.askOther,
                              style: const TextStyle(fontSize: 15, color: kInk),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward,
                            size: 16,
                            color: kMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              const Rule(),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  button: true,
                  label: s.about,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AboutScreen(strings: s),
                        ),
                      ),
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: 48,
                          minWidth: 48,
                        ),
                        alignment: AlignmentDirectional.centerStart,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          s.about,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: kMuted,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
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

class _ClaimCard extends StatelessWidget {
  final Pack pack;
  final Strings strings;
  const _ClaimCard({required this.pack, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final reviewed = pack.uniqueSourceCount;
    final years = <int>[];
    for (final sq in pack.subs) {
      for (final x in sq.sources) {
        final y = int.tryParse(x.year);
        if (y != null) years.add(y);
      }
    }
    years.sort();
    final span = years.isEmpty ? '' : '${years.first}–${years.last}';
    final title = pack.claim(s.ar);
    final subtitle = pack.subs.isEmpty ? '' : pack.subs.first.question(s.ar);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        button: true,
        label: title,
        child: Material(
          color: kCard,
          borderRadius: BorderRadius.circular(3),
          child: InkWell(
            borderRadius: BorderRadius.circular(3),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ClaimScreen(pack: pack, strings: s),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 19,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: kInk,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.7,
                        color: kMuted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    span.isEmpty
                        ? '${num_(reviewed, s.ar)} ${s.sources}'
                        : '${num_(reviewed, s.ar)} ${s.sources} · $span',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: kMuted,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
