// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';
// import 'package:provider/provider.dart';
// import 'package:untitled/provider/auth_provider.dart';
// import 'package:untitled/services/content_repository.dart';
// import 'package:untitled/services/notification_service.dart';
// import 'package:untitled/view/MainScreen.dart';
// import 'package:untitled/view/SettingsScreen.dart';
// import 'package:untitled/view/Splashscreen.dart';
// import 'package:untitled/view/auth/Forgotpassword.dart';
// import 'package:untitled/view/auth/Loginscreen.dart';
// import 'package:untitled/view/auth/Registerscreen.dart';
// import 'package:untitled/view/homescreens.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:awesome_notifications/awesome_notifications.dart';
// import 'package:untitled/view/widgets/app_navigator.dart';
// import 'package:untitled/view/widgets/appcolors.dart';
// import 'package:untitled/models/notification_state.dart';
// import 'models/liked_item.dart';
//
// // ✅ Cold start globals
// String _coldStartType = '';
// int _coldStartIndex = 0;
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//
//   await MobileAds.instance.initialize();
//   await Hive.initFlutter();
//   await ContentRepository.init();
//   await NotificationService.init();
//   await NotificationService.startListening();
//
//   // ✅ Cold start — notification tap-ஆல் app open ஆச்சா?
//   final initialAction = await AwesomeNotifications()
//       .getInitialNotificationAction(removeFromActionEvents: true);
//   if (initialAction != null) {
//     final payload = initialAction.payload ?? {};
//     _coldStartType = payload['type'] ?? '';
//     _coldStartIndex = int.tryParse(payload['index'] ?? '0') ?? 0;
//   }
//
//   // ✅ Schedule 30 days — WorkManager தேவையில்ல
//   await NotificationService.scheduleForUser('local_user');
//
//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.light,
//     ),
//   );
//
//   runApp(
//     MultiProvider(
//       providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
//       child: const DailyBlessingsApp(),
//     ),
//   );
// }
//
// class DailyBlessingsApp extends StatelessWidget {
//   const DailyBlessingsApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       navigatorKey: AppNavigator.navigatorKey,
//       title: 'Daily Soup Quotes',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         scaffoldBackgroundColor: AppColors.background,
//         pageTransitionsTheme: const PageTransitionsTheme(
//           builders: {
//             TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
//             TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
//           },
//         ),
//         colorScheme: const ColorScheme.dark(
//           primary: AppColors.gold,
//           surface: AppColors.surface,
//         ),
//         textTheme: GoogleFonts.poppinsTextTheme(
//           Theme.of(context).textTheme,
//         ).apply(bodyColor: Colors.white, displayColor: Colors.white),
//       ),
//       initialRoute: '/splash',
//       routes: {
//         '/splash': (_) => const SplashScreen(),
//         '/main':   (_) => const MainScreen(),
//         '/login':  (_) => const LoginScreen(),
//         '/home':   (_) => HomeScreen(
//           notifType:  _coldStartType,
//           notifIndex: _coldStartIndex,
//         ),
//         '/register': (_) => const RegisterScreen(),
//         '/forgot':   (_) => const ForgotPassword(),
//         '/settings': (_) => const SettingsPage(),
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:untitled/provider/auth_provider.dart';
import 'package:untitled/services/content_repository.dart';
import 'package:untitled/services/notification_service.dart';
import 'package:untitled/view/MainScreen.dart';
import 'package:untitled/view/SettingsScreen.dart';
import 'package:untitled/view/Splashscreen.dart';
import 'package:untitled/view/auth/Forgotpassword.dart';
import 'package:untitled/view/auth/Loginscreen.dart';
import 'package:untitled/view/auth/Registerscreen.dart';
import 'package:untitled/view/homescreens.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:untitled/view/widgets/app_navigator.dart';
import 'package:untitled/view/widgets/appcolors.dart';
import 'package:untitled/models/notification_state.dart';
import 'models/liked_item.dart';

// ❌ REMOVE these globals — they are captured once and never update
// String _coldStartType = '';
// int _coldStartIndex = 0;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await MobileAds.instance.initialize();
  await Hive.initFlutter();
  await ContentRepository.init();
  await NotificationService.init();
  await NotificationService.startListening();

  // ✅ Store cold-start payload in AppNavigator, not globals
  final initialAction = await AwesomeNotifications()
      .getInitialNotificationAction(removeFromActionEvents: true);
  if (initialAction != null) {
    final payload = initialAction.payload ?? {};
    final type  = payload['type'] ?? '';
    final index = int.tryParse(payload['index'] ?? '0') ?? 0;

    if (type.isNotEmpty) {
      // ✅ Use pending system — HomeScreen drains this on mount
      AppNavigator.coldStartType  = type;
      AppNavigator.coldStartIndex = index;
      AppNavigator.setPending(type: type, index: index);
    }
  }

  await NotificationService.scheduleForUser('local_user');

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
      child: const DailyBlessingsApp(),
    ),
  );
}

class DailyBlessingsApp extends StatelessWidget {
  const DailyBlessingsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: AppNavigator.navigatorKey,
      title: 'Daily Soup Quotes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // ✅ Must match your app's actual background to hide route-swap gap
        scaffoldBackgroundColor: AppColors.background,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: ZoomPageTransitionsBuilder(), // ✅ no black flash
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
        colorScheme: const ColorScheme.dark(
          primary: AppColors.gold,
          surface: AppColors.surface,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ).apply(bodyColor: Colors.white, displayColor: Colors.white),
      ),
      initialRoute: '/splash',

      // ✅ onGenerateRoute replaces routes: {} so /home always reads
      //    live arguments instead of the stale captured globals
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/splash':
            return _route(settings, const SplashScreen());
          case '/main':
            return _route(settings, const MainScreen());
          case '/login':
            return _route(settings, const LoginScreen());
          case '/register':
            return _route(settings, const RegisterScreen());
          case '/forgot':
            return _route(settings, const ForgotPassword());
          case '/settings':
            return _route(settings, const SettingsPage());

          case '/home':
          // ✅ Arguments from goToContent() take priority over cold-start
            final args = settings.arguments as Map?;
            final type  = (args?['type']  as String?)?.isNotEmpty == true
                ? args!['type']  as String
                : AppNavigator.coldStartType;
            final index =
                (args?['index'] as int?) ?? AppNavigator.coldStartIndex;

            // ✅ Consume so back-nav doesn't re-trigger
            AppNavigator.coldStartType  = '';
            AppNavigator.coldStartIndex = 0;

            return _route(
              settings,
              HomeScreen(notifType: type, notifIndex: index),
            );

          default:
            return _route(settings, const SplashScreen());
        }
      },
    );
  }

  // ✅ Helper — keeps route creation one-liner above
  static MaterialPageRoute _route(RouteSettings s, Widget page) {
    return MaterialPageRoute(settings: s, builder: (_) => page);
  }
}