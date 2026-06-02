import 'dart:async';
import 'package:flutter/material.dart';

class AppNavigator {
  static final GlobalKey<NavigatorState> navigatorKey =
  GlobalKey<NavigatorState>();

  // ✅ Cold-start payload (set in main.dart before runApp)
  static String coldStartType  = '';
  static int    coldStartIndex = 0;

  // ✅ Live callback — registered by HomeScreen.initState, cleared on dispose
  static void Function({required String type, required int index})? onShowContent;

  // ✅ Pending payload — notification fired before HomeScreen was mounted
  static String? _pendingType;
  static int?    _pendingIndex;

  /// Called from main.dart for cold-start notification payload
  static void setPending({required String type, required int index}) {
    _pendingType  = type;
    _pendingIndex = index;
  }

  /// Called by HomeScreen.initState — drains any stored payload immediately
  static void drainPending(void Function(String type, int index) handler) {
    if (_pendingType != null) {
      final t = _pendingType!;
      final i = _pendingIndex ?? 0;
      _pendingType  = null;
      _pendingIndex = null;
      // ✅ Defer one frame so initState/build finishes before loading content
      WidgetsBinding.instance.addPostFrameCallback((_) => handler(t, i));
    }
  }

  static void goToContent({required String type, required int index}) {
    // ✅ Case 1: HomeScreen is alive — just update content directly
    if (onShowContent != null) {
      onShowContent!(type: type, index: index);
      return;
    }

    final navState = navigatorKey.currentState;

    // ✅ Case 2: Navigator not ready yet
    if (navState == null) {
      _pendingType  = type;
      _pendingIndex = index;
      return;
    }

    // ✅ Case 3: Navigate to home — store payload first
    _pendingType  = type;
    _pendingIndex = index;

    // ✅ Simple push — no route destruction, no black screen
    navState.pushNamed('/home');
  }

  /// Helper — gets the name of the top-most route without popping
  static String? currentRouteName() {
    String? name;
    navigatorKey.currentState?.popUntil((route) {
      name = route.settings.name;
      return true; // don't actually pop anything
    });
    return name;
  }
}