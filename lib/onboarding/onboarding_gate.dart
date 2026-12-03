// Issue #16. İlk açılışta onboarding_done tercihini kontrol eden yönlendirici kapı.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../levels/level_select_screen.dart';
import 'onboarding_screen.dart';

class OnboardingGate extends StatefulWidget {
  const OnboardingGate({super.key});

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  bool? _done;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    final done = prefs.getBool(onboardingDonePrefKey) ?? false;
    if (!mounted) return;
    setState(() => _done = done);
  }

  @override
  Widget build(BuildContext context) {
    return switch (_done) {
      null => const Scaffold(),
      true => const LevelSelectScreen(),
      false => const OnboardingScreen(),
    };
  }
}
