import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/eco_app_bar.dart';
import '../widgets/status_badge.dart';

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
  int _selectedMonth = 0;
  static const _periods = ['Minggu Ini', 'Bulan Ini', 'Semester'];

  static const _dailyBars = [
    (day: 'Sen', kwh: 118.0),
    (day: 'Sel', kwh: 132.0),
    (day: 'Rab', kwh: 121.0),
    (day: 'Kam', kwh: 125.0),
    (day: 'Jum', kwh: 142.0),
    (day: 'Sab', kwh: 88.0),
    (day: 'Min', kwh: 74.0),
  ];

  static const _buildings = [
    (name: 'Gedung Rektorat', kwh: '38.4 kWh', score: 0.78, tag: 'Perlu Audit'),
    (name: 'Fakultas TI', kwh: '44.2 kWh', score: 0.71, tag: 'Beban Tinggi'),
    (name: 'Fakultas MIPA', kwh: '24.6 kWh', score: 0.91, tag: 'Efisien'),
    (name: 'Perpustakaan Pusat', kwh: '17.8 kWh', score: 0.94, tag: 'Optimal'),
  ];

  @override
  Widget build(BuildContext context) {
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
              'Ringkasan audit energi, biaya listrik, dan emisi karbon gedung kampus',
              style: TextStyle(
                fontSize: 13,
                color: context.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),

            // Period selector
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.softSurface,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: List.generate(_periods.length, (i) {
                  final selected = i == _selectedMonth;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedMonth = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color:
                              selected ? context.cardColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _periods[i],
                          style: TextStyle(
                            fontSize: 12.5,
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

            // Highlight KPI Banner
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
                      const Text(
                        'TOTAL PENGHEMATAN ENERGI',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                      StatusPill(
                        text: '+12.4% vs lalu',
                        backgroundColor:
                            AppColors.cyanAccent.withValues(alpha: 0.2),
                        textColor: AppColors.cyanAccent,
                        fontSize: 10.5,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '800 kWh',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Estimasi penghematan biaya Rp 1.152.000 • Reduksi 568 kg CO₂',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFFCBD5E1),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Bar Chart Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: ecoCardDecoration(context, radius: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Konsumsi Harian (kWh)',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                      StatusPill(
                        text: 'Puncak: Jum',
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
                      children: _dailyBars.map((item) {
                        final hFactor = (item.kwh / 150.0).clamp(0.15, 1.0);
                        final isPeak = item.day == 'Jum';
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
                              width: 26,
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
                              item.day,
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

            Text(
              'Efisiensi per Gedung',
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            ..._buildings.map((b) => Container(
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
                            'Skor Efisiensi: ${(b.score * 100).round()}%',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: context.textMuted,
                            ),
                          ),
                          StatusPill(
                            text: b.tag,
                            backgroundColor: context.softSurface,
                            textColor: context.textSecondary,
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
                    const SnackBar(
                      content: Text(
                        'Laporan PDF berhasil disiapkan untuk diunduh.',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: const Text(
                  'Unduh Laporan Audit PDF',
                  style: TextStyle(fontWeight: FontWeight.w700),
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
