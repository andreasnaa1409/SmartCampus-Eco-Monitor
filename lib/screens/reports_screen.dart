import 'package:flutter/material.dart';
import '../models/eco_models.dart';
import '../theme/app_theme.dart';
import '../widgets/eco_app_bar.dart';
import '../widgets/status_badge.dart';
import 'room_detail_screen.dart';

class ReportsScreen extends StatefulWidget {
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenProfile;

  const ReportsScreen({
    super.key,
    required this.onOpenNotifications,
    required this.onOpenProfile,
  });

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _reportType = 0; // 0: Laporan Harian, 1: Laporan Bulanan
  static const _reportTabs = ['Laporan Harian', 'Laporan Bulanan'];

  static const _dailyBars = [
    (label: 'Sen', kwh: 118.0),
    (label: 'Sel', kwh: 132.0),
    (label: 'Rab', kwh: 121.0),
    (label: 'Kam', kwh: 125.0),
    (label: 'Jum', kwh: 142.0),
    (label: 'Sab', kwh: 88.0),
    (label: 'Min', kwh: 74.0),
  ];

  static const _monthlyBars = [
    (label: 'Mei', kwh: 3720.0),
    (label: 'Jun', kwh: 3890.0),
    (label: 'Jul', kwh: 3540.0),
    (label: 'Agu', kwh: 3680.0),
    (label: 'Sep', kwh: 3910.0),
    (label: 'Okt', kwh: 3480.0),
  ];

  static const _dailyBuildings = [
    (
      name: 'Fakultas TI',
      kwh: '44,2 kWh/hari',
      quota: '38,0 kWh/hari',
      score: 0.71,
      tag: 'Boros (+16%)'
    ),
    (
      name: 'Gedung Rektorat',
      kwh: '38,4 kWh/hari',
      quota: '35,0 kWh/hari',
      score: 0.78,
      tag: 'Boros (+10%)'
    ),
    (
      name: 'Fakultas MIPA',
      kwh: '24,6 kWh/hari',
      quota: '30,0 kWh/hari',
      score: 0.91,
      tag: 'Efisien'
    ),
    (
      name: 'Perpustakaan Pusat',
      kwh: '17,8 kWh/hari',
      quota: '27,0 kWh/hari',
      score: 0.94,
      tag: 'Optimal'
    ),
  ];

