import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/eco_models.dart';
import '../theme/app_theme.dart';
import '../widgets/eco_app_bar.dart';
import '../widgets/eco_line_chart.dart';
import '../widgets/status_badge.dart';
import 'room_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenAllRooms;

  const HomeScreen({
    super.key,
    required this.onOpenNotifications,
    required this.onOpenProfile,
    required this.onOpenAllRooms,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isMonthlyView = false; // false = Per Hari, true = Per Bulan

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    // Diurutkan berdasarkan pemakaian listrik tertinggi (bukan suhu)
    final attentionRooms = state.roomsSortedByEnergy
        .where((r) => r.isEnergyBoros || r.status != RoomStatus.normal)
        .take(3)
        .toList();

    final energyValue = _isMonthlyView ? '3.480' : '125';
    final energySubNote = _isMonthlyView
        ? '(Rp 5,01 Jt / bln • Kuota 3.600 kWh)'
        : '(Rp 180rb / hari • Kuota 130 kWh)';

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: EcoAppBar(
        title: 'Beranda',
        onNotificationTap: widget.onOpenNotifications,
        onProfileTap: widget.onOpenProfile,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Active status + date row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusPill(
                  text: 'SISTEM KAMPUS AKTIF',
                  backgroundColor: context.isDark
                      ? AppColors.tealDark.withValues(alpha: 0.35)
                      : const Color(0xFFDFF4FF),
                  textColor: context.isDark
                      ? AppColors.cyanAccent
                      : AppColors.tealDark,
                  showDot: true,
                  dotColor: AppColors.tealPrimary,
                  fontSize: 10,
                ),
                Text(
                  'Kamis, 1 Oktober 2026',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Greeting
            Text(
              'Selamat Pagi, ${state.profile.role}',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: context.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Akses cepat metrik utama kampus',
              style: TextStyle(
                fontSize: 13.5,
                color: context.textMuted,
              ),
            ),

            const SizedBox(height: 16),

            // Hero Efficiency Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: ecoCardDecoration(context, radius: 26),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'EFISIENSI KESELURUHAN',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: context.textMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '94.2',
                                  style: TextStyle(
                                    fontSize: 38,
                                    fontWeight: FontWeight.w800,
                                    color: context.textPrimary,
                                    letterSpacing: -1,
                                    height: 1.0,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '%',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: context.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Terkendali Otomatis',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.tealPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFBAE6FD),
                              Color(0xFF0E7490),
                              Color(0xFF0D1B2A),
                            ],
                          ),
                          border: Border.all(
                            color: context.softSurface,
                            width: 3,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.apartment_rounded,
                              color: Colors.white.withValues(alpha: 0.92),
                              size: 36,
                            ),
                            const Positioned(
                              right: 12,
                              top: 12,
                              child: Icon(
                                Icons.wb_sunny_rounded,
                                color: Color(0xFFFDE047),
                                size: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: context.softSurface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                color: AppColors.tealPrimary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _isMonthlyView
                                        ? 'Pemakaian Bulan Ini'
                                        : 'Pemakaian Hari Ini',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: context.textMuted,
                                    ),
                                  ),
                                  Text(
                                    _isMonthlyView
                                        ? '3.480 kWh'
                                        : '125,0 kWh',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 28,
                          color: context.borderColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.eco_outlined,
                                color: AppColors.tealPrimary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Reduksi Emisi',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: context.textMuted,
                                    ),
                                  ),
                                  Text(
                                    _isMonthlyView
                                        ? '10,2 Ton CO₂'
                                        : '340 kg CO₂',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Ringkasan Hari Ini / Bulan Ini with Toggle Per Hari | Per Bulan
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isMonthlyView
                            ? 'Ringkasan Bulan Ini'
                            : 'Ringkasan Hari Ini',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Mode tampilan pemakaian per hari / per bulan',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: context.softSurface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _PeriodMiniChip(
                        label: 'Per Hari',
                        selected: !_isMonthlyView,
                        onTap: () => setState(() => _isMonthlyView = false),
                      ),
                      _PeriodMiniChip(
                        label: 'Per Bulan',
                        selected: _isMonthlyView,
                        onTap: () => setState(() => _isMonthlyView = true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.03,
              children: [
                _SummaryMetricCard(
                  icon: Icons.bolt_rounded,
                  iconBg: const Color(0xFFD9F3FF),
                  iconColor: AppColors.tealDark,
                  badgeText: _isMonthlyView ? 'Bulanan' : 'Harian',
                  badgeBg: const Color(0xFF7DD3FC),
                  badgeTextColor: AppColors.navyDark,
                  label: _isMonthlyView
                      ? 'Pemakaian Listrik / Bln'
                      : 'Pemakaian Listrik / Hari',
                  value: energyValue,
                  unit: 'kWh',
                  subNote: energySubNote,
                ),
                const _SummaryMetricCard(
                  icon: Icons.thermostat_rounded,
                  iconBg: Color(0xFFDFF4FF),
                  iconColor: AppColors.navyDark,
                  badgeText: 'Normal',
                  badgeBg: Color(0xFFEAF3FD),
                  badgeTextColor: AppColors.navyDark,
                  label: 'Rata-rata Suhu',
                  value: '26.5',
                  unit: '°C',
                ),
                const _SummaryMetricCard(
                  icon: Icons.water_drop_outlined,
                  iconBg: Color(0xFFEAF3FD),
                  iconColor: AppColors.tealPrimary,
                  badgeText: 'Optimal',
                  badgeBg: Color(0xFFDFF4FF),
                  badgeTextColor: AppColors.navyDark,
                  label: 'Rata-rata Kelembapan',
                  value: '62',
                  unit: '%',
                ),
                const _SummaryMetricCard(
                  icon: Icons.wb_sunny_outlined,
                  iconBg: Color(0xFFF1F5F9),
                  iconColor: AppColors.textPrimaryLight,
                  badgeText: 'Sesuai',
                  badgeBg: Color(0xFFEAF3FD),
                  badgeTextColor: AppColors.navyDark,
                  label: 'Rata-rata Cahaya',
                  value: '450',
                  unit: 'Lux',
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Status Ruangan Hari Ini + Kriteria Indikator Boros
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Status Ruangan Hari Ini',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  'Total 24 Unit',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            _RoomStatusRow(
              icon: Icons.check_circle_outline_rounded,
              iconBg: const Color(0xFFDFF4FF),
              iconColor: AppColors.navyDark,
              title: 'Normal',
              pillText: '18 Ruang',
              pillBg: const Color(0xFFEAF3FD),
              pillTextColor: AppColors.navyDark,
              subtitle: 'Pemakaian listrik di bawah ambang kWh harian & stabil',
              onTap: widget.onOpenAllRooms,
            ),
            const SizedBox(height: 10),
            _RoomStatusRow(
              icon: Icons.speed_rounded,
              iconBg: const Color(0xFFEAF3FD),
              iconColor: AppColors.navyDark,
              title: 'Boros',
              pillText: '3 Ruang',
              pillBg: AppColors.navyDark,
              pillTextColor: Colors.white,
              subtitle:
                  'Indikator Boros: Listrik > batas kWh/hari atau AC/lampu menyala saat kosong',
              onTap: widget.onOpenAllRooms,
            ),
            const SizedBox(height: 10),
            _RoomStatusRow(
              icon: Icons.notifications_active_outlined,
              iconBg: AppColors.navyDark,
              iconColor: Colors.white,
              title: 'Peringatan',
              pillText: '3 Ruang',
              pillBg: AppColors.tealPrimary,
              pillTextColor: Colors.white,
              subtitle: 'Perlu perhatian sensor energi / lingkungan',
              onTap: widget.onOpenAllRooms,
            ),

            const SizedBox(height: 12),

            // Card penjelasan eksplisit Indikator Dikatakan Boros
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.softSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: AppColors.tealPrimary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Indikator Ruangan Dikatakan Boros:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '1. Pemakaian listrik melewati batas kuota ruangan (> 13–18 kWh/hari)\n'
                    '2. AC / Lampu menyala (> 1.5 kW) saat sensor PIR mendeteksi ruangan kosong\n'
                    '3. Skor efisiensi energi ruangan di bawah 75/100',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.45,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Tren Suhu 24 Jam Terakhir
            Container(
              padding: const EdgeInsets.all(20),
              decoration: ecoCardDecoration(context, radius: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tren Suhu 24 Jam Terakhir',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: context.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Fluktuasi suhu dengan grafik kurva halus',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: context.softSurface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'Rerata:\n26.5°C',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const EcoLineChart(
                    values: MockData.campus24hTemp,
                    xLabels: MockData.campus24hLabels,
                    highlightIndex: 4,
                    height: 155,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Ruangan Perlu Perhatian (Diurutkan berdasarkan Pemakaian Listrik tertinggi)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ruangan Perlu Perhatian',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Diurutkan berdasarkan pemakaian listrik tertinggi',
                        style: TextStyle(
                          fontSize: 12,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusPill(
                  text: 'Urut: Listrik ⚡',
                  backgroundColor: context.softSurface,
                  textColor: AppColors.tealPrimary,
                  fontSize: 10.5,
                ),
                const SizedBox(width: 6),
                Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(
                    color: AppColors.navyDark,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${attentionRooms.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ...List.generate(attentionRooms.length, (idx) {
              final room = attentionRooms[idx];
              final isBoros = room.isEnergyBoros;
              final usageLabel = _isMonthlyView
                  ? '${room.monthlyEnergyKwh.toStringAsFixed(0)} kWh/bln'
                  : '${room.energyKwh.toStringAsFixed(1)} kWh/hari';
              final quotaLabel = _isMonthlyView
                  ? 'Batas ${room.maxMonthlyEnergyKwh.toStringAsFixed(0)} kWh/bln'
                  : 'Batas ${room.maxDailyEnergyKwh.toStringAsFixed(0)} kWh/hari';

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
                                    '${room.floor} ${room.building}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: context.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StatusPill(
                              text: isBoros
                                  ? 'Boros (+${room.overLimitPercent}%)'
                                  : 'Peringatan',
                              backgroundColor: isBoros
                                  ? AppColors.navyDark
                                  : context.softSurface,
                              textColor:
                                  isBoros ? Colors.white : context.textPrimary,
                              fontSize: 10.5,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Divider(height: 1, color: context.borderColor),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              size: 16,
                              color: AppColors.tealPrimary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              usageLabel,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: context.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '($quotaLabel)',
                              style: TextStyle(
                                fontSize: 11,
                                color: context.textMuted,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'Suhu ${room.temperature.toStringAsFixed(0)}°C',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: context.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Indikator: ${room.borosReason}',
                          style: TextStyle(
                            fontSize: 11,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 8),

            // Dark CTA Card: Buka daftar lengkap
            InkWell(
              onTap: widget.onOpenAllRooms,
              borderRadius: BorderRadius.circular(26),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.navyDark,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Buka daftar lengkap',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Lihat peringkat pemakaian listrik seluruh ruangan',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.cyanAccent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.navyDark,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodMiniChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodMiniChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.navyDark : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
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

class _SummaryMetricCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String badgeText;
  final Color badgeBg;
  final Color badgeTextColor;
  final String label;
  final String value;
  final String unit;
  final String? subNote;

  const _SummaryMetricCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.badgeText,
    required this.badgeBg,
    required this.badgeTextColor,
    required this.label,
    required this.value,
    required this.unit,
    this.subNote,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: ecoCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleIconBadge(
                icon: icon,
                backgroundColor: iconBg,
                iconColor: iconColor,
                size: 36,
                iconSize: 18,
              ),
              StatusPill(
                text: badgeText,
                backgroundColor: badgeBg,
                textColor: badgeTextColor,
                fontSize: 10,
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              ),
            ],
          ),
          const Spacer(),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: context.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: context.textPrimary,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.textMuted,
                ),
              ),
            ],
          ),
          if (subNote != null) ...[
            const SizedBox(height: 3),
            Text(
              subNote!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: context.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RoomStatusRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String pillText;
  final Color pillBg;
  final Color pillTextColor;
  final String subtitle;
  final VoidCallback onTap;

  const _RoomStatusRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.pillText,
    required this.pillBg,
    required this.pillTextColor,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: ecoCardDecoration(context, radius: 20),
        child: Row(
          children: [
            CircleIconBadge(
              icon: icon,
              backgroundColor: iconBg,
              iconColor: iconColor,
              size: 40,
              iconSize: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusPill(
                        text: pillText,
                        backgroundColor: pillBg,
                        textColor: pillTextColor,
                        fontSize: 10,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: context.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: context.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
