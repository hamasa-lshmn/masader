import 'package:flutter/material.dart';
import 'package:masader/domain/pack_models.dart';
import 'package:masader/l10n/strings.dart';
import 'package:masader/theme.dart';
import 'package:masader/ui/claim_screen.dart';
import 'package:masader/ui/widgets/common.dart';

class NoPackScreen extends StatelessWidget {
  final Strings strings;
  final List<Pack> packs;
  final VoidCallback? onOpenLive;
  const NoPackScreen({
    super.key,
    required this.strings,
    required this.packs,
    this.onOpenLive,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPaper,
        elevation: 0,
        foregroundColor: kInk,
        title: Text(s.askOther, style: const TextStyle(fontSize: 16)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 40),
            children: [
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  border: Border.all(color: kConflict, width: 1.2),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.noPackTitle,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: kConflict,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.noPackBody,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.9,
                        color: kInk,
                      ),
                    ),
                    if (onOpenLive != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        button: true,
                        label: s.tryLiveSearch,
                        child: Material(
                          color: kInk,
                          borderRadius: BorderRadius.circular(2),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(2),
                            onTap: () {
                              Navigator.of(context).pop();
                              onOpenLive!();
                            },
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    s.tryLiveSearch,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: kPaper,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward,
                                    size: 16,
                                    color: kPaper,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 26),
              SectionLabel(s.noPackCTA),
              ...packs.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Semantics(
                    button: true,
                    label: p.claim(s.ar),
                    child: Material(
                      color: kCard,
                      borderRadius: BorderRadius.circular(3),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(3),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ClaimScreen(pack: p, strings: s),
                          ),
                        ),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 52),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.claim(s.ar),
                                      style: const TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w600,
                                        height: 1.5,
                                        color: kInk,
                                      ),
                                    ),
                                    if (p.subs.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        p.subs.first.question(s.ar),
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          height: 1.6,
                                          color: kMuted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
