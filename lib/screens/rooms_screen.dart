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
  int _statusFilter = 0; // 0: Semua, 1: Boros, 2: Peringatan, 3: Normal
  bool _isMonthlyView = false; // false = Per Hari, true = Per Bulan
  bool _sortDesc = true; // true = Listrik Tertinggi -> Terendah

  static const _filters = ['Semua', 'Boros', 'Peringatan', 'Normal'];

  String _formatRupiah(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final revIdx = s.length - i;
      if (i > 0 && revIdx % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final rooms = state.rooms.where((r) {
      final matchesQuery = _query.isEmpty ||
          r.name.toLowerCase().contains(_query.toLowerCase()) ||
          r.building.toLowerCase().contains(_query.toLowerCase());
      final matchesFilter = switch (_statusFilter) {
        1 => r.isEnergyBoros,
        2 => r.status == RoomStatus.peringatan,
        3 => r.status == RoomStatus.normal && !r.isEnergyBoros,
        _ => true,
      };
      return matchesQuery && matchesFilter;
    }).toList();

    // Diurutkan berdasarkan pemakaian listrik (bukan suhu)
    rooms.sort((a, b) {
      final valA = _isMonthlyView ? a.monthlyEnergyKwh : a.energyKwh;
      final valB = _isMonthlyView ? b.monthlyEnergyKwh : b.energyKwh;
      return _sortDesc ? valB.compareTo(valA) : valA.compareTo(valB);
    });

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
              'Pantau pemakaian listrik per hari / per bulan dan indikator boros tiap ruangan',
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

            // Filter Chips + Per Hari / Per Bulan Toggle
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_filters.length, (i) {
                        final selected = i == _statusFilter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InkWell(
                            onTap: () => setState(() => _statusFilter = i),
                            borderRadius: BorderRadius.circular(20),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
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
                                  fontSize: 12,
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
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: context.softSurface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      _UsageToggleBtn(
                        label: 'Hari',
                        selected: !_isMonthlyView,
                        onTap: () => setState(() => _isMonthlyView = false),
                      ),
                      _UsageToggleBtn(
                        label: 'Bulan',
                        selected: _isMonthlyView,
                        onTap: () => setState(() => _isMonthlyView = true),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Sort by electricity header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      size: 16,
                      color: AppColors.tealPrimary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Urut Pemakaian Listrik (${_sortDesc ? "Tertinggi" : "Terendah"})',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: context.textPrimary,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => setState(() => _sortDesc = !_sortDesc),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        Icon(
                          _sortDesc
                              ? Icons.south_rounded
                              : Icons.north_rounded,
                          size: 14,
                          color: AppColors.tealPrimary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Ubah Urutan',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.tealPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            ...List.generate(rooms.length, (idx) {
              final room = rooms[idx];
              final isBoros = room.isEnergyBoros;
              final kwhValue = _isMonthlyView
                  ? '${room.monthlyEnergyKwh.toStringAsFixed(0)} kWh/bln'
                  : '${room.energyKwh.toStringAsFixed(1)} kWh/hari';
              final maxKwhValue = _isMonthlyView
                  ? '${room.maxMonthlyEnergyKwh.toStringAsFixed(0)} kWh/bln'
                  : '${room.maxDailyEnergyKwh.toStringAsFixed(0)} kWh/hari';
              final costValue = _isMonthlyView
                  ? _formatRupiah(room.monthlyEnergyCostRp)
                  : _formatRupiah(room.energyCostRp);

              final (badgeText, badgeBg, badgeFg) = isBoros
                  ? (
                      'Boros (+${room.overLimitPercent}%)',
                      AppColors.navyDark,
                      Colors.white
                    )
                  : switch (room.status) {
                      RoomStatus.peringatan => (
                          'Peringatan Sensor',
                          context.softSurface,
                          context.textPrimary
                        ),
                      _ => (
                          'Hemat / Normal',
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
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                                  Row(
                                    children: [
                                      Text(
                                        '#${idx + 1} ',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.tealPrimary,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          room.name,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            color: context.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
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

                        // Electricity usage progress bar vs Boros threshold
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.bolt_rounded,
                                  size: 15,
                                  color: AppColors.tealPrimary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$kwhValue ($costValue)',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: context.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'Batas Boros: $maxKwhValue',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isBoros
                                    ? AppColors.danger
                                    : context.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: (room.energyKwh /
                                    (room.maxDailyEnergyKwh * 1.4))
                                .clamp(0.08, 1.0),
                            minHeight: 6,
                            backgroundColor: context.softSurface,
                            valueColor: AlwaysStoppedAnimation(
                              isBoros
                                  ? AppColors.navyDark
                                  : AppColors.tealPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Indikator: ${room.borosReason}',
                          style: TextStyle(
                            fontSize: 11,
                            color: context.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: context.softSurface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _RoomMiniMetric(
                                icon: Icons.bolt_rounded,
                                value: kwhValue,
                              ),
                              _RoomMiniMetric(
                                icon: Icons.thermostat_rounded,
                                value:
                                    '${room.temperature.toStringAsFixed(0)}°C',
                              ),
                              _RoomMiniMetric(
                                icon: Icons.water_drop_outlined,
                                value: '${room.humidity}%',
                              ),
                              _RoomMiniMetric(
                                icon: Icons.wb_sunny_outlined,
                                value: '${room.lightLux} Lux',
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

class _UsageToggleBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _UsageToggleBtn({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.navyDark : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : context.textSecondary,
          ),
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
