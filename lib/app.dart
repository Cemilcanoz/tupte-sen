// Ortak dosya. Herkes PR ile ekleme yapabilir; birleştirmeyi orkestratör (Cemil) yapar.
import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'core/system_ui.dart';
import 'onboarding/onboarding_gate.dart';

class TupteSenApp extends StatelessWidget {
  const TupteSenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.mode,
      builder: (context, mode, _) => MaterialApp(
        title: 'Tüpte Sen',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
        // #38: durum/gezinme çubuğu ikonları açık/koyu temaya uysun.
        builder: SystemUi.wrap,
        home: const OnboardingGate(),
      ),
    );
  }
}
