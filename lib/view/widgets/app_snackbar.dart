import 'package:flutter/material.dart';

class AppSnackBar {

  static const Color background = Color(0xFF1A0A2E);

  static void show({
    required BuildContext context,
    required String title,
    required String message,
    bool isError = true,
  }) {

    final messenger = ScaffoldMessenger.of(context);

    messenger.clearSnackBars();

    messenger.showSnackBar(

      SnackBar(

        behavior: SnackBarBehavior.floating,

        backgroundColor: Colors.transparent,

        elevation: 0,

        padding: EdgeInsets.zero,

        dismissDirection: DismissDirection.up,

        duration: const Duration(seconds: 3),

        // TOP POSITION
        margin: EdgeInsets.only(
          left: 18,
          right: 18,
          top: MediaQuery.of(context).padding.top + 10,
        ),
        content: Container(

          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 16,
          ),

          decoration: BoxDecoration(

            color: background,

            borderRadius: BorderRadius.circular(22),

            border: Border.all(
              color: const Color(0xFFD4AF37),
              width: 1.2,
            ),

            boxShadow: [

              BoxShadow(
                color: const Color(0xFFD4AF37)
                    .withOpacity(0.12),
                blurRadius: 18,
                spreadRadius: 1,
                offset: const Offset(0, 8),
              ),

              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),

            ],
          ),

          child: Row(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Container(

                padding: const EdgeInsets.all(10),

                decoration: const BoxDecoration(

                  shape: BoxShape.circle,

                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFD4AF37),
                      Color(0xFFFFE082),
                    ],
                  ),
                ),

                child: Icon(

                  isError
                      ? Icons.warning_amber_rounded
                      : Icons.check_rounded,

                  color: background,

                  size: 22,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(

                child: Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  mainAxisSize: MainAxisSize.min,

                  children: [

                    Text(

                      title,

                      style: const TextStyle(

                        color: Colors.white,

                        fontSize: 15,

                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(

                      message,

                      style: const TextStyle(

                        color: Color(0xFFE4E4E4),

                        fontSize: 13,

                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}