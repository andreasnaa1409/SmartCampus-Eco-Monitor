import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/eco_app_bar.dart';
import '../widgets/eco_line_chart.dart';
import '../widgets/status_badge.dart';

class HistoryScreen extends StatefulWidget {
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenProfile;

  const HistoryScreen({
    super.key,
    required this.onOpenNotifications,
    required this.onOpenProfile,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _periodIndex = 1; // 0: 24H, 1: 7D, 2: 30D, 3: Kustom
  int _metricIndex = 0; // 0: Suhu, 1: Kelembapan, 2: Cahaya, 3: Energi
  int _page = 1;

  static const _periods = ['24H', '7D', '30D', 'Kustom'];
  static const _metrics = [
    (label: 'Suhu °C', icon: Icons.thermostat_rounded, unit: '°C', title: 'Suhu'),
    (label: 'Kelembapan %', icon: Icons.water_drop_outlined, unit: '%', title: 'Kelembapan'),
    (label: 'Cahaya Lux', icon: Icons.wb_sunny_outlined, unit: 'Lux', title: 'Cahaya'),
    (label: 'Energi kWh', icon: Icons.bolt_rounded, unit: 'kWh', title: 'Energi'),
  ];

  List<double> get _chartValues {
    final rows = MockData.historyRows;
    return switch (_metricIndex) {
      0 => rows.map((r) => r.temperature).toList(),
      1 => rows.map((r) => r.humidity.toDouble()).toList(),
      2 => rows.map((r) => r.lightLux.toDouble()).toList(),
      _ => rows.map((r) => r.energyKwh).toList(),
    };
  }

  ({String min, String avg, String max, String peak}) get _summaryStats {
    return switch (_metricIndex) {
      0 => (min: '24,0', avg: '28,0', max: '28,8', peak: '28,8°C'),
      1 => (min: '58', avg: '61', max: '63', peak: '63%'),
      2 => (min: '410', avg: '473', max: '520', peak: '520 Lux'),
      _ => (min: '12,4', avg: '17,9', max: '22,4', peak: '22,4 kWh'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final metric = _metrics[_metricIndex];
    final stats = _summaryStats;

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: EcoAppBar(
        title: 'Riwayat',
        onNotificationTap: widget.onOpenNotifications,
        onProfileTap: widget.onOpenProfile,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.cyanBright,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'TELEMETRI TERVERIFIKASI',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: context.textMuted,
                      ),
                    ),
                  ],
                ),
                StatusPill(
                  text: 'Sinkron 14:02 WIB',
                  backgroundColor: context.softSurface,
                  textColor: context.textPrimary,
                  fontSize: 10.5,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Telusuri data sensor historis dengan fluktuasi dan metrik terperinci',
              style: TextStyle(
                fontSize: 13,
                color: context.textMuted,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 14),

            // Period selector (24H / 7D / 30D / Kustom)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.softSurface,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: List.generate(_periods.length, (i) {
                  final selected = i == _periodIndex;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _periodIndex = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color:
                              selected ? context.cardColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: selected
                              ? const [
                                  BoxShadow(
                                    color: Color(0x0F0F172A),
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ]
                              : null,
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

            const SizedBox(height: 12),

            // Sensor filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_metrics.length, (i) {
                  final m = _metrics[i];
                  final selected = i == _metricIndex;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => _metricIndex = i),
                      borderRadius: BorderRadius.circular(22),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.navyDark
                              : context.cardColor,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: selected
                                ? AppColors.navyDark
                                : context.borderColor,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              m.icon,
                              size: 16,
                              color: selected
                                  ? AppColors.cyanAccent
                                  : context.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              m.label,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : context.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 20),

            // Ringkasan header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ringkasan ${metric.title}',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                  ),
                ),
                const Row(
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 15,
                      color: AppColors.tealPrimary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Tervalidasi',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.tealPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 3 Summary Mini Cards (Minimum / Rata-Rata / Maksimum)
            Row(
              children: [
                Expanded(
                  child: _MiniStatCard(
                    icon: Icons.arrow_downward_rounded,
                    iconBg: context.softSurface,
                    iconColor: AppColors.tealPrimary,
                    label: 'MINIMUM',
                    labelColor: context.textMuted,
                    value: stats.min,
                    unit: metric.unit,
                    progress: 0.45,
                    barColor: AppColors.cyanBright,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniStatCard(
                    icon: Icons.bar_chart_rounded,
                    iconBg: const Color(0xFFD9F3FF),
                    iconColor: AppColors.tealDark,
                    label: 'RATA-RATA',
                    labelColor: AppColors.tealPrimary,
                    value: stats.avg,
                    unit: metric.unit,
                    progress: 0.72,
                    barColor: AppColors.tealPrimary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniStatCard(
                    icon: Icons.arrow_upward_rounded,
                    iconBg: context.softSurface,
                    iconColor: AppColors.navyDark,
                    label: 'MAKSIMUM',
                    labelColor: context.textMuted,
                    value: stats.max,
                    unit: metric.unit,
                    progress: 0.92,
                    barColor: AppColors.navyDark,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Tren Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: ecoCardDecoration(context, radius: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleIconBadge(
                        icon: Icons.show_chart_rounded,
                        backgroundColor: context.softSurface,
                        iconColor: AppColors.tealPrimary,
                        size: 36,
                        iconSize: 19,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tren ${metric.title}',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: context.textPrimary,
                              ),
                            ),
                            Text(
                              'Fluktuasi harian berkala',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: context.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StatusPill(
                        text: 'Puncak: ${stats.peak}',
                        backgroundColor: context.softSurface,
                        textColor: context.textPrimary,
                        showDot: true,
                        dotColor: AppColors.cyanBright,
                        fontSize: 10.5,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  EcoLineChart(
                    values: _chartValues,
                    xLabels: const [
                      '08:00',
                      '09:00',
                      '10:00',
                      '11:00',
                      '12:00',
                      '13:00',
                      '14:00',
                    ],
                    highlightIndex: _chartValues.length - 1,
                    tooltipTitle: stats.peak,
                    tooltipSubtitle: '14:00',
                    showAllPoints: true,
                    showYAxis: true,
                    yUnit: metric.unit == 'Lux' ? '' : metric.unit,
                    height: 185,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Tabel Data Mentah header + Ekspor CSV
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tabel Data Mentah',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Catatan pembacaan sensor setiap jam pada periode terpilih',
                        style: TextStyle(
                          fontSize: 12,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Data telemetri berhasil diekspor ke smartcampus_riwayat.csv',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.download_rounded, size: 15),
                  label: const Text(
                    'Ekspor CSV',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navyDark,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Data Table Card
            Container(
              decoration: ecoCardDecoration(context, radius: 22),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStatePropertyAll(
                        context.softSurface,
                      ),
                      columnSpacing: 22,
                      horizontalMargin: 16,
                      dataRowMinHeight: 46,
                      dataRowMaxHeight: 50,
                      columns: [
                        DataColumn(
                          label: Text(
                            'WAKTU (WIB)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: context.textSecondary,
                            ),
                          ),
                        ),
                        DataColumn(
                          numeric: true,
                          label: Text(
                            'SUHU\n(°C)',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: context.textSecondary,
                            ),
                          ),
                        ),
                        DataColumn(
                          numeric: true,
                          label: Text(
                            'KELEMBAPAN\n(%)',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: context.textSecondary,
                            ),
                          ),
                        ),
                        DataColumn(
                          numeric: true,
                          label: Text(
                            'CAHAYA\n(LUX)',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: context.textSecondary,
                            ),
                          ),
                        ),
                      ],
                      rows: MockData.historyRows.map((row) {
                        return DataRow(
                          color: row.isPeak
                              ? WidgetStatePropertyAll(
                                  context.softSurface.withValues(alpha: 0.7),
                                )
                              : null,
                          cells: [
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (row.isPeak) ...[
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: AppColors.cyanBright,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  Text(
                                    row.timeLabel,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: row.isPeak
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(
                              Text(
                                row.temperature
                                    .toStringAsFixed(1)
                                    .replaceAll('.', ','),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: row.isPeak
                                      ? AppColors.tealPrimary
                                      : context.textPrimary,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                '${row.humidity}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: context.textSecondary,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                '${row.lightLux}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: context.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),

                  // Pagination footer
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: context.borderColor),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Menampilkan 7 dari 168 entri',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: context.textMuted,
                          ),
                        ),
                        Row(
                          children: [
                            _PageArrowButton(
                              icon: Icons.chevron_left_rounded,
                              onTap: _page > 1
                                  ? () => setState(() => _page--)
                                  : null,
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                '$_page',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: context.textPrimary,
                                ),
                              ),
                            ),
                            _PageArrowButton(
                              icon: Icons.chevron_right_rounded,
                              onTap: _page < 24
                                  ? () => setState(() => _page++)
                                  : null,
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
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final Color labelColor;
  final String value;
  final String unit;
  final double progress;
  final Color barColor;

  const _MiniStatCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.labelColor,
    required this.value,
    required this.unit,
    required this.progress,
    required this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: ecoCardDecoration(context, radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleIconBadge(
            icon: icon,
            backgroundColor: iconBg,
            iconColor: iconColor,
            size: 32,
            iconSize: 17,
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(width: 2),
                Text(
                  unit,
                  style: TextStyle(
                    fontSize: 11,
                    color: context.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: context.softSurface,
              valueColor: AlwaysStoppedAnimation(barColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _PageArrowButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: context.softSurface,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 18,
          color: onTap != null ? context.textPrimary : context.textMuted,
        ),
      ),
    );
  }
}
