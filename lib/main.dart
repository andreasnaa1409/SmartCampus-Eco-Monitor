import 'package:flutter/material.dart';
import 'data/mock_data.dart';
import 'models/eco_models.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const SmartCampusEcoMonitorApp());
}

class SmartCampusEcoMonitorApp extends StatefulWidget {
  const SmartCampusEcoMonitorApp({super.key});

  @override
  State<SmartCampusEcoMonitorApp> createState() =>
      _SmartCampusEcoMonitorAppState();
}

class _SmartCampusEcoMonitorAppState extends State<SmartCampusEcoMonitorApp> {
  late final AppState _appState;

  @override
  void initState() {
    super.initState();
    _appState = AppState(
      profile: MockData.defaultProfile,
      rooms: MockData.initialRooms(),
      notifications: MockData.initialNotifications(),
    );
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateProvider(
      notifier: _appState,
      child: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          return MaterialApp(
            title: 'SmartCampus Eco-Monitor',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: _appState.themeMode,
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: TextScaler.linear(_appState.textScale),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const LoginScreen(),
          );
        },
      ),
    );
  }
}
