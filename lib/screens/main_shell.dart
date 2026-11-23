import 'package:flutter/material.dart';
import '../widgets/eco_bottom_nav.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'reports_screen.dart';
import 'rooms_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
    );
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onOpenNotifications: _openNotifications,
        onOpenProfile: () => _switchTab(4),
        onOpenAllRooms: () => _switchTab(1),
      ),
      RoomsScreen(
        onOpenNotifications: _openNotifications,
        onOpenProfile: () => _switchTab(4),
      ),
      ReportsScreen(
        onOpenNotifications: _openNotifications,
        onOpenProfile: () => _switchTab(4),
      ),
      HistoryScreen(
        onOpenNotifications: _openNotifications,
        onOpenProfile: () => _switchTab(4),
      ),
      ProfileScreen(
        onOpenNotifications: _openNotifications,
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: EcoBottomNav(
        currentIndex: _currentIndex,
        onTap: _switchTab,
      ),
    );
  }
}
