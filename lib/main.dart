import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // 1. Firebase import
import 'firebase_options.dart'; // 2. Firebase options import
import 'package:provider/provider.dart';
import 'l10n/app_localizations.dart';
import 'screens/login_screen.dart'; // Login screen
import 'services/language_provider.dart'; // Naya provider
import 'services/app_data_service.dart';
import 'services/inventory_provider.dart'; // Naya inventory provider
import 'services/user_provider.dart'; // User provider

void main() async {
  // 3. async
  WidgetsFlutterBinding.ensureInitialized(); // 4. Ensure binding
  await Firebase.initializeApp(
    // 5. Firebase init

    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppDataService()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(
          create: (_) => InventoryProvider(),
        ), // Naya inventory provider
        ChangeNotifierProvider(create: (_) => UserProvider()), // User provider
      ],
      child: const ZahranApp(),
    ),
  );
}

class ZahranApp extends StatelessWidget {
  const ZahranApp({super.key});

  @override
  Widget build(BuildContext context) {
    // LanguageProvider se zaban ki mojooda state hasil karein
    final languageProvider = Provider.of<LanguageProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Zahran Cleaning',
      theme: ThemeData(
        fontFamily: 'Poppins',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),

      // Localization ka setup
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: languageProvider.isArabic
          ? const Locale('ar')
          : const Locale('en'),

      // App ki shuruaat LoginScreen se hogi
      home: const LoginScreen(),
    );
  }
}
