// lib/views/onboarding_view.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/alert.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ──────────────────────────────────────────────────────────
// Data model for each onboarding slide
// ──────────────────────────────────────────────────────────
class _OnboardingData {
  final String imagePath;    // put your asset here
  final IconData fallbackIcon;
  final String title;
  final String subtitle;

  const _OnboardingData({
    required this.imagePath,
    required this.fallbackIcon,
    required this.title,
    required this.subtitle,
  });
}

const _pages = [
  _OnboardingData(
    imagePath: 'assets/onboarding1.png',
    fallbackIcon: Icons.bar_chart_rounded,
    title: 'Pantau Penggunaan Air\ndengan Mudah',
    subtitle:
        'Lacak penggunaan air bulanan Anda dan dapatkan informasi terkini tentang tagihan terbaru Anda.',
  ),
  _OnboardingData(
    imagePath: 'assets/onboarding2.png',
    fallbackIcon: Icons.receipt_long_rounded,
    title: 'Pembayaran cepat dan Aman',
    subtitle:
        'Unggah bukti pembayaran dan verifikasi tagihan Anda dengan cepat melalui Hydrova.',
  ),
  _OnboardingData(
    imagePath: 'assets/onboarding3.png',
    fallbackIcon: Icons.notifications_active_rounded,
    title: 'kelola Layanan Secara Efisien',
    subtitle:
        'Hydrova membantu administrator mengelola pelanggan, tagihan dan layanan air disatu tempat.',
  ),
];

// ──────────────────────────────────────────────────────────
// OnboardingView
// ──────────────────────────────────────────────────────────
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final _pageCtrl = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _goToLogin() async {
    // Mark onboarding as seen so it won't show again
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

    // ── "Daftar" bottom sheet ──────────────────────────────────
  void _showRegisterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // drag handle
            Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: const Color(0xFFDDDDDD),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Robot illustration placeholder
            Container(            
              child: const Image(
                image: AssetImage('assets/yakinkah.png'),
                width: 200, height: 200,
                fit: BoxFit.contain,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Butuh Akun Hydrova?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Untuk mengakses Hydrova, silakan hubungi administrator PDAM setempat Anda. Akun Anda akan dibuat oleh admin.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF888888),
                height: 1.6,
              ),
            ),

            const SizedBox(height: 28),

            // WhatsApp button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  // TODO: replace with your admin's WhatsApp number
                  // launchUrl(Uri.parse('https://wa.me/628xxxxxxxxxx'));
                  AlertMessage().showAlert(
                    context,
                    'Hubungi admin via WhatsApp',
                  );
                },
                icon: const Icon(Icons.chat_rounded, size: 20),
                label: const Text(
                  'Contact via WhatsApp',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Call Admin button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  // TODO: replace with your admin's phone number
                  // launchUrl(Uri.parse('tel:+628xxxxxxxxxx'));
                  AlertMessage().showAlert(context, 'Menghubungi admin...');
                },
                icon: const Icon(Icons.call_rounded, size: 20),
                label: const Text(
                  'Call Admin',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF3B5BDB),
                  side: const BorderSide(
                      color: Color(0xFF3B5BDB), width: 1.2),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),         
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: SafeArea(
        child: Column(
          children: [
            // ── Illustration area (PageView) ──────────────────────
            SizedBox(
              height: size.height * 0.52,
              child: PageView.builder(
                controller: _pageCtrl,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (_, i) =>
                    _IllustrationSlide(data: _pages[i]),
              ),
            ),

            // ── Text + dots + buttons ─────────────────────────────
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Title
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.15),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        _pages[_currentPage].title,
                        key: ValueKey(_pages[_currentPage].title),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Subtitle
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.15),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        _pages[_currentPage].subtitle,
                        key: ValueKey(_pages[_currentPage].subtitle),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF666666),
                          height: 1.6,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Dot indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pages.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOutCubic,                          
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == i ? 20 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: _currentPage == i
                                ? const Color(0xFF3B5BDB)
                                : const Color(0xFFD0D0D0),
                          ),
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Masuk button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _goToLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B5BDB),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Hubungi Admin button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton(
                        onPressed: _showRegisterSheet,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF3B5BDB),
                          side: const BorderSide(
                              color: Color(0xFF3B5BDB), width: 1.2),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text(
                          'Belum punya akun? Hubungi Admin',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// ──────────────────────────────────────────────────────────
// Single illustration slide
// ──────────────────────────────────────────────────────────
class _IllustrationSlide extends StatefulWidget {
  final _OnboardingData data;

  const _IllustrationSlide({
    required this.data,
  });

  @override
  State<_IllustrationSlide> createState() =>
      _IllustrationSlideState();
}

class _IllustrationSlideState
    extends State<_IllustrationSlide>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatingAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _floatingAnimation = Tween<double>(
      begin: -8,
      end: 8,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _StripePainter(),
        ),

        Center(
          child: AnimatedBuilder(
            animation: _floatingAnimation,
            builder: (_, child) {
              return Transform.translate(
                offset: Offset(
                  0,
                  _floatingAnimation.value,
                ),
                child: child,
              );
            },
            child: Image.asset(
              widget.data.imagePath,
              fit: BoxFit.contain,
              height:
                  MediaQuery.of(context).size.height *
                      0.38,
              errorBuilder: (_, __, ___) =>
                  _FallbackIllustration(
                icon: widget.data.fallbackIcon,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────
// Vertical stripe pattern painter (matches Figma design)
// ──────────────────────────────────────────────────────────
class _StripePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFFFFF).withOpacity(0.30)
      ..style = PaintingStyle.fill;

    // Draw 6 evenly spaced vertical stripe bands
    const stripeCount = 6;
    final stripeWidth = size.width / (stripeCount * 2);

    for (int i = 0; i < stripeCount; i++) {
      final x = i * stripeWidth * 2 + stripeWidth * 0.5;
      canvas.drawRect(
        Rect.fromLTWH(x, 0, stripeWidth, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ──────────────────────────────────────────────────────────
// Fallback illustration (shows when asset image is missing)
// ──────────────────────────────────────────────────────────
class _FallbackIllustration extends StatelessWidget {
  final IconData icon;
  const _FallbackIllustration({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.50),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 80, color: const Color(0xFF3B5BDB)),
    );
  }
}