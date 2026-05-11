import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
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
import 'dart:math' as math;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:untitled/view/widgets/app_navigator.dart';
import 'package:untitled/view/widgets/appcolors.dart';
import 'package:untitled/models/notification_state.dart';

import 'models/liked_item.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  // ✅ Already open இருந்தாலும் safe-ஆ open பண்ணும்
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(NotificationStateAdapter());
  }

  // ✅ இரண்டு box-உம் open பண்ணுங்க
  await Hive.openBox(AuthProvider.boxName);
  await Hive.openBox<NotificationState>('notif_state');

  // main.dart — Hive init பண்ற இடத்தில்
  if (!Hive.isAdapterRegistered(4)) {
    Hive.registerAdapter(LikedItemAdapter());
  }
  await Hive.openBox<LikedItem>('liked_items');

  print("✅ HIVE BOX OPENED SUCCESSFULLY");
  await NotificationService.init();
  await ContentRepository.init();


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
        scaffoldBackgroundColor: AppColors.background,

        colorScheme: const ColorScheme.dark(
          primary: AppColors.gold,
          surface: AppColors.surface,
        ),

        // ✅ Google Font Entire App
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ).apply(bodyColor: Colors.white, displayColor: Colors.white),
      ),

      initialRoute: '/splash',

      routes: {
        '/splash': (_) => const SplashScreen(),
        '/main': (_) => const MainScreen(),
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const HomeScreen(),
        '/register': (_) => const RegisterScreen(),
        '/forgot': (_) => const ForgotPassword(),
        '/settings': (_) => const SettingsPage(),
      },
    );
  }
}
