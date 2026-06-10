import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/utils/fcm_service.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/payment_repository.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/payment_provider.dart';
import 'presentation/providers/device_status_provider.dart';
import 'presentation/views/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  unawaited(_initializeFirebaseServices());
  runApp(const MyApp());
}

Future<void> _initializeFirebaseServices() async {
  try {
    await Firebase.initializeApp();
    await FcmService.initialize();
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Repositories (can also use get_it for dependency injection, but we are keeping it simple with Provider for now)
        Provider<AuthRepository>(create: (_) => AuthRepository()),
        Provider<PaymentRepository>(create: (_) => PaymentRepository()),

        // State Management Providers
        ChangeNotifierProxyProvider<AuthRepository, AuthProvider>(
          create: (context) => AuthProvider(context.read<AuthRepository>()),
          update: (context, authRepo, previous) =>
              previous ?? AuthProvider(authRepo),
        ),
        ChangeNotifierProxyProvider<PaymentRepository, PaymentProvider>(
          create: (context) =>
              PaymentProvider(context.read<PaymentRepository>()),
          update: (context, payRepo, previous) =>
              previous ?? PaymentProvider(payRepo),
        ),
        ChangeNotifierProvider(create: (_) => DeviceStatusProvider()),
      ],
      child: MaterialApp(
        title: 'PayLock',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0F766E),
            primary: const Color(0xFF0F766E),
            secondary: const Color(0xFFEAB308),
            surface: const Color(0xFFF8FAFC),
            error: const Color(0xFFDC2626),
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF8FAFC),
          fontFamily: 'Roboto',
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            foregroundColor: Color(0xFF0F172A),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: const Color(0xFF0F766E),
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: Color(0xFF0F766E),
                width: 1.5,
              ),
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
