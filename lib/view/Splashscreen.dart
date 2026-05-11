import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:untitled/provider/auth_provider.dart';
import 'package:untitled/view/widgets/appcolors.dart';
import 'package:untitled/view/widgets/starpainter.dart';
import 'package:untitled/view/widgets/widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<double> _scale;
  final List<Offset> _stars = generateStars(60);

  @override
  void initState() {
    super.initState();

    // ── Animation setup ──────────────────────────────────────────────────
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _controller.forward();

    // ── Check Hive login state and route accordingly ──────────────────────
    _checkLoginAndNavigate();
  }

  Future<void> _checkLoginAndNavigate() async {
    // Wait for splash animation to feel complete
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    final loggedIn = await auth.isLoggedIn();

    if (!mounted) return;

    if (loggedIn) {
      // ✅ Already logged in → go directly to Home
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      // ✅ Not logged in → go to Login
      Navigator.pushReplacementNamed(context, '/login');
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
      body: Container(
        decoration: BoxDecoration(gradient: AppGradients.background),
        child: Stack(
          children: [
            CustomPaint(
              painter: StarsPainter(_stars),
              child: const SizedBox.expand(),
            ),
            Center(
              child: FadeTransition(
                opacity: _fadeIn,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppLogo(size: 100),
                      const SizedBox(height: 24),
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            AppGradients.gold.createShader(bounds),
                        child: const Text(
                          'Daily Blessings',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 2,
                            fontFamily: 'Georgia',
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Inspiring Your Daily Walk with God',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 60),
                      SizedBox(
                        width: 200,
                        // ── Manual button: only shown if user hasn't logged in ──
                        child: GoldButton(
                          label: 'BEGIN YOUR JOURNEY',
                          onPressed: () =>
                              Navigator.pushReplacementNamed(context, '/login'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}