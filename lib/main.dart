import 'package:flutter/material.dart';
import 'app.dart';
import 'core/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppTheme.load();
  runApp(const TupteSenApp());
}
