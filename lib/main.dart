import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // 1. Firebase import
import 'package:zahrancleaning/auth_service.dart';
import 'package:zahrancleaning/models/supervisor.dart';
import 'package:zahrancleaning/screens/dashboard_screen.dart';
import 'firebase_options.dart'; // 2. Firebase options import
import 'package:provider/provider.dart';
import 'l10n/app_localizations.dart';
import 'screens/login_screen.dart'; // Login screen
import 'services/language_provider.dart'; // Naya provider
import 'services/app_data_service.dart';
import 'services/inventory_provider.dart'; // Naya inventory provider
import 'services/user_provider.dart'; // User provider
import 'services/task_service.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Web Push (VAPID) key for Firebase Messaging on Web. Leave empty if not set.
const String kWebVapidKey = '';

// Background handler for FCM (must be a top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> initializeFlutterFire() async {
  WidgetsFlutterBinding.ensureInitialized();
  
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Initialize App Check
    try {
      const String recaptchaV3SiteKey = '6LclyKwrAAAAAOSkSldJNsUDVACXPvfzt35ET1Uj';
      if (kIsWeb) {
        if (recaptchaV3SiteKey.isNotEmpty) {
          await FirebaseAppCheck.instance.activate(
            webProvider: ReCaptchaV3Provider(recaptchaV3SiteKey),
          );
        } else {
          debugPrint('Skipping App Check on web: no reCAPTCHA key configured');
        }
      } else {
        await FirebaseAppCheck.instance.activate(
          androidProvider: kReleaseMode 
              ? AndroidProvider.playIntegrity 
              : AndroidProvider.debug,
          appleProvider: kReleaseMode 
              ? AppleProvider.appAttest 
              : AppleProvider.debug,
        );
      }
    } catch (e) {
      debugPrint('App Check activation failed: $e');
      // Continue even if App Check fails
    }

    // Initialize Firebase Messaging
    String? token;
    try {
      final messaging = FirebaseMessaging.instance;
      // Request permission (iOS/web)
      await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        sound: true,
        provisional: false,
      );
      
      // Register background handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
      
      // Get FCM token
      const String webVapidKey = kWebVapidKey;
      if (kIsWeb) {
        token = webVapidKey.isNotEmpty
            ? await messaging.getToken(vapidKey: webVapidKey)
            : await messaging.getToken();
      } else {
        token = await messaging.getToken();
      }
      
      if (token != null) {
        await saveDeviceToken(token);
      }
    } catch (e) {
      debugPrint('Firebase Messaging init failed: $e');
    }
    
    return token;
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
    rethrow;
  }
}

void main() async {
  try {
    await initializeFlutterFire();
    runApp(const ZahranApp());
  } catch (e) {
    debugPrint('Failed to initialize Firebase: $e');
    // Run the app anyway, but it might have limited functionality
    runApp(const ZahranApp());
  }

  // Store token at device level (works even if no user is logged in)
  Future<void> saveDeviceToken(String token) async {
    final doc = FirebaseFirestore.instance.collection('deviceTokens').doc(token);
    await doc.set({
      'token': token,
      'platform': kIsWeb ? 'web' : 'mobile',
      'updatedAt': FieldValue.serverTimestamp(),
      'app': 'zahran-cleaning',
      // This may be set later when user logs in
      'userId': FirebaseAuth.instance.currentUser?.uid,
    }, SetOptions(merge: true));
  }

  Future<void> saveTokenToFirestore(String token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('fcmTokens')
        .doc(token);
    await doc.set({
      'token': token,
      'platform': kIsWeb ? 'web' : 'mobile',
      'updatedAt': FieldValue.serverTimestamp(),
      'app': 'zahran-cleaning',
    }, SetOptions(merge: true));
  }

  if (token != null) {
    await saveDeviceToken(token);
    await saveTokenToFirestore(token);
    // Subscribe to a general supervisors topic (optional broadcast)
    if (!kIsWeb) {
      await FirebaseMessaging.instance.subscribeToTopic('supervisors');
    }
  }

  // Keep token in sync on refresh
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    try {
      await saveDeviceToken(newToken);
      await saveTokenToFirestore(newToken);
    } catch (e) {
      debugPrint('onTokenRefresh handling failed: $e');
    }
  });

  // Save token when user logs in
  FirebaseAuth.instance.authStateChanges().listen((user) async {
    if (user != null) {
      final t = await FirebaseMessaging.instance.getToken(
          vapidKey: kIsWeb && kWebVapidKey.isNotEmpty ? kWebVapidKey : null);
      if (t != null) {
        try {
          await saveTokenToFirestore(t);
        } catch (e) {
          debugPrint('Saving token for logged-in user failed: $e');
        }
      }
      // Subscribe to per-supervisor topic so backend can target even if app closed
      // If you have a distinct supervisorId separate from auth uid, replace below
      final supervisorTopic = 'supervisor_${user.uid}';
      if (!kIsWeb) {
        await FirebaseMessaging.instance.subscribeToTopic(supervisorTopic);
      }

      // Also subscribe using profileId if present on users/{uid}
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        final data = userDoc.data();
        final profileId = (data?['profileId'] ?? data?['id'] ?? data?['supervisorId'])?.toString();
        if (profileId != null && profileId.isNotEmpty) {
          final profileTopic = 'supervisor_$profileId';
          if (!kIsWeb) {
            await FirebaseMessaging.instance.subscribeToTopic(profileTopic);
          }
        }
      } catch (_) {}
    }
    else {
      // Optionally unsubscribe when logging out if you need strict isolation
      // Without knowing the previous uid here, we can't unsubscribe per-user topic safely.
    }
  });

  // Listen to foreground messages and show a lightweight in-app banner
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    final title = message.notification?.title ?? 'Notification';
    final body = message.notification?.body ?? '';
    // Need a context to show SnackBar; defer to next frame after runApp by using WidgetsBinding
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = ZahranApp.navigatorKey.currentContext;
      if (ctx != null) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(content: Text('$title: $body'), behavior: SnackBarBehavior.floating),
        );
      }
    });
  });
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppDataService()),
         ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(
          create: (_) => InventoryProvider(),
        ), // Naya inventory provider
        ChangeNotifierProvider(create: (_) => TaskService()),
        ChangeNotifierProvider(create: (_) => UserProvider()), // User provider
        StreamProvider<List<Supervisor>>(
          create: (context) =>
              context.read<AppDataService>().getSupervisorsStream(),
          initialData: const [], // Avoid null issues
          
        ),
      ],
      
      child: const ZahranApp(),
    ),
  );
}

class ZahranApp extends StatelessWidget {
  const ZahranApp({super.key});

  // A global key to let us show SnackBars from foreground FCM handler
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    // LanguageProvider se zaban ki mojooda state hasil karein
    final languageProvider = Provider.of<LanguageProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Zahran Cleaning',
      navigatorKey: ZahranApp.navigatorKey,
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
      home: 
      const LoginScreen(),
    );
  }
}
