import 'package:flutter/material.dart';
import 'package:masader/theme.dart';

class SectionLabel extends StatelessWidget {
  final String text;
  final String? index;
  const SectionLabel(this.text, {super.key, this.index});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(width: 18, height: 1, color: kInk),
          const SizedBox(width: 10),
          if (index != null) ...[
            Text(
              index!,
              style: const TextStyle(
                fontSize: 12,
                color: kMuted,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                color: kInk,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Rule extends StatelessWidget {
  final Color color;
  final double height;
  const Rule({super.key, this.color = kHair, this.height = 1});
  @override
  Widget build(BuildContext context) => Container(height: height, color: color);
}

class PositionBar extends StatelessWidget {
  final String label;
  final int count;
  final int max;
  final Color color;
  final bool ar;
  const PositionBar({
    super.key,
    required this.label,
    required this.count,
    required this.max,
    required this.color,
    required this.ar,
  });
  @override
  Widget build(BuildContext context) {
    final frac = max == 0 ? 0.0 : (count / max).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
                color: count == 0 ? kMuted : kInk,
                fontWeight: count == 0 ? FontWeight.w400 : FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                children: [
                  Container(height: 9, color: kHair.withValues(alpha: 0.55)),
                  Container(
                    height: 9,
                    width: box.maxWidth * frac,
                    color: count == 0 ? kHair : color,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 34,
            child: Text(
              num_(count, ar),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 15,
                color: count == 0 ? kMuted : kInk,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
