import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../main.dart';
import '../../models/loginuser_model.dart';
import '../../provider/auth_provider.dart';
import '../../services/notification_service.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/appcolors.dart';
import '../widgets/starpainter.dart';
import '../widgets/widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<Offset> _slide;
  late Animation<double> _fade;
  final List<Offset> _stars = generateStars(50);
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();


  bool _hidePassword = true;
  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _slide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeIn);
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // ───────── VALIDATION ─────────

    if (!_validateEmail(email)) {
      _showError('Invalid Email', 'Please enter a valid email');
      return;
    }

    if (!_validatePassword(password)) {
      _showError('Weak Password', 'Password must be at least 8 characters');
      return;
    }

    final auth = context.read<AuthProvider>();

    final success = await auth.loginUser(
      Loginuser(
        email: email,
        password: password,
      ),
    );

    if (!mounted) return;

    // ───────── RESULT HANDLING ─────────

    if (success) {


      AppSnackBar.show(
        context: context,
        title: 'Success',
        message: 'Login successful',
        isError: false,
      );

      Navigator.pushReplacementNamed(context, '/main');
    } else {

      AppSnackBar.show(
        context: context,
        title: 'Login Failed',
        message: auth.errorMessage.isNotEmpty
            ? auth.errorMessage
            : 'Network or server error',
      );
    }
  }

  bool _validateEmail(String email) {
    if (email.isEmpty) {
      _showError('Missing Email', 'Please enter email');
      return false;
    }

    final emailRegex =
    RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(email)) {
      return false;
    }

    return true;
  }

  bool _validatePassword(String password) {
    if (password.isEmpty) {
      _showError('Missing Password', 'Please enter password');
      return false;
    }

    if (password.length < 8) {
      return false;
    }

    return true;
  }

  void _showError(String title, String message) {
    AppSnackBar.show(
      context: context,
      title: title,
      message: message,
    );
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
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: FadeTransition(
                  opacity: _fade,
                  child: SlideTransition(
                    position: _slide,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),
                        const AppLogoTitle(logoSize: 70),
                        const SizedBox(height: 36),
                        _buildCard(),
                        const SizedBox(height: 28),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Don't have an account? ",
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(
                                  context, '/register'),
                              child: const Text(
                                'Sign Up',
                                style: TextStyle(
                                  color: AppColors.gold,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard() {
    final auth = context.watch<AuthProvider>();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppGradients.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.divider, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome Back',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              fontFamily: 'Georgia',
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Sign in to continue your spiritual journey',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 24),
          AppTextField(
            hint: 'Email Address',
            icon: Icons.email_outlined,
            controller: _emailController,
          ),
          const SizedBox(height: 14),
          AppTextField(
            hint: 'Password',
            icon: Icons.lock_outline,
            controller: _passwordController,
            obscure: _hidePassword,

            suffixIcon: IconButton(
              icon: Icon(
                _hidePassword
                    ? Icons.visibility_off
                    : Icons.visibility,
                color: AppColors.textMuted,
              ),
              onPressed: () {
                setState(() {
                  _hidePassword = !_hidePassword;
                });
              },
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () {
                Navigator.pushReplacementNamed(context, '/forgot');

              },
              child: const Text(
                'Forgot Password?',
                style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),

          auth.loginLoading
              ? const Center(
            child: CircularProgressIndicator(
              color: AppColors.gold,
            ),
          )
              : GoldButton(
            label: 'LOGIN TO YOUR ACCOUNT',
            onPressed: _handleLogin,
          ),
          const SizedBox(height: 22),
          const OrnamentDivider(),
          const SizedBox(height: 22),
          // GoldOutlineButton(
          //   label: 'CONTINUE AS GUEST',
          //   onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
          // ),
        ],
      ),
    );
  }
}