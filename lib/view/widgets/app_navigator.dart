import 'package:flutter/material.dart';

class AppNavigator {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  // HomeScreen இந்த callback listen பண்ணும்
  static void Function({required String type, required int index})? onShowContent;

  static void goToContent({required String type, required int index}) async {
    // Small delay for cold start
    await Future.delayed(const Duration(milliseconds: 300));
    onShowContent?.call(type: type, index: index);
  }
}