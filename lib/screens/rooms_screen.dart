import 'package:flutter/material.dart';
import '../models/eco_models.dart';
import '../theme/app_theme.dart';
import '../widgets/eco_app_bar.dart';
import '../widgets/status_badge.dart';
import 'room_detail_screen.dart';

class RoomsScreen extends StatefulWidget {
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenProfile;

  const RoomsScreen({
    super.key,
    required this.onOpenNotifications,
    required this.onOpenProfile,
  });

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  String _query = '';
  int _statusFilter = 0; // 0: Semua, 1: Peringatan, 2: Boros, 3: Normal

  static const _filters = ['Semua', 'Peringatan', 'Boros', 'Normal'];

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final rooms = state.rooms.where((r) {
      final matchesQuery = _query.isEmpty ||
          r.name.toLowerCase().contains(_query.toLowerCase()) ||
          r.building.toLowerCase().contains(_query.toLowerCase());
      final matchesFilter = switch (_statusFilter) {
        1 => r.status == RoomStatus.peringatan,
        2 => r.status == RoomStatus.boros,
        3 => r.status == RoomStatus.normal,
        _ => true,
      };
      return matchesQuery && matchesFilter;
    }).toList();

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: EcoAppBar(
        title: 'Ruangan',
        onNotificationTap: widget.onOpenNotifications,
        onProfileTap: widget.onOpenProfile,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pantau kondisi real-time seluruh zona & ruangan gedung kampus',
              style: TextStyle(
                fontSize: 13,
                color: context.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),

            // Search bar
            TextField(
              onChanged: (v) => setState(() => _query = v),
              style: TextStyle(fontSize: 14, color: context.textPrimary),
              decoration: InputDecoration(
                filled: true,
                fillColor: context.cardColor,
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: context.textMuted,
                ),
                hintText: 'Cari nama ruangan atau gedung...',
                hintStyle: TextStyle(color: context.textMuted, fontSize: 13.5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(color: context.borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(color: context.borderColor),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 12),

            // Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_filters.length, (i) {
                  final selected = i == _statusFilter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => _statusFilter = i),
                      borderRadius: BorderRadius.circular(20),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.navyDark
                              : context.cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? AppColors.navyDark
                                : context.borderColor,
                          ),
                        ),
                        child: Text(
                          _filters[i],
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? Colors.white
                                : context.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Daftar Ruangan',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                  ),
                ),
                StatusPill(
                  text: '${rooms.length} Ruangan',
                  backgroundColor: context.softSurface,
                  textColor: context.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 12),

            ...rooms.map((room) {
              final (badgeText, badgeBg, badgeFg) = switch (room.status) {
                RoomStatus.peringatan => (
                    'Peringatan',
                    AppColors.navyDark,
                    Colors.white
                  ),
                RoomStatus.boros => (
                    'Boros',
                    context.softSurface,
                    context.textPrimary
                  ),
                RoomStatus.normal => (
                    'Normal',
                    const Color(0xFFDFF4FF),
                    AppColors.tealDark
                  ),
              };

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => RoomDetailScreen(roomId: room.id),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: ecoCardDecoration(context, radius: 22),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleIconBadge(
                              icon: room.icon,
                              backgroundColor: context.softSurface,
                              iconColor: AppColors.navyDark,
                              size: 42,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    room.name,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${room.floor} • ${room.building}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: context.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StatusPill(
                              text: badgeText,
                              backgroundColor: badgeBg,
                              textColor: badgeFg,
                              fontSize: 10.5,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: context.softSurface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _RoomMiniMetric(
                                icon: Icons.thermostat_rounded,
                                value: '${room.temperature.toStringAsFixed(0)}°C',
                              ),
                              _RoomMiniMetric(
                                icon: Icons.water_drop_outlined,
                                value: '${room.humidity}%',
                              ),
                              _RoomMiniMetric(
                                icon: Icons.wb_sunny_outlined,
                                value: '${room.lightLux} Lux',
                              ),
                              _RoomMiniMetric(
                                icon: Icons.bolt_rounded,
                                value: '${room.energyKwh} kWh',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _RoomMiniMetric extends StatelessWidget {
  final IconData icon;
  final String value;

  const _RoomMiniMetric({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.tealPrimary),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
      ],
    );
  }
}
