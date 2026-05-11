

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/registeruser_model.dart';
import '../../provider/auth_provider.dart';
import '../../services/notification_service.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/appcolors.dart';
import '../widgets/starpainter.dart';
import '../widgets/widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<Offset> _slide;
  late Animation<double> _fade;
  final List<Offset> _stars = generateStars(50);

  bool _agreed = false;
  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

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
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ── Privacy Policy / Terms bottom sheet ──────────────────────────────────
  void _showLegalSheet(BuildContext context, {required bool isPrivacy}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LegalBottomSheet(isPrivacy: isPrivacy),
    );
  }

  // ── Register action ───────────────────────────────────────────────────────
  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirm = _confirmPasswordController.text.trim();

    // 1. EMPTY CHECK
    if (name.isEmpty || email.isEmpty || password.isEmpty || confirm.isEmpty) {
      AppSnackBar.show(
        context: context,
        title: 'Missing Details',
        message: 'Please fill all fields',
      );
      return;
    }

    // 2. EMAIL VALIDATION
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(email)) {
      AppSnackBar.show(
        context: context,
        title: 'Invalid Email',
        message: 'Enter a valid email address',
      );
      return;
    }

    // 3. PASSWORD LENGTH CHECK
    if (password.length < 8) {
      AppSnackBar.show(
        context: context,
        title: 'Weak Password',
        message: 'Password must be at least 8 characters',
      );
      return;
    }

    // 4. CONFIRM PASSWORD CHECK
    if (password != confirm) {
      AppSnackBar.show(
        context: context,
        title: 'Mismatch',
        message: 'Passwords do not match',
      );
      return;
    }

    final auth = context.read<AuthProvider>();

    final success = await auth.registerUser(
      RegisterUser(
        fullname: name,
        email: email,
        password: password,
        confirmPassword: confirm,
      ),
    );

    if (!mounted) return;

    // 5. NETWORK / BACKEND ERROR HANDLING (IMPORTANT)
    if (!success) {
      AppSnackBar.show(
        context: context,
        title: 'Error',
        message: auth.errorMessage.isNotEmpty
            ? auth.errorMessage
            : 'Network or server error',
      );
      return;
    }


    // SUCCESS
    AppSnackBar.show(
      context: context,
      title: 'Success',
      message: 'Account created successfully',
      isError: false,
    );

    Navigator.pushReplacementNamed(context, '/main');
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
                      children: [
                        const SizedBox(height: 30),
                        const AppLogoTitle(logoSize: 60),
                        const SizedBox(height: 30),
                        _buildCard(),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Already have an account? ',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: const Text(
                                'Login',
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
            'Create Your Account',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              fontFamily: 'Georgia',
            ),
          ),
          const SizedBox(height: 4),
          const AutoSizeText(
            maxLines: 2,
            minFontSize: 10,
            'Begin your journey of faith today',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 24),

          // ── Fields ──────────────────────────────────────────────────────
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
            hint: 'Password',
            icon: Icons.lock_outline,
            obscure: _hidePassword,
            controller: _passwordController,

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
                color: AppColors.textMuted,
              ),
              onPressed: () {
                setState(() {
                  _hideConfirmPassword =
                  !_hideConfirmPassword;
                });
              },
            ),
          ),
          const SizedBox(height: 16),

          // ── Checkbox ─────────────────────────────────────────────────────
          GestureDetector(
            onTap: () => setState(() => _agreed = !_agreed),
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                 padding: EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: _agreed ? AppColors.gold : AppColors.divider,
                      width: 1.5,
                    ),
                    gradient: _agreed ? AppGradients.gold : null,
                    color: _agreed ? null : Colors.transparent,
                  ),
                  child: _agreed
                      ? const Icon(Icons.check,
                      color: Color(0xFF1A0A2E), size: 14)
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                      children: [
                        const TextSpan(text: 'I agree to the '),
                        WidgetSpan(
                          child: GestureDetector(
                            onTap: () =>
                                _showLegalSheet(context, isPrivacy: false),
                            child: const Text(
                              'Terms of Service',
                              style: TextStyle(
                                color: AppColors.gold,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        const TextSpan(text: ' and '),
                        WidgetSpan(
                          child: GestureDetector(
                            onTap: () =>
                                _showLegalSheet(context, isPrivacy: true),
                            child: const Text(
                              'Privacy Policy',
                              style: TextStyle(
                                color: AppColors.gold,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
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
          const SizedBox(height: 22),

          // ── Button ───────────────────────────────────────────────────────
          auth.registerLoading
              ? const Center(
              child: CircularProgressIndicator(color: AppColors.gold))
              : GoldButton(
            label: 'BEGIN YOUR JOURNEY',
            onPressed: _handleRegister,
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Legal Bottom Sheet
// ════════════════════════════════════════════════════════════════════════════

class _LegalBottomSheet extends StatelessWidget {
  final bool isPrivacy;
  const _LegalBottomSheet({required this.isPrivacy});

  @override
  Widget build(BuildContext context) {
    return
     DraggableScrollableSheet(

      initialChildSize: 0.85,
      minChildSize: 0.65,
      maxChildSize: 0.95,

      expand: false,

      builder: (context, scrollController) {

        return Container(

          decoration: const BoxDecoration(
            color: Color(0xFF1A0A2E),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),

          child: Column(

            children: [

              const SizedBox(height: 12),

              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [

                    Icon(
                      isPrivacy
                          ? Icons.shield_outlined
                          : Icons.description_outlined,
                      color: AppColors.gold,
                      size: 22,
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: AutoSizeText(
                        isPrivacy
                            ? 'Privacy Policy'
                            : 'Terms of Service',

                        maxLines: 1,
                        minFontSize: 14,

                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Georgia',
                        ),
                      ),
                    ),

                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.close,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 4),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Divider(color: AppColors.divider),
              ),

              Expanded(
                child: SingleChildScrollView(

                  controller: scrollController,

                  padding: const EdgeInsets.fromLTRB(
                    24,
                    8,
                    24,
                    24,
                  ),

                  child: isPrivacy
                      ? _buildPrivacy()
                      : _buildTerms(),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  24,
                  0,
                  24,
                  28,
                ),

                child: GoldButton(
                  label: 'I UNDERSTAND',
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      },
    );
    //   Container(
    //  // height: MediaQuery.of(context).size.height * 0.82,
    //   height: MediaQuery.of(context).size.height * 0.85,
    //   decoration: const BoxDecoration(
    //     color: Color(0xFF1A0A2E),
    //     borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    //   ),
    //   child: Column(
    //     children: [
    //       const SizedBox(height: 12),
    //       Container(
    //         // width: 40,
    //         // height: 4,
    //         decoration: BoxDecoration(
    //           color: AppColors.divider,
    //           borderRadius: BorderRadius.circular(2),
    //         ),
    //       ),
    //       const SizedBox(height: 16),
    //       Padding(
    //         padding: const EdgeInsets.symmetric(horizontal: 24),
    //         child: Row(
    //           children: [
    //             Icon(
    //               isPrivacy ? Icons.shield_outlined : Icons.description_outlined,
    //               color: AppColors.gold,
    //               size: 22,
    //             ),
    //             const SizedBox(width: 10),
    //             AutoSizeText(
    //               minFontSize: 14,
    //               maxLines: 1,
    //               isPrivacy ? 'Privacy Policy' : 'Terms of Service',
    //               style: const TextStyle(
    //                 color: AppColors.textPrimary,
    //                 fontSize: 18,
    //                 fontWeight: FontWeight.w700,
    //                 fontFamily: 'Georgia',
    //               ),
    //             ),
    //             const Spacer(),
    //             GestureDetector(
    //               onTap: () => Navigator.pop(context),
    //               child: const Icon(Icons.close, color: AppColors.textMuted),
    //             ),
    //           ],
    //         ),
    //       ),
    //       const SizedBox(height: 4),
    //       const Padding(
    //         padding: EdgeInsets.symmetric(horizontal: 24),
    //         child: Divider(color: AppColors.divider),
    //       ),
    //       Expanded(
    //         child: SingleChildScrollView(
    //           padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
    //           child: isPrivacy ? _buildPrivacy() : _buildTerms(),
    //         ),
    //       ),
    //       Padding(
    //         padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
    //         child: GoldButton(
    //           label: 'I UNDERSTAND',
    //           onPressed: () => Navigator.pop(context),
    //         ),
    //       ),
    //     ],
    //   ),
    // );
  }

  // ── Privacy Policy ────────────────────────────────────────────────────────
  Widget _buildPrivacy() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _meta('March 26, 2026'),
        _intro(
          'This Privacy Policy describes how we collect, use, and share your '
              'information when you use our mobile application.',
        ),

        _section(
          'Information We Collect Automatically',
          'When you use the App, certain information is collected automatically '
              'via Google Firebase and Google Analytics for Firebase to help us '
              'understand how the App is being used and to improve its performance.',
        ),

        _section(
          'How We Use Your Information',
          'We use the collected data for the following Legitimate Interests '
              '(under GDPR): to provide and maintain the App\'s functionality, '
              'to analyze App performance and fix bugs/crashes, and to improve '
              'the user experience based on popular content.',
        ),

        _section(
          'Third-Party Service Providers',
          'We share data with Google Firebase as a Data Processor for database '
              'storage and analytics.',
        ),

        _section(
          'Your Rights (GDPR & CCPA)',
          'Depending on your location, you have the right to access a copy of '
              'your data, the right to request deletion of your data, and the right '
              'to opt-out by uninstalling the App or adjusting your device\'s '
              'Ads or Privacy settings.',
        ),

        _section(
          'Data Retention',
          'Analytics data is retained for 14 months by default (Google Analytics 4). '
              'Authentication data is kept until you delete your account.',
        ),

        _section(
          'Children\'s Privacy',
          'Our App is not intended for children under 13 (or under 16 in the EU). '
              'We do not knowingly collect personal data from children.',
        ),

        _section(
          'Contact Us',
          'For any questions about this Privacy Policy, contact us at '
              'mail@magwilglobal.com.',
        ),
      ],
    );
  }

  // ── Terms of Service ──────────────────────────────────────────────────────
  Widget _buildTerms() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _meta('March 26, 2026'),
        _intro(
          'By downloading or using this App, these terms will automatically '
              'apply to you. Please read them carefully before using the App.',
        ),

        _section(
          'Use of Content',
          'All quotes and Bible verses are for personal, non-commercial use. '
              'You may share them using the built-in Share button.',
        ),

        _section(
          'Prohibited Activity',
          'You may not attempt to extract the source code of the App or '
              'translate the App into other languages without our permission.',
        ),

        _section(
          'Changes to the App',
          'We reserve the right to update or stop the App at any time '
              'without prior notice.',
        ),

        _section(
          'No Warranty',
          'The App is provided as-is without any warranty. We are not '
              'responsible for any technical issues or data loss.',
        ),
      ],
    );
  }

  // ── Reusable builders ─────────────────────────────────────────────────────

  Widget _meta(String date) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      'Last updated: $date',
      style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
    ),
  );

  Widget _intro(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        height: 1.6,
      ),
    ),
  );

  Widget _section(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          body,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            height: 1.6,
          ),
        ),
      ],
    ),
  );
}

class _LegalSection {
  final String title;
  final String body;
  const _LegalSection({required this.title, required this.body});
}