  static const _monthlyBuildings = [
    (
      name: 'Fakultas TI',
      kwh: '1.248 kWh/bln',
      quota: '1.140 kWh/bln',
      score: 0.71,
      tag: 'Boros (+9%)'
    ),
    (
      name: 'Gedung Rektorat',
      kwh: '1.084 kWh/bln',
      quota: '1.050 kWh/bln',
      score: 0.78,
      tag: 'Boros (+3%)'
    ),
    (
      name: 'Fakultas MIPA',
      kwh: '692 kWh/bln',
      quota: '900 kWh/bln',
      score: 0.91,
      tag: 'Efisien'
    ),
    (
      name: 'Perpustakaan Pusat',
      kwh: '456 kWh/bln',
      quota: '810 kWh/bln',
      score: 0.94,
      tag: 'Optimal'
    ),
  ];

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
    final isMonthly = _reportType == 1;
    final sortedRooms = state.roomsSortedByEnergy;
    final bars = isMonthly ? _monthlyBars : _dailyBars;
    final maxBarVal = isMonthly ? 4200.0 : 155.0;
    final peakLabel = isMonthly ? 'Sep' : 'Jum';
    final buildings = isMonthly ? _monthlyBuildings : _dailyBuildings;

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: EcoAppBar(
        title: 'Laporan',
        onNotificationTap: widget.onOpenNotifications,
        onProfileTap: widget.onOpenProfile,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Laporan Harian & Bulanan pemakaian listrik, indikator boros, dan audit efisiensi gedung',
              style: TextStyle(
                fontSize: 13,
                color: context.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),

            // Laporan Harian vs Laporan Bulanan selector
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.softSurface,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: List.generate(_reportTabs.length, (i) {
                  final selected = i == _reportType;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _reportType = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color:
                              selected ? context.cardColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _reportTabs[i],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w600,
                            color: selected
                                ? context.textPrimary
                                : context.textMuted,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 16),

            // Highlight KPI Banner (Harian vs Bulanan)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.navyDark,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isMonthly
                            ? 'LAPORAN PEMAKAIAN BULANAN (OKT 2026)'
                            : 'LAPORAN PEMAKAIAN HARIAN (1 OKT 2026)',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                      StatusPill(
                        text: isMonthly
                            ? 'Hemat 430 kWh vs Sep'
                            : '3 Ruang Boros',
                        backgroundColor:
                            AppColors.cyanAccent.withValues(alpha: 0.2),
                        textColor: AppColors.cyanAccent,
                        fontSize: 10.5,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isMonthly ? '3.480 kWh / Bulan' : '125,0 kWh / Hari',
                    style: const TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isMonthly
                        ? 'Total Biaya: Rp 5.011.200 • Kuota Bulanan: 3.600 kWh • Reduksi 10,2 Ton CO₂'
                        : 'Total Biaya: Rp 180.000 • Kuota Harian: 130,0 kWh • Reduksi 340 kg CO₂',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFCBD5E1),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Bar Chart Card (Harian vs Bulanan)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: ecoCardDecoration(context, radius: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMonthly
                                ? 'Grafik Pemakaian Bulanan (kWh)'
                                : 'Grafik Pemakaian Harian (kWh)',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isMonthly
                                ? 'Perbandingan 6 bulan terakhir'
                                : 'Perbandingan 7 hari terakhir',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: context.textMuted,
                            ),
                          ),
                        ],
                      ),
                      StatusPill(
                        text: 'Puncak: $peakLabel',
                        backgroundColor: context.softSurface,
                        textColor: context.textPrimary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 150,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: bars.map((item) {
                        final hFactor =
                            (item.kwh / maxBarVal).clamp(0.15, 1.0);
                        final isPeak = item.label == peakLabel;
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              item.kwh.round().toString(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isPeak
                                    ? AppColors.tealPrimary
                                    : context.textMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: isMonthly ? 32 : 26,
                              height: 98 * hFactor,
                              decoration: BoxDecoration(
                                color: isPeak
                                    ? AppColors.navyDark
                                    : AppColors.cyanAccent
                                        .withValues(alpha: 0.75),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isPeak
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isPeak
                                    ? context.textPrimary
                                    : context.textMuted,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Peringkat Ruangan Berdasarkan Pemakaian Listrik (Harian / Bulanan)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMonthly
                            ? 'Peringkat Listrik Ruangan (Bulanan)'
                            : 'Peringkat Listrik Ruangan (Harian)',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Diurutkan dari pemakaian listrik tertinggi beserta indikator boros',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ...List.generate(sortedRooms.length, (idx) {
              final r = sortedRooms[idx];
              final isBoros = r.isEnergyBoros;
              final usageStr = isMonthly
                  ? '${r.monthlyEnergyKwh.toStringAsFixed(0)} kWh/bln'
                  : '${r.energyKwh.toStringAsFixed(1)} kWh/hari';
              final limitStr = isMonthly
                  ? 'Batas ${r.maxMonthlyEnergyKwh.toStringAsFixed(0)} kWh'
                  : 'Batas ${r.maxDailyEnergyKwh.toStringAsFixed(0)} kWh';
              final costStr = isMonthly
                  ? _formatRupiah(r.monthlyEnergyCostRp)
                  : _formatRupiah(r.energyCostRp);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => RoomDetailScreen(roomId: r.id),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: ecoCardDecoration(context, radius: 18),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: isBoros
                                ? AppColors.navyDark
                                : context.softSurface,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${idx + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color:
                                  isBoros ? Colors.white : context.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: context.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${r.building} • $limitStr • $costStr',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: context.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              usageStr,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: isBoros
                                    ? AppColors.tealPrimary
                                    : context.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            StatusPill(
                              text: isBoros
                                  ? 'Boros (+${r.overLimitPercent}%)'
                                  : 'Hemat',
                              backgroundColor: isBoros
                                  ? AppColors.navyDark
                                  : const Color(0xFFDFF4FF),
                              textColor:
                                  isBoros ? Colors.white : AppColors.tealDark,
                              fontSize: 9.5,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 16),

            Text(
              isMonthly
                  ? 'Rekap Pemakaian Gedung (Bulanan)'
                  : 'Rekap Pemakaian Gedung (Harian)',
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            ...buildings.map((b) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: ecoCardDecoration(context, radius: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              b.name,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: context.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            b.kwh,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.tealPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: b.score,
                          minHeight: 7,
                          backgroundColor: context.softSurface,
                          valueColor: AlwaysStoppedAnimation(
                            b.score > 0.85
                                ? AppColors.tealPrimary
                                : AppColors.navyDark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Batas Kuota: ${b.quota} • Skor ${(b.score * 100).round()}%',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: context.textMuted,
                            ),
                          ),
                          StatusPill(
                            text: b.tag,
                            backgroundColor: b.tag.startsWith('Boros')
                                ? AppColors.navyDark
                                : context.softSurface,
                            textColor: b.tag.startsWith('Boros')
                                ? Colors.white
                                : context.textSecondary,
                            fontSize: 10,
                          ),
                        ],
                      ),
                    ],
                  ),
                )),

            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isMonthly
                            ? 'Laporan Bulanan (PDF) berhasil disiapkan untuk diunduh.'
                            : 'Laporan Harian (PDF) berhasil disiapkan untuk diunduh.',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: Text(
                  isMonthly
                      ? 'Unduh Laporan Bulanan (PDF)'
                      : 'Unduh Laporan Harian (PDF)',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navyDark,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
