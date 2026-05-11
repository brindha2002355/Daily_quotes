import 'package:flutter/material.dart';

class AppNavigator {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static void Function({required String type, required int index})? onShowContent;

  static void goToContent({required String type, required int index}) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final context = navigatorKey.currentContext;
    if (context == null) return;

    // Always navigate to home, passing the payload
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      '/home',
          (route) => false,
      arguments: {'type': type, 'index': index},
    );
  }
}