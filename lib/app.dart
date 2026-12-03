// Ortak dosya. Herkes PR ile ekleme yapabilir; birleştirmeyi orkestratör (Cemil) yapar.
import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'l10n/l10n.dart';
import 'onboarding/onboarding_gate.dart';

class TupteSenApp extends StatelessWidget {
  const TupteSenApp({super.key, this.locale});

  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.mode,
      builder: (context, mode, _) => MaterialApp(
        title: 'Tüpte Sen',
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
        home: const OnboardingGate(),
      ),
    );
  }
}
