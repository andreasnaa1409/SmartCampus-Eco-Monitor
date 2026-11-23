import 'package:flutter/material.dart';

enum RoomStatus { normal, boros, peringatan }

enum NotificationSeverity { kritis, peringatan, pulihOtomatis }

class DeviceStatus {
  final String name;
  final String? detail;
  final String badgeText;
  final bool isDarkBadge;
  final IconData icon;

  const DeviceStatus({
    required this.name,
    this.detail,
    required this.badgeText,
    this.isDarkBadge = false,
    required this.icon,
  });
}

class RoomActivity {
  final String title;
  final String subtitle;
  final String time;
  final Color dotColor;

  const RoomActivity({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.dotColor,
  });
}

class RoomModel {
  final String id;
  final String name;
  final String building;
  final String floor;
  final int capacity;
  final RoomStatus status;
  final double temperature;
  final double minTempThreshold;
  final double maxTempThreshold;
  final double targetTemp;
  final int humidity;
  final int lightLux;
  final double energyKwh;
  final int energyCostRp;
  final int efficiencyScore;
  final String alertSummary;
  final String metricHighlight;
  final String issueDetail;
  final IconData icon;
  final List<double> hourlyTemp24h;
  final List<DeviceStatus> devices;
  final List<RoomActivity> activities;

  const RoomModel({
    required this.id,
    required this.name,
    required this.building,
    required this.floor,
    required this.capacity,
    required this.status,
    required this.temperature,
    required this.minTempThreshold,
    required this.maxTempThreshold,
    required this.targetTemp,
    required this.humidity,
    required this.lightLux,
    required this.energyKwh,
    required this.energyCostRp,
    required this.efficiencyScore,
    required this.alertSummary,
    required this.metricHighlight,
    required this.issueDetail,
    required this.icon,
    required this.hourlyTemp24h,
    required this.devices,
    required this.activities,
  });

  RoomModel copyWith({
    double? minTempThreshold,
    double? maxTempThreshold,
    double? targetTemp,
    RoomStatus? status,
    double? temperature,
  }) {
    return RoomModel(
      id: id,
      name: name,
      building: building,
      floor: floor,
      capacity: capacity,
      status: status ?? this.status,
      temperature: temperature ?? this.temperature,
      minTempThreshold: minTempThreshold ?? this.minTempThreshold,
      maxTempThreshold: maxTempThreshold ?? this.maxTempThreshold,
      targetTemp: targetTemp ?? this.targetTemp,
      humidity: humidity,
      lightLux: lightLux,
      energyKwh: energyKwh,
      energyCostRp: energyCostRp,
      efficiencyScore: efficiencyScore,
      alertSummary: alertSummary,
      metricHighlight: metricHighlight,
      issueDetail: issueDetail,
      icon: icon,
      hourlyTemp24h: hourlyTemp24h,
      devices: devices,
      activities: activities,
    );
  }
}

class NotificationItem {
  final String id;
  final String roomId;
  final String title;
  final String timestamp;
  final String source;
  final NotificationSeverity severity;
  final IconData icon;
  final bool isUnread;

  const NotificationItem({
    required this.id,
    required this.roomId,
    required this.title,
    required this.timestamp,
    required this.source,
    required this.severity,
    required this.icon,
    required this.isUnread,
  });

  NotificationItem copyWith({bool? isUnread}) {
    return NotificationItem(
      id: id,
      roomId: roomId,
      title: title,
      timestamp: timestamp,
      source: source,
      severity: severity,
      icon: icon,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}

class HistoryRow {
  final String timeLabel;
  final double temperature;
  final int humidity;
  final int lightLux;
  final double energyKwh;
  final bool isPeak;

  const HistoryRow({
    required this.timeLabel,
    required this.temperature,
    required this.humidity,
    required this.lightLux,
    required this.energyKwh,
    this.isPeak = false,
  });
}

class UserProfile {
  final String fullName;
  final String email;
  final String role;
  final String unit;
  final bool isVerified;

  const UserProfile({
    required this.fullName,
    required this.email,
    required this.role,
    required this.unit,
    this.isVerified = true,
  });

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? unit,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role,
      unit: unit ?? this.unit,
      isVerified: isVerified,
    );
  }
}

class AppState extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  double _textScale = 1.0; // 0.9 Kecil, 1.0 Sedang, 1.12 Besar
  UserProfile _profile;
  List<RoomModel> _rooms;
  List<NotificationItem> _notifications;

  bool notifThreshold = true;
  bool notifWeeklyEmail = true;
  bool notifPushRealtime = true;

  AppState({
    required UserProfile profile,
    required List<RoomModel> rooms,
    required List<NotificationItem> notifications,
  })  : _profile = profile,
        _rooms = rooms,
        _notifications = notifications;

  ThemeMode get themeMode => _themeMode;
  double get textScale => _textScale;
  UserProfile get profile => _profile;
  List<RoomModel> get rooms => _rooms;
  List<NotificationItem> get notifications => _notifications;

  int get unreadNotificationCount =>
      _notifications.where((n) => n.isUnread).length;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setTextScale(double scale) {
    _textScale = scale;
    notifyListeners();
  }

  void updateProfile({String? fullName, String? email, String? unit}) {
    _profile = _profile.copyWith(fullName: fullName, email: email, unit: unit);
    notifyListeners();
  }

  void toggleNotifThreshold(bool v) {
    notifThreshold = v;
    notifyListeners();
  }

  void toggleNotifWeeklyEmail(bool v) {
    notifWeeklyEmail = v;
    notifyListeners();
  }

  void toggleNotifPushRealtime(bool v) {
    notifPushRealtime = v;
    notifyListeners();
  }

  void markNotificationRead(String id) {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(isUnread: false) : n)
        .toList();
    notifyListeners();
  }

  void updateRoomThreshold(String roomId, double minT, double maxT) {
    _rooms = _rooms
        .map((r) => r.id == roomId
            ? r.copyWith(minTempThreshold: minT, maxTempThreshold: maxT)
            : r)
        .toList();
    notifyListeners();
  }

  RoomModel getRoomById(String id) {
    return _rooms.firstWhere((r) => r.id == id, orElse: () => _rooms.first);
  }
}

class AppStateProvider extends InheritedNotifier<AppState> {
  const AppStateProvider({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<AppStateProvider>();
    assert(provider != null, 'No AppStateProvider found in context');
    return provider!.notifier!;
  }
}
