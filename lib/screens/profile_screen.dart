import 'package:flutter/material.dart';
import '../models/eco_models.dart';
import '../theme/app_theme.dart';
import '../widgets/eco_app_bar.dart';
import '../widgets/status_badge.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onOpenNotifications;

  const ProfileScreen({super.key, required this.onOpenNotifications});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _unitCtrl;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final profile = AppStateProvider.of(context).profile;
      _nameCtrl = TextEditingController(text: profile.fullName);
      _emailCtrl = TextEditingController(text: profile.email);
      _unitCtrl = TextEditingController(text: profile.unit);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _unitCtrl.dispose();
    super.dispose();
  }

  String _themeStatusText(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'TERANG (AKTIF)',
      ThemeMode.dark => 'GELAP (AKTIF)',
      ThemeMode.system => 'SISTEM (AKTIF)',
    };
  }

  String _textScaleLabel(double scale) {
    if (scale < 0.95) return 'Kecil';
    if (scale > 1.05) return 'Besar';
    return 'Sedang';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final profile = state.profile;

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: EcoAppBar(
        title: 'Profil',
        onNotificationTap: widget.onOpenNotifications,
        onProfileTap: () {},
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Kelola informasi profil, preferensi tema, keamanan, dan preferensi notifikasi SmartCampus Anda.',
              style: TextStyle(
                fontSize: 13,
                color: context.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),

            // Profile Hero Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: ecoCardDecoration(context, radius: 26),
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.tealPrimary,
                              AppColors.navyDark,
                            ],
                          ),
                          border: Border.all(
                            color: context.softSurface,
                            width: 4,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          profile.fullName.isNotEmpty
                              ? profile.fullName
                                  .split(' ')
                                  .take(2)
                                  .map((e) => e[0])
                                  .join()
                                  .toUpperCase()
                              : 'RE',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 2,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.cyanBright,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: context.cardColor,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.verified_rounded,
                            color: AppColors.navyDark,
                            size: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    profile.fullName,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    profile.role,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.tealPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile.email,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: context.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  StatusPill(
                    text: 'Online - Terverifikasi',
                    backgroundColor: context.softSurface,
                    textColor: context.textPrimary,
                    showDot: true,
                    dotColor: AppColors.cyanBright,
                    fontSize: 11,
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pilih foto profil dari galeri...'),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: context.softSurface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.photo_camera_outlined,
                            size: 16,
                            color: AppColors.tealPrimary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Ubah Foto Profil',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Informasi Akun Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: ecoCardDecoration(context, radius: 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleIconBadge(
                        icon: Icons.badge_outlined,
                        backgroundColor: context.softSurface,
                        iconColor: AppColors.tealPrimary,
                        size: 36,
                        iconSize: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Informasi Akun',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _ProfileInputField(
                    label: 'NAMA LENGKAP',
                    controller: _nameCtrl,
                    icon: Icons.person_outline_rounded,
                  ),
                  const SizedBox(height: 14),
                  _ProfileInputField(
                    label: 'EMAIL RESMI',
                    controller: _emailCtrl,
                    icon: Icons.mail_outline_rounded,
                  ),
                  const SizedBox(height: 14),
                  _ProfileInputField(
                    label: 'PERAN PENGGUNA',
                    controller: TextEditingController(text: profile.role),
                    icon: Icons.verified_user_outlined,
                    readOnly: true,
                    trailingIcon: Icons.lock_outline_rounded,
                  ),
                  const SizedBox(height: 14),
                  _ProfileInputField(
                    label: 'UNIT KERJA',
                    controller: _unitCtrl,
                    icon: Icons.apartment_outlined,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        state.updateProfile(
                          fullName: _nameCtrl.text.trim(),
                          email: _emailCtrl.text.trim(),
                          unit: _unitCtrl.text.trim(),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Perubahan profil berhasil disimpan.'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text(
                        'Simpan Perubahan',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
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

            const SizedBox(height: 16),

            // Preferensi Tampilan Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: ecoCardDecoration(context, radius: 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleIconBadge(
                        icon: Icons.palette_outlined,
                        backgroundColor: context.softSurface,
                        iconColor: AppColors.tealPrimary,
                        size: 36,
                        iconSize: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Preferensi Tampilan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Mode Tampilan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: context.textSecondary,
                        ),
                      ),
                      Text(
                        _themeStatusText(state.themeMode),
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.tealPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: context.softSurface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        _ThemeChip(
                          label: 'Terang',
                          icon: Icons.wb_sunny_outlined,
                          selected: state.themeMode == ThemeMode.light,
                          onTap: () => state.setThemeMode(ThemeMode.light),
                        ),
                        _ThemeChip(
                          label: 'Gelap',
                          icon: Icons.dark_mode_outlined,
                          selected: state.themeMode == ThemeMode.dark,
                          onTap: () => state.setThemeMode(ThemeMode.dark),
                        ),
                        _ThemeChip(
                          label: 'Sistem',
                          icon: Icons.devices_outlined,
                          selected: state.themeMode == ThemeMode.system,
                          onTap: () => state.setThemeMode(ThemeMode.system),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ukuran Teks',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: context.textSecondary,
                        ),
                      ),
                      Text(
                        _textScaleLabel(state.textScale),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.tealPrimary,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: state.textScale,
                    min: 0.9,
                    max: 1.12,
                    divisions: 2,
                    activeColor: AppColors.cyanBright,
                    inactiveColor: context.softSurface,
                    onChanged: (v) => state.setTextScale(v),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Kecil',
                        style: TextStyle(fontSize: 11, color: context.textMuted),
                      ),
                      Text(
                        'Sedang',
                        style: TextStyle(fontSize: 11, color: context.textMuted),
                      ),
                      Text(
                        'Besar',
                        style: TextStyle(fontSize: 11, color: context.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Preferensi Notifikasi Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: ecoCardDecoration(context, radius: 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleIconBadge(
                        icon: Icons.notifications_active_outlined,
                        backgroundColor: context.softSurface,
                        iconColor: AppColors.tealPrimary,
                        size: 36,
                        iconSize: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Preferensi Notifikasi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _NotifSwitchRow(
                    title: 'Notifikasi Ambang Batas Suhu & Energi',
                    subtitle:
                        'Peringatan otomatis saat sensor melebihi ambang',
                    value: state.notifThreshold,
                    onChanged: state.toggleNotifThreshold,
                  ),
                  Divider(height: 22, color: context.borderColor),
                  _NotifSwitchRow(
                    title: 'Notifikasi Email Mingguan',
                    subtitle: 'Ringkasan konsumsi energi dan efisiensi kampus',
                    value: state.notifWeeklyEmail,
                    onChanged: state.toggleNotifWeeklyEmail,
                  ),
                  Divider(height: 22, color: context.borderColor),
                  _NotifSwitchRow(
                    title: 'Notifikasi Push Real-time',
                    subtitle: 'Pembaruan langsung telemetri IoT ruangan aktif',
                    value: state.notifPushRealtime,
                    onChanged: state.toggleNotifPushRealtime,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Keamanan Akun Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: ecoCardDecoration(context, radius: 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleIconBadge(
                        icon: Icons.shield_outlined,
                        backgroundColor: context.softSurface,
                        iconColor: AppColors.tealPrimary,
                        size: 36,
                        iconSize: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Keamanan Akun',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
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
                        Icon(
                          Icons.key_outlined,
                          size: 18,
                          color: context.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PASSWORD',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: context.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '••••••••••••',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: context.textPrimary,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Dialog ubah kata sandi tersedia setelah integrasi backend.',
                                ),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: context.cardColor,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.edit_outlined,
                                  size: 14,
                                  color: AppColors.tealPrimary,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Ganti Password',
                                  style: TextStyle(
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
                  ),
                  const SizedBox(height: 10),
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
                        Icon(
                          Icons.smartphone_rounded,
                          size: 18,
                          color: context.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'VERIFIKASI DUA LANGKAH',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: context.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '2FA Authenticator',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: context.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const StatusPill(
                          text: 'Aktif',
                          icon: Icons.verified_user_outlined,
                          backgroundColor: AppColors.cyanAccent,
                          textColor: AppColors.navyDark,
                          fontSize: 11,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Logout button
            InkWell(
              onTap: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              },
              borderRadius: BorderRadius.circular(22),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: ecoCardDecoration(context, radius: 22),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      size: 19,
                      color: context.textPrimary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Keluar dari Akun',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: context.textPrimary,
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

class _ProfileInputField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final bool readOnly;
  final IconData? trailingIcon;

  const _ProfileInputField({
    required this.label,
    required this.controller,
    required this.icon,
    this.readOnly = false,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
            color: context.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          readOnly: readOnly,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: readOnly ? context.textMuted : context.textPrimary,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: context.softSurface,
            prefixIcon: Icon(icon, size: 19, color: context.textMuted),
            suffixIcon: trailingIcon != null
                ? Icon(trailingIcon, size: 18, color: context.textMuted)
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class _ThemeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeChip({
    required this.label,
    required this.icon,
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? context.textPrimary : context.textMuted,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? context.textPrimary : context.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotifSwitchRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotifSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11.5,
                  color: context.textMuted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.white,
          activeTrackColor: AppColors.cyanAccent,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: const Color(0xFFCBD5E1),
        ),
      ],
    );
  }
}
