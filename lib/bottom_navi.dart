import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/home_page.dart';

class MainBottomNavPage extends StatefulWidget {
  const MainBottomNavPage({super.key});

  @override
  State<MainBottomNavPage> createState() => _MainBottomNavPageState();
}

class _MainBottomNavPageState extends State<MainBottomNavPage> {
  int _currentIndex = 0;

  static const Color primaryGreen = Color(0xFF1F4F4A);

  final List<Widget> _pages = const [
    QuranHomePage(),
    // StatsView(),
    // SettingsView(),
    // ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
  backgroundColor: Colors.white,

  // BODY
  body: IndexedStack(
    index: _currentIndex,
    children: _pages,
  ),

  // ⬇️ Bottom Nav ملتصق بالشاشة
  bottomNavigationBar: MediaQuery.removePadding(
    context: context,
    removeBottom: true, // ⭐ ده المهم
    child: BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) {
        setState(() => _currentIndex = index);
      },
      type: BottomNavigationBarType.fixed,
      elevation: 10,
      backgroundColor: Colors.white,
      selectedItemColor: primaryGreen,
      unselectedItemColor: Colors.black54,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: '',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart_outlined),
          activeIcon: Icon(Icons.bar_chart),
          label: '',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings_outlined),
          activeIcon: Icon(Icons.settings),
          label: '',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: '',
        ),
      ],
    ),
  ),
);

  }
}
