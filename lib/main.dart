import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'providers/quotes_provider.dart';
import 'providers/materials_provider.dart';
import 'providers/monuments_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/wizard_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Firebase not configured yet — app runs with local sample data
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QuotesProvider()),
        ChangeNotifierProvider(create: (_) => MaterialsProvider()),
        ChangeNotifierProvider(create: (_) => MonumentsProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => WizardProvider()),
      ],
      child: const KamieniarzApp(),
    ),
  );
}
