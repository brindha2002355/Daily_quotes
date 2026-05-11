import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';



import '../widgets/appcolors.dart';




class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final double? width;

  const GoldButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.all(12),
        width: width ?? double.infinity,
      // height: 82,
        decoration: BoxDecoration(
          gradient: AppGradients.gold,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),

          child: AutoSizeText(
            maxLines: 1,
            minFontSize: 10,
            label,
            textAlign: TextAlign.center,
            style:  Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

      ),
    );
  }
}

class GoldOutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const GoldOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.gold, width: 1.5),
          borderRadius: BorderRadius.circular(30),
          color: Colors.transparent,
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

class AppTextField extends StatelessWidget {

  final String hint;
  final IconData icon;
  final bool obscure;
  final TextEditingController? controller;

  // 👇 ADD THIS
  final Widget? suffixIcon;

  const AppTextField({
    super.key,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.controller,

    // 👇 ADD THIS
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.inputBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.divider,
          width: 1,
        ),
      ),

      child: TextField(
        controller: controller,
        obscureText: obscure,

        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
        ),

        decoration: InputDecoration(
          hintText: hint,

          hintStyle: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 14,
          ),

          prefixIcon: Icon(
            icon,
            color: AppColors.textMuted,
            size: 20,
          ),

          // 👇 ADD THIS
          suffixIcon: suffixIcon,

          border: InputBorder.none,

          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
          ),
        ),
      ),
    );
  }
}

class OrnamentDivider extends StatelessWidget {
  const OrnamentDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.divider, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            '✦',
            style: TextStyle(
              color: AppColors.gold.withOpacity(0.6),
              fontSize: 12,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.divider, thickness: 1)),
      ],
    );
  }
}

class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 80});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppGradients.gold,
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withOpacity(0.5),
            blurRadius: 24,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.auto_awesome,
          color: const Color(0xFF1A0A2E),
          size: size * 0.45,
        ),
      ),
    );
  }
}

class AppLogoTitle extends StatelessWidget {
  final double logoSize;
  const AppLogoTitle({super.key, this.logoSize = 70});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppLogo(size: logoSize),
        const SizedBox(height: 14),
        ShaderMask(
          shaderCallback: (bounds) => AppGradients.gold.createShader(bounds),
          child: const Text(
            'Daily Blessings',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 1.5,
              fontFamily: 'Georgia',
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Start each day with God\'s word and fresh inspiration',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.5,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}