import 'package:flutter/material.dart';
import '../models/eco_models.dart';
import '../theme/app_theme.dart';
import '../widgets/eco_app_bar.dart';
import '../widgets/status_badge.dart';
import 'room_detail_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _filterIndex = 0; // 0: Semua, 1: Belum Dibaca, 2: Kritis

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final all = state.notifications;

    final filtered = all.where((n) {
      if (_filterIndex == 1) return n.isUnread;
      if (_filterIndex == 2) return n.severity == NotificationSeverity.kritis;
      return true;
    }).toList();

    final unreadCount = state.unreadNotificationCount;

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: EcoAppBar(
        title: 'Notifikasi',
        showBack: true,
        onNotificationTap: () {},
        onProfileTap: () => Navigator.of(context).maybePop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Deteksi pelanggaran sensor dan respons otomatis SmartCampus',
              style: TextStyle(
                fontSize: 13,
                color: context.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),

            // Segmented Filter Bar
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.isDark
                    ? AppColors.surfaceTintDark
                    : const Color(0xFFE3EEFD),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                children: [
                  _FilterTab(
                    label: 'Semua',
                    selected: _filterIndex == 0,
                    onTap: () => setState(() => _filterIndex = 0),
                  ),
                  _FilterTab(
                    label: 'Belum Dibaca',
                    selected: _filterIndex == 1,
                    onTap: () => setState(() => _filterIndex = 1),
                  ),
                  _FilterTab(
                    label: 'Kritis',
                    selected: _filterIndex == 2,
                    onTap: () => setState(() => _filterIndex = 2),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Ringkasan Otomatis Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: ecoCardDecoration(context, radius: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CircleIconBadge(
                        icon: Icons.notifications_active_outlined,
                        backgroundColor: Color(0xFFDFF4FF),
                        iconColor: AppColors.navyDark,
                        size: 40,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'RINGKASAN OTOMATIS',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                    color: AppColors.tealPrimary,
                                  ),
                                ),
                                Text(
                                  'Aktif saat ini',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: context.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.45,
                                  color: context.textPrimary,
                                ),
                                children: [
                                  TextSpan(
                                    text: '$unreadCount peringatan belum dibaca: ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.tealPrimary,
                                    ),
                                  ),
                                  const TextSpan(
                                    text:
                                        'Lab Komputer 2 mendeteksi daya 2.4 kW saat kosong & Ruang 3.02 suhu berlebih.',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: context.borderColor),
                  const SizedBox(height: 12),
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
                      const SizedBox(width: 8),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 12,
                              color: context.textSecondary,
                            ),
                            children: [
                              const TextSpan(
                                text: 'Tingkat respons otomatis: ',
                              ),
                              TextSpan(
                                text: '100%',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: context.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      StatusPill(
                        text: 'IoT Live Grid',
                        backgroundColor: context.softSurface,
                        textColor: context.textMuted,
                        fontSize: 10.5,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Semua Notifikasi',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                  ),
                ),
                StatusPill(
                  text: '${filtered.length} Kejadian',
                  backgroundColor: context.softSurface,
                  textColor: context.textSecondary,
                  fontSize: 11,
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (filtered.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: ecoCardDecoration(context, radius: 22),
                child: Column(
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      size: 36,
                      color: context.textMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tidak ada notifikasi pada filter ini',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: context.textMuted,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...filtered.map((item) => _NotificationCard(
                    item: item,
                    onViewRoom: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RoomDetailScreen(roomId: item.roomId),
                        ),
                      );
                    },
                    onMarkRead: () => state.markNotificationRead(item.id),
                  )),
          ],
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? context.cardColor : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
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
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? context.textPrimary : context.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationItem item;
  final VoidCallback onViewRoom;
  final VoidCallback onMarkRead;

  const _NotificationCard({
    required this.item,
    required this.onViewRoom,
    required this.onMarkRead,
  });

  @override
  Widget build(BuildContext context) {
    final isRecovered = item.severity == NotificationSeverity.pulihOtomatis;
    final isCritical = item.severity == NotificationSeverity.kritis;

    final badgeLabel = switch (item.severity) {
      NotificationSeverity.kritis => 'KRITIS',
      NotificationSeverity.peringatan => 'PERINGATAN',
      NotificationSeverity.pulihOtomatis => 'PULIH OTOMATIS',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: ecoCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleIconBadge(
                icon: item.icon,
                backgroundColor: isRecovered
                    ? const Color(0xFFDFF6F4)
                    : context.softSurface,
                iconColor:
                    isRecovered ? AppColors.tealPrimary : AppColors.navyDark,
                size: 32,
                iconSize: 17,
              ),
              const SizedBox(width: 10),
              StatusPill(
                text: badgeLabel,
                backgroundColor: isRecovered
                    ? Colors.transparent
                    : (isCritical
                        ? const Color(0xFFE3EEFD)
                        : context.softSurface),
                textColor: isRecovered
                    ? AppColors.tealPrimary
                    : (isCritical ? AppColors.navyDark : context.textSecondary),
                fontSize: 10,
                padding: isRecovered
                    ? EdgeInsets.zero
                    : const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              ),
              const Spacer(),
              if (item.isUnread)
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.tealPrimary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.title,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${item.timestamp}  •  ${item.source}',
            style: TextStyle(
              fontSize: 11.5,
              color: context.textMuted,
            ),
          ),
          if (!isRecovered) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  flex: item.isUnread ? 6 : 10,
                  child: InkWell(
                    onTap: onViewRoom,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: context.softSurface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Lihat ruangan',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: context.textPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (item.isUnread) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 4,
                    child: InkWell(
                      onTap: onMarkRead,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: context.isDark
                              ? AppColors.surfaceTintDark
                              : const Color(0xFFF4F7FB),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Tanda dibaca',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
