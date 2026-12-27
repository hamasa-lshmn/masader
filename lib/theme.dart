import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:url_launcher/url_launcher.dart';

const Color kPaper = Color(0xFFF6F3EC);
const Color kCard = Color(0xFFEFEADF);
const Color kInk = Color(0xFF17140F);
const Color kMuted = Color(0xFF6B6355);
const Color kHair = Color(0xFFD9D2C2);
const Color kConflict = Color(0xFFA3351F);
const Color kCalm = Color(0xFF3F5B45);
const Color kMixed = Color(0xFF8A6A2F);

const String kArDigits = '٠١٢٣٤٥٦٧٨٩';

String num_(int n, bool ar) {
  final s = n.toString();
  if (!ar) return s;
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final d = int.tryParse(ch);
    b.write(d == null ? ch : kArDigits[d]);
  }
  return b.toString();
}

Future<void> copyToClipboard(
  BuildContext context,
  String value, {
  required bool ar,
  String? labelAr,
  String? labelEn,
}) async {
  if (value.trim().isEmpty) return;
  await Clipboard.setData(ClipboardData(text: value.trim()));
  if (!context.mounted) return;
  final msg = ar
      ? (labelAr ?? 'اتنسخ: $value')
      : (labelEn ?? 'Copied: $value');
  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger?.hideCurrentSnackBar();
  messenger?.showSnackBar(
    SnackBar(
      content: Text(msg, style: const TextStyle(color: kPaper, fontSize: 13)),
      backgroundColor: kInk,
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

Future<void> openSourceUrl(
  BuildContext context,
  String rawUrl, {
  required bool ar,
}) async {
  final trimmed = rawUrl.trim();
  if (trimmed.isEmpty) return;
  final uri = Uri.tryParse(trimmed);
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) return;
  var launched = false;
  try {
    launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    launched = false;
  }
  if (!launched && context.mounted) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          ar ? 'تعذّر فتح الرابط على الجهاز ده.' : 'Could not open the link on this device.',
          style: const TextStyle(color: kPaper, fontSize: 13),
        ),
        backgroundColor: kConflict,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Compact tactile button that keeps a minimum 48dp touch target while staying
/// visually aligned with the warm paper/ink editorial aesthetic.
class EditorialActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String semanticLabel;
  final VoidCallback onTap;
  const EditorialActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(2),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 15, color: kMuted),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: kInk,
                      fontWeight: FontWeight.w500,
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
