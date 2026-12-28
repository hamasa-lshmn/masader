import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:masader/data/pack_parser.dart';
import 'package:masader/domain/pack_models.dart';
import 'package:masader/l10n/strings.dart';
import 'package:masader/theme.dart';
import 'package:masader/ui/shell.dart';

class MasaderApp extends StatefulWidget {
  final Future<List<Pack>>? packsFuture;
  const MasaderApp({super.key, this.packsFuture});
  @override
  State<MasaderApp> createState() => _MasaderAppState();
}

class _MasaderAppState extends State<MasaderApp> {
  bool _arabic = true;
  late Future<List<Pack>> _future;
  @override
  void initState() {
    super.initState();
    _future = widget.packsFuture ?? _loadPacks();
  }

  void _toggle() => setState(() => _arabic = !_arabic);

  @override
  Widget build(BuildContext context) {
    final s = Strings(_arabic);
    return MaterialApp(
      title: s.appTitle,
      debugShowCheckedModeBanner: false,
      locale: Locale(_arabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kPaper,
        fontFamily: 'PlexArabic',
        colorScheme: ColorScheme.fromSeed(
          seedColor: kConflict,
          brightness: Brightness.light,
          surface: kPaper,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: kInk, fontSize: 16, height: 1.85),
          bodySmall: TextStyle(color: kMuted, fontSize: 13, height: 1.7),
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: _arabic ? TextDirection.rtl : TextDirection.ltr,
        child: child ?? const SizedBox.shrink(),
      ),
      home: FutureBuilder<List<Pack>>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Text('${snap.error}', textAlign: TextAlign.center),
                ),
              ),
            );
          }
          if (!snap.hasData) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.6,
                        color: kMuted,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      s.loading,
                      style: const TextStyle(color: kMuted, fontSize: 14),
                    ),
                  ],
                ),
              ),
            );
          }
          return Shell(
            packs: snap.data!,
            strings: s,
            arabic: _arabic,
            onToggleLang: _toggle,
          );
        },
      ),
    );
  }

  Future<List<Pack>> _loadPacks() async {
    const files = [
      'assets/packs/evolution.json',
      'assets/packs/coffee.json',
      'assets/packs/vitamind.json',
    ];
    final out = <Pack>[];
    for (final f in files) {
      final raw = await rootBundle.loadString(f);
      out.add(parsePack(jsonDecode(raw) as Map<String, dynamic>));
    }
    return out;
  }
}

// ---------------------------------------------------------------------------
// Shared pieces
// ---------------------------------------------------------------------------
