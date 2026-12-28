import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:masader/application/providers.dart';
import 'package:masader/domain/pack_models.dart';
import 'package:masader/l10n/strings.dart';
import 'package:masader/theme.dart';
import 'package:masader/ui/shell.dart';

class MasaderApp extends StatelessWidget {
  final Future<List<Pack>>? packsFuture;
  const MasaderApp({super.key, this.packsFuture});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        if (packsFuture != null)
          packsProvider.overrideWith((ref) => packsFuture!),
      ],
      child: const _MasaderRoot(),
    );
  }
}

class _MasaderRoot extends ConsumerWidget {
  const _MasaderRoot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arabic = ref.watch(arabicLocaleProvider);
    final packsAsync = ref.watch(packsProvider);
    final s = Strings(arabic);

    return MaterialApp(
      title: s.appTitle,
      debugShowCheckedModeBanner: false,
      locale: Locale(arabic ? 'ar' : 'en'),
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
        textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
        child: child ?? const SizedBox.shrink(),
      ),
      home: packsAsync.when(
        error: (err, _) => Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Text('$err', textAlign: TextAlign.center),
            ),
          ),
        ),
        loading: () => Scaffold(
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
        ),
        data: (packs) => Shell(
          packs: packs,
          strings: s,
          arabic: arabic,
          onToggleLang: () => ref.read(arabicLocaleProvider.notifier).toggle(),
        ),
      ),
    );
  }
}
