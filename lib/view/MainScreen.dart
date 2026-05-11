import 'package:flutter/material.dart';
import 'package:untitled/view/widgets/app_navigator.dart';
import 'package:untitled/view/widgets/appcolors.dart';
import 'package:untitled/view/saved_screen.dart';
import 'SettingsScreen.dart';
import 'homescreens.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;
  String _notifType = '';
  int _notifContentIndex = 0;

  @override
  void initState() {
    super.initState();

    AppNavigator.onShowContent = ({required String type, required int index}) {
      setState(() {
        _index = 0;
        _notifType = type;
        _notifContentIndex = index;
      });
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            notifType: _notifType,
            notifIndex: _notifContentIndex,
          ),
          const SavedScreen(), // ← இங்கே மாத்தினோம்
          const SettingsPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.gold,
        unselectedItemColor: AppColors.textMuted,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_outline), label: "Saved"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),
    );
  }
}