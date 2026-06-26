// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/dashboard_provider.dart';
import 'controllers/service_provider.dart';
import 'controllers/customer_provider.dart';
import 'controllers/bill_provider.dart';

import 'views/register_view.dart';
import 'views/login_view.dart';
import 'views/dashboard_admin.dart';
import 'views/dashboard_customer.dart';
import 'views/profile_view.dart';
import 'views/service_view.dart';
import 'views/customer_view.dart';
import 'views/bill_view.dart';
import 'views/payment_view.dart';
import 'views/splash_screen.dart';
import 'views/onboarding_view.dart';

void main() {
  runApp(const PDAMApp());
}

class PDAMApp extends StatelessWidget {
  const PDAMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ServiceProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
        ChangeNotifierProvider(create: (_) => BillProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
      ],
      child: MaterialApp(
        title: 'PDAM App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2196F3),
            primary: const Color(0xFF2196F3),
            secondary: const Color(0xFF0288D1),
          ),
          scaffoldBackgroundColor: const Color(0xFFF5F5F5),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF2196F3),
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
        ),

        // Splash screen utama
        home: const SplashScreen(),

        routes: {
          '/register': (_) => const RegisterView(),
          '/login': (_) => const LoginView(),
          '/dashboard_admin': (_) => const DashboardAdmin(),
          '/dashboard_customer': (_) => const DashboardCustomer(),
          '/profile': (_) => const ProfileView(),
          '/service': (_) => const ServiceView(),
          '/customer': (_) => const CustomerView(),
          '/payment': (_) => const PaymentView(),
          '/onboarding': (_) => const OnboardingView(),
        },
      ),
    );
  }
}