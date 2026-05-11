import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/forgotuser_mode.dart';
import '../../provider/auth_provider.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/appcolors.dart';
import '../widgets/starpainter.dart';
import '../widgets/widgets.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword>
    with SingleTickerProviderStateMixin {

  late AnimationController _anim;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  final List<Offset> _stars = generateStars(50);

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _hidePassword = true;
  bool _hideConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));

    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeIn);

    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  // RESET PASSWORD ACTION (FIXED)
  // ─────────────────────────────────────────────
  Future<void> _handleResetPassword() async {

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirm = _confirmPasswordController.text.trim();

    // ─────────────────────────────
    // 1. EMPTY CHECK
    // ─────────────────────────────
    if (name.isEmpty || email.isEmpty || password.isEmpty || confirm.isEmpty) {
      AppSnackBar.show(
        context: context,
        title: 'Missing Details',
        message: 'Please fill all fields',
      );
      return;
    }

    // ─────────────────────────────
    // 2. EMAIL VALIDATION
    // ─────────────────────────────
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(email)) {
      AppSnackBar.show(
        context: context,
        title: 'Invalid Email',
        message: 'Please enter valid email',
      );
      return;
    }

    // ─────────────────────────────
    // 3. PASSWORD LENGTH CHECK
    // ─────────────────────────────
    if (password.length < 8) {
      AppSnackBar.show(
        context: context,
        title: 'Weak Password',
        message: 'Password must be at least 8 characters',
      );
      return;
    }

    // ─────────────────────────────
    // 4. CONFIRM PASSWORD MATCH
    // ─────────────────────────────
    if (password != confirm) {
      AppSnackBar.show(
        context: context,
        title: 'Password Mismatch',
        message: 'Both passwords must match',
      );
      return;
    }

    final auth = context.read<AuthProvider>();

    try {

      final success = await auth.forgotPassword(
        ForgotPasswordModel(
          fullname: name,
          email: email,
          newPassword: password,
          confirmPassword: confirm,
        ),
      );

      if (!mounted) return;

      // ─────────────────────────────
      // 5. SUCCESS RESPONSE
      // ─────────────────────────────
      if (success) {

        AppSnackBar.show(
          context: context,
          title: 'Success',
          message: 'Password reset successful',
          isError: false,
        );

        Navigator.pushReplacementNamed(context, '/login');
      }

      // ─────────────────────────────
      // 6. BACKEND ERROR RESPONSE
      // ─────────────────────────────
      else {

        AppSnackBar.show(
          context: context,
          title: 'Reset Failed',
          message: auth.errorMessage.isNotEmpty
              ? auth.errorMessage
              : 'Something went wrong',
        );
      }

    } catch (e) {

      // ─────────────────────────────
      // 7. NETWORK / INTERNET ERROR
      // ─────────────────────────────
      AppSnackBar.show(
        context: context,
        title: 'Network Error',
        message: 'Please check your internet connection',
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    final auth = context.watch<AuthProvider>();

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
                      children: [

                        const SizedBox(height: 30),

                        const AppLogoTitle(logoSize: 60),

                        const SizedBox(height: 30),

                        _buildCard(auth),

                        const SizedBox(height: 30),

                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text(
                            'Back to Login',
                            style: TextStyle(
                              color: AppColors.gold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),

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

  Widget _buildCard(AuthProvider auth) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppGradients.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text(
            'Reset Password',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 24),

          AppTextField(
            hint: 'Full Name',
            icon: Icons.person_outline,
            controller: _nameController,
          ),

          const SizedBox(height: 14),

          AppTextField(
            hint: 'Email Address',
            icon: Icons.email_outlined,
            controller: _emailController,
          ),

          const SizedBox(height: 14),

          AppTextField(
            hint: 'New Password',
            icon: Icons.lock_outline,
            obscure: _hidePassword,
            controller: _passwordController,
            suffixIcon: IconButton(
              icon: Icon(
                _hidePassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () {
                setState(() => _hidePassword = !_hidePassword);
              },
            ),
          ),

          const SizedBox(height: 14),

          AppTextField(
            hint: 'Confirm Password',
            icon: Icons.lock_outline,
            obscure: _hideConfirmPassword,
            controller: _confirmPasswordController,
            suffixIcon: IconButton(
              icon: Icon(
                _hideConfirmPassword
                    ? Icons.visibility_off
                    : Icons.visibility,
              ),
              onPressed: () {
                setState(() => _hideConfirmPassword = !_hideConfirmPassword);
              },
            ),
          ),

          const SizedBox(height: 20),

          auth.forgotLoading
              ? const Center(
            child: CircularProgressIndicator(
              color: AppColors.gold,
            ),
          )
              : GoldButton(
            label: 'RESET PASSWORD',
            onPressed: _handleResetPassword,
          ),
        ],
      ),
    );
  }
}