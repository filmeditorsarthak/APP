import 'package:cinexa/providers/auth_provider.dart';
import 'package:cinexa/screens/auth/login_screen.dart';
import 'package:cinexa/screens/auth/splash_screen.dart';
import 'package:cinexa/screens/home_screen.dart';
import 'package:cinexa/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: const CinexaApp(),
    ),
  );
}

class CinexaApp extends StatelessWidget {
  const CinexaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CINEXA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const AppGate(),
      routes: {
        '/login': (_) => const LoginScreen(),
      },
    );
  }
}

class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isLoading) {
      return const SplashScreen();
    }

    if (auth.currentUser == null) {
      return const LoginScreen();
    }

    return const HomeScreen();
  }
}
