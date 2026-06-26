// lib/views/splash_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _slideAnim;
  late Animation<double> _scaleAnim;
  late Animation<double> _floatingAnim;

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _slideAnim = Tween<double>(
      begin: 20,
      end: 0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );
    _scaleAnim = Tween<double>(
      begin: 0.75,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _floatingAnim = Tween<double>(
      begin: -6,
      end: 6,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _controller.repeat(
      reverse: true,
    );

    Future.delayed(
      const Duration(milliseconds: 2800),
      _navigate,
    );
  }

Future<void> _navigate() async {
  if (!mounted) return;
  final prefs = await SharedPreferences.getInstance();
  final onboardingDone = prefs.getBool('onboarding_done') ?? false;
  final status = prefs.getString('status') ?? '';
  final role = prefs.getString('role') ?? '';

  if (!mounted) return;

  // 🔥 PERBAIKAN: Cek status login dengan lebih akurat
  final isLoggedIn = status == 'logged_in' && role.isNotEmpty && prefs.containsKey('token');
  
  if (!onboardingDone) {
    Navigator.pushReplacementNamed(context, '/onboarding');
  } else if (isLoggedIn) {
    Navigator.pushReplacementNamed(
      context,
      role == 'ADMIN' ? '/dashboard_admin' : '/dashboard_customer',
    );
  } else {
    Navigator.pushReplacementNamed(context, '/onboarding');
  }
}

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2563EB),
      body: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          Center(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: AnimatedBuilder(
                animation: _slideAnim,
                builder: (_, child) => Transform.translate(
                  offset: Offset(0, _slideAnim.value),
                  child: child,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (_, child) {
                        return Transform.translate(
                          offset: Offset(
                            0,
                            _floatingAnim.value,
                          ),
                          child: Transform.scale(
                            scale: _scaleAnim.value,
                            child: child,
                          ),
                        );
                      },
                      child: Image.asset(
                        'assets/LogoSplashScreen.png',
                        width: 110,
                        height: 110,
                        fit: BoxFit.contain,
                        color: Colors.white,
                        colorBlendMode: BlendMode.srcIn,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.water_drop_rounded,
                          size: 100,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // HYDROVA
                    FadeTransition(
                      opacity: _fadeAnim,
                      child: const Text(
                        'Hydrova',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFF6F7F9),
                          fontFamily: 'WixMadeforDisplay',
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // TAGLINE
                    const Text(
                      'Reliable Water Service Management',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFECEEF2),
                        fontFamily: 'WixMadeforDisplay',
                        fontSize: 14,
                        fontWeight: FontWeight.w100,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 48,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: const Text(
                'Powered by PDAM',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFF6F7F9),
                  fontFamily: 'WixMadeforText',
                  fontSize: 11,
                  fontWeight: FontWeight.w100,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
