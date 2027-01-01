import 'package:flutter/material.dart';
import 'package:masader/domain/pack_models.dart';
import 'package:masader/l10n/strings.dart';
import 'package:masader/theme.dart';
import 'package:masader/ui/home_screen.dart';
import 'package:masader/ui/live_screen.dart';

class Shell extends StatefulWidget {
  final List<Pack> packs;
  final Strings strings;
  final bool arabic;
  final VoidCallback onToggleLang;
  const Shell({
    super.key,
    required this.packs,
    required this.strings,
    required this.arabic,
    required this.onToggleLang,
  });
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  void _openLiveTab() => setState(() => _index = 1);

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return Scaffold(
      backgroundColor: kPaper,
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            packs: widget.packs,
            strings: s,
            onToggleLang: widget.onToggleLang,
            onOpenLive: _openLiveTab,
          ),
          LiveScreen(
            arabic: widget.arabic,
            onToggleLang: widget.onToggleLang,
          ),
        ],
      ),
      bottomNavigationBar: Material(
        color: kPaper,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: kHair)),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                _navTab(
                  label: s.reviewedTab,
                  selected: _index == 0,
                  onTap: () => setState(() => _index = 0),
                ),
                _navTab(
                  label: s.liveTab,
                  selected: _index == 1,
                  onTap: () => setState(() => _index = 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: selected ? kInk : kMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  height: 2,
                  width: 26,
                  color: selected ? kInk : Colors.transparent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
