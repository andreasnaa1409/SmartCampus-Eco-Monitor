import 'package:flutter/material.dart';
import '../models/eco_models.dart';
import '../theme/app_theme.dart';
import '../widgets/eco_app_bar.dart';
import '../widgets/eco_line_chart.dart';
import '../widgets/status_badge.dart';
import 'notifications_screen.dart';

class RoomDetailScreen extends StatefulWidget {
  final String roomId;

  const RoomDetailScreen({super.key, required this.roomId});

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  bool _isMonthlyView = false;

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

  void _showThresholdSheet(BuildContext context, RoomModel room) {
    final state = AppStateProvider.of(context);
    double minT = room.minTempThreshold;
    double maxT = room.maxTempThreshold;
    double maxEnergy = room.maxDailyEnergyKwh;

    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: context.borderColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Ubah Ambang Boros & Suhu — ${room.name}',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Atur batas kuota listrik harian (indikator dikatakan boros) serta rentang suhu ruangan.',
                    style: TextStyle(fontSize: 12.5, color: context.textMuted),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Batas Boros Listrik Harian:',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      Text(
                        '${maxEnergy.toStringAsFixed(0)} kWh/hari (${(maxEnergy * 30).toStringAsFixed(0)} kWh/bln)',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.tealPrimary,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: maxEnergy,
                    min: 8,
                    max: 30,
                    divisions: 22,
                    activeColor: AppColors.tealPrimary,
                    onChanged: (v) {
                      setModalState(() => maxEnergy = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Batas Suhu Min: ${minT.round()}°C',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      Text(
                        'Batas Suhu Maks: ${maxT.round()}°C',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.tealPrimary,
                        ),
                      ),
                    ],
                  ),
                  RangeSlider(
                    values: RangeValues(minT, maxT),
                    min: 16,
                    max: 32,
                    divisions: 16,
                    activeColor: AppColors.tealPrimary,
                    onChanged: (v) {
                      setModalState(() {
                        minT = v.start;
                        maxT = v.end;
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        state.updateRoomThreshold(
                          room.id,
                          minT,
                          maxT,
                          maxDailyEnergyKwh: maxEnergy,
                        );
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Ambang ${room.name} diperbarui: Boros > ${maxEnergy.round()} kWh/hari, Suhu ${minT.round()}°C - ${maxT.round()}°C',
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.navyDark,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'Simpan Ambang Baru',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final room = state.getRoomById(widget.roomId);
    final isAboveTemp = room.temperature > room.maxTempThreshold;
    final isBoros = room.isEnergyBoros;
    final tempProgress = ((room.temperature - 16) / 20).clamp(0.1, 1.0);

    final shownKwh = _isMonthlyView
        ? room.monthlyEnergyKwh
            .toStringAsFixed(0)
        : room.energyKwh.toStringAsFixed(1).replaceAll('.', ',');
    final shownQuota = _isMonthlyView
        ? '${room.maxMonthlyEnergyKwh.toStringAsFixed(0)} kWh/bln'
        : '${room.maxDailyEnergyKwh.toStringAsFixed(0)} kWh/hari';
    final shownCost = _isMonthlyView
        ? _formatRupiah(room.monthlyEnergyCostRp)
        : _formatRupiah(room.energyCostRp);

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: EcoAppBar(
        title: 'Detail Ruangan',
        showBack: true,
        onNotificationTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const NotificationsScreen()),
          );
        },
        onProfileTap: () => Navigator.of(context).maybePop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Room Telemetry Header Card
            Container(
              padding: const EdgeInsets.all(18),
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
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.cyanBright,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'ZONE TELEMETRY LIVE',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.9,
                                    color: context.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              room.name,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: context.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${room.building} - ${room.floor} | Kapasitas: ${room.capacity} Orang',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: context.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CircleIconBadge(
                        icon: room.icon,
                        backgroundColor: context.softSurface,
                        iconColor: AppColors.navyDark,
                        size: 42,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Dark alert banner
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navyDark,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color:
                                AppColors.tealPrimary.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.cyanAccent,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            room.alertSummary,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Penggunaan Energi (Per Hari & Per Bulan) + Indikator Dikatakan Boros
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
                        'Pemakaian Listrik',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: context.softSurface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            _DetailPeriodBtn(
                              label: 'Per Hari',
                              selected: !_isMonthlyView,
                              onTap: () =>
                                  setState(() => _isMonthlyView = false),
                            ),
                            _DetailPeriodBtn(
                              label: 'Per Bulan',
                              selected: _isMonthlyView,
                              onTap: () =>
                                  setState(() => _isMonthlyView = true),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: context.softSurface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isMonthlyView
                                    ? 'Konsumsi Bulan Ini'
                                    : 'Konsumsi Hari Ini',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: context.textMuted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    shownKwh,
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'kWh',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: context.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Biaya: $shownCost',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: context.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _isMonthlyView
                                    ? 'Rerata harian: ${room.energyKwh.toStringAsFixed(1)} kWh'
                                    : 'Est. bulanan: ${room.monthlyEnergyKwh.toStringAsFixed(0)} kWh',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: context.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: context.softSurface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Indikator Status Boros',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: context.textMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    '${room.efficiencyScore}',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    ' / 100',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: context.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              StatusPill(
                                text: isBoros
                                    ? 'Boros Energi (+${room.overLimitPercent}%)'
                                    : 'Efisien / Hemat',
                                backgroundColor: isBoros
                                    ? AppColors.navyDark
                                    : AppColors.tealPrimary,
                                textColor: Colors.white,
                                fontSize: 10,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Batas: $shownQuota',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: context.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Detail Indikator Dikatakan Boros Box
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.softSurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Indikator Dikatakan Boros:',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: context.textPrimary,
                              ),
                            ),
                            Text(
                              '${room.energyKwh.toStringAsFixed(1)} / ${room.maxDailyEnergyKwh.toStringAsFixed(0)} kWh',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: isBoros
                                    ? AppColors.danger
                                    : AppColors.tealPrimary,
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
                                .clamp(0.1, 1.0),
                            minHeight: 7,
                            backgroundColor: context.cardColor,
                            valueColor: AlwaysStoppedAnimation(
                              isBoros
                                  ? AppColors.navyDark
                                  : AppColors.tealPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• ${room.borosReason}\n'
                          '• Dikategorikan BOROS apabila pemakaian > ${room.maxDailyEnergyKwh.toStringAsFixed(0)} kWh/hari (${room.maxMonthlyEnergyKwh.toStringAsFixed(0)} kWh/bln) atau AC/Lampu menyala tanpa aktivitas.',
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.4,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'STATUS PERANGKAT',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: context.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...room.devices.map(
                    (dev) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: context.softSurface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(dev.icon, size: 18, color: context.textPrimary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              dev.name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                            ),
                          ),
                          if (dev.detail != null) ...[
                            Text(
                              dev.detail!,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: context.textMuted,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          StatusPill(
                            text: dev.badgeText,
                            backgroundColor: dev.isDarkBadge
                                ? AppColors.navyDark
                                : const Color(0xFFD9EEFF),
                            textColor: dev.isDarkBadge
                                ? Colors.white
                                : AppColors.tealDark,
                            fontSize: 10,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Suhu Highlight Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: ecoCardDecoration(context, radius: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.thermostat_rounded,
                            size: 17,
                            color: context.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Suhu',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      StatusPill(
                        text: isAboveTemp ? 'Di Atas Ambang' : 'Optimal',
                        backgroundColor: isAboveTemp
                            ? AppColors.navyDark
                            : AppColors.cyanSoft,
                        textColor:
                            isAboveTemp ? Colors.white : AppColors.tealDark,
                        fontSize: 10.5,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${room.temperature.toStringAsFixed(room.temperature.truncateToDouble() == room.temperature ? 0 : 1)}°C',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                          height: 1.0,
                        ),
                      ),
                      Text(
                        'Ambang: ${room.minTempThreshold.round()}°C - ${room.maxTempThreshold.round()}°C',
                        style: TextStyle(
                          fontSize: 12,
                          color: context.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: tempProgress,
                      minHeight: 7,
                      backgroundColor: context.softSurface,
                      valueColor: const AlwaysStoppedAnimation(
                        AppColors.cyanBright,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Humidity & Light 2-col row
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: ecoCardDecoration(context, radius: 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.water_drop_outlined,
                                  size: 15,
                                  color: context.textMuted,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Kelembapan',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: context.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.navyDark,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${room.humidity}%',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Optimal: 45% - 65%',
                          style: TextStyle(
                            fontSize: 11,
                            color: context.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: ecoCardDecoration(context, radius: 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.wb_sunny_outlined,
                                  size: 15,
                                  color: context.textMuted,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Cahaya',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: context.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.cyanBright,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${room.lightLux}',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: context.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Lux',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: context.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Target: 500 Lux',
                          style: TextStyle(
                            fontSize: 11,
                            color: context.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Tren Suhu 24 Jam Terakhir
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
                            'Tren Suhu 24 Jam Terakhir',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Monitoring kontinyu sensor DHT22',
                            style: TextStyle(
                              fontSize: 12,
                              color: context.textMuted,
                            ),
                          ),
                        ],
                      ),
                      StatusPill(
                        text: '24 Jam',
                        backgroundColor: context.softSurface,
                        textColor: context.textPrimary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  EcoLineChart(
                    values: room.hourlyTemp24h,
                    xLabels: const [
                      '00:00',
                      '04:00',
                      '08:00',
                      '12:00',
                      '14:00',
                      '16:00',
                      '20:00',
                    ],
                    highlightIndex: 5,
                    tooltipTitle:
                        '14:00 • ${room.temperature.toStringAsFixed(0)}°C',
                    thresholdValue: room.maxTempThreshold,
                    thresholdLabel:
                        'Max Ambang ${room.maxTempThreshold.round()}°C',
                    lineColor: AppColors.cyanBright,
                    height: 165,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Aktivitas Terkini Timeline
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
                        'Aktivitas Terkini',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                      Icon(
                        Icons.history_rounded,
                        size: 19,
                        color: context.textMuted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ...List.generate(room.activities.length, (index) {
                    final act = room.activities[index];
                    final isLast = index == room.activities.length - 1;
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: act.dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              if (!isLast)
                                Expanded(
                                  child: Container(
                                    width: 1.5,
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    color: context.borderColor,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                bottom: isLast ? 0 : 14,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          act.title,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: context.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          act.subtitle,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: context.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    act.time,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: context.textMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Bottom Action Buttons
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Rekomendasi Eco-Mode diterapkan pada ${room.name} (Target AC 24°C & hemat daya).',
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.eco_outlined,
                  color: AppColors.cyanAccent,
                  size: 20,
                ),
                label: const Text(
                  'Terapkan Rekomendasi Hemat Energi',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navyDark,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () => _showThresholdSheet(context, room),
                icon: Icon(
                  Icons.tune_rounded,
                  color: context.textPrimary,
                  size: 19,
                ),
                label: Text(
                  'Ubah Ambang Boros & Suhu Ruang Ini',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: context.cardColor,
                  side: BorderSide(color: context.borderColor),
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailPeriodBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DetailPeriodBtn({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
