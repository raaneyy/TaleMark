import 'dart:ui';
<<<<<<< HEAD
import 'package:material_ui/material_ui.dart';
import '../app_theme.dart';
=======
>>>>>>> front-end_calvin

import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../l10n/app_strings.dart';

// ─────────────────────── Konstanta & helper palet dinamis ───────────────────────
AppPalette get _p => AppSettings.instance.palette;
Color get _kBg => _p.bg;
Color get _kCard => _p.card;
Color get _kInk => _p.ink;
Color get _kMuted => _p.muted;
Color get _kBody => _p.body;
Color get _kSub => _p.sub;
Color get _kInset => _p.inset;
Color get _kDivider => _p.divider;
Color get _kSwitchOff => _p.switchOff;
Color get _kDanger => _p.danger;
Color get _kWarn => _p.warn;
Color get _kOk => _p.ok;
const _kSerif = 'Newsreader';
const _kSans = 'Inter';

/// Callback untuk mengganti kata sandi ke server / Firebase / API.
/// Kembalikan `null` jika BERHASIL, atau teks pesan error jika GAGAL
/// (contoh: 'Kata sandi saat ini salah').
typedef ChangePasswordCallback = Future<String?> Function(
  String currentPassword,
  String newPassword,
);

/// Hanya untuk preview layar ini secara terpisah.
/// Aplikasi sebenarnya tetap dijalankan dari main.dart.
void main() {
  runApp(
    AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (_, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.current,
        home: const SettingsScreen(),
      ),
    ),
  );
}

BoxDecoration _cardDecoration() => BoxDecoration(
      color: _kCard,
      borderRadius: BorderRadius.circular(16),
      border: _p.isDark ? Border.all(color: _p.border, width: 0.8) : null,
      boxShadow: _p.isDark
          ? null
          : [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
    );

// ─────────────────────── Data pilihan tema ───────────────────────
class _ThemeOption {
  final String nameId;
  final String nameEn;
  final String typeId;
  final String typeEn;
  final Color previewBg;
  final Color previewInk;

  const _ThemeOption({
    required this.nameId,
    required this.nameEn,
    required this.typeId,
    required this.typeEn,
    required this.previewBg,
    required this.previewInk,
  });

  String get name => AppStrings.t(nameId, nameEn);
  String get type => AppStrings.t(typeId, typeEn);
}

const _themeOptions = [
  _ThemeOption(
    nameId: 'Kertas Hangat',
    nameEn: 'Warm Paper',
    typeId: 'Kertas',
    typeEn: 'Paper',
    previewBg: Color(0xFFF7F7F5),
    previewInk: Color(0xFF2A2A28),
  ),
  _ThemeOption(
    nameId: 'Gelap Lilin',
    nameEn: 'Warm Sepia',
    typeId: 'Sepia',
    typeEn: 'Sepia',
    previewBg: Color(0xFFF5EBD3),
    previewInk: Color(0xFF4A3F2A),
  ),
  _ThemeOption(
    nameId: 'Malam Pekat',
    nameEn: 'Deep Night',
    typeId: 'OLED',
    typeEn: 'OLED',
    previewBg: Colors.black,
    previewInk: Colors.white,
  ),
];

const _languages = [
  (code: 'id', label: 'Bahasa Indonesia'),
  (code: 'en', label: 'English'),
];

// ─────────────────────── Settings Screen ───────────────────────
class SettingsScreen extends StatefulWidget {
  /// Dipanggil setelah pengguna mengonfirmasi keluar dari akun.
  final VoidCallback? onLogout;

  /// Dipanggil saat pengguna menyimpan kata sandi baru.
  /// Jika null, layar ini hanya menjalankan simulasi (demo).
  final ChangePasswordCallback? onChangePassword;

  final String userName;
  final String userHandle;
  final String userInitial;
  final String? avatarUrl;
  final VoidCallback? onEditProfile;

  const SettingsScreen({
    super.key,
    this.onLogout,
    this.onChangePassword,
    this.userName = 'Agustina',
    this.userHandle = '@agussmahtuah',
    this.userInitial = 'A',
    this.avatarUrl,
    this.onEditProfile,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _passwordChangedNow = false;

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _soon() => _snack(
        AppStrings.t('Fitur ini segera hadir', 'This feature is coming soon'),
      );

  Future<void> _changePassword() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ChangePasswordSheet(onSubmit: widget.onChangePassword),
    );
    if (ok == true && mounted) {
      setState(() => _passwordChangedNow = true);
      _snack(
        AppStrings.t(
          'Kata sandi berhasil diubah',
          'Password changed successfully',
        ),
      );
    }
  }

  Future<void> _pickLanguage() async {
    final currentCode = AppSettings.instance.languageCode;
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.t('Bahasa Aplikasi', 'App Language'),
                style: TextStyle(
                  fontFamily: _kSerif,
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: _kInk,
                ),
              ),
              const SizedBox(height: 8),
              for (final lang in _languages)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    lang.label,
                    style: TextStyle(
                      fontFamily: _kSans,
                      fontSize: 16,
                      color: _kInk,
                    ),
                  ),
                  trailing: lang.code == currentCode
                      ? Icon(Icons.check_rounded, color: _kInk)
                      : null,
                  onTap: () => Navigator.pop(ctx, lang.code),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) {
      await AppSettings.instance.setLanguageCode(picked);
    }
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black26,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Dialog(
          backgroundColor: _kCard,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    icon: Icon(Icons.arrow_back, size: 20, color: _kInk),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.t('Keluar dari akun?', 'Sign out of account?'),
                  style: AppTheme.serif(size: 26, color: _kInk),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.t(
                    'Kamu perlu masuk lagi untuk melanjutkan membaca.',
                    'You will need to sign in again to continue reading.',
                  ),
                  style: TextStyle(fontSize: 14, color: _kMuted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _p.surfaceStrong,
                    foregroundColor: _p.onPrimary,
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: Text(AppStrings.t('Ya, keluar', 'Yes, sign out')),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  style: TextButton.styleFrom(
                    backgroundColor: _kInset,
                    foregroundColor: _kInk,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(AppStrings.t('Tetap masuk', 'Stay signed in')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (ok == true && mounted) {
      if (widget.onLogout != null) {
        widget.onLogout!();
      } else {
        _snack(
          AppStrings.t('Berhasil keluar (demo)', 'Signed out (demo)'),
        );
      }
    }
  }

  void _showAbout() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: _kCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _kInset,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.auto_stories_outlined,
                  size: 28,
                  color: _kInk,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'TaleMark',
                style: TextStyle(
                  fontFamily: _kSerif,
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: _kInk,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.t(
                  'Edisi Cetak Ke-IV  •  v2.4.0',
                  'Fourth Print Edition  •  v2.4.0',
                ),
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 13,
                  color: _kSub,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.t(
                  'TaleMark adalah aplikasi pelacak bacaan dan catatan literasi personal. '
                      'Dirancang untuk pembaca yang ingin mendokumentasikan perjalanan membaca '
                      'mereka dengan cara yang bermakna.',
                  'TaleMark is a personal reading tracker and literacy journal app. '
                      'Designed for readers who want to document their reading journey '
                      'in a meaningful way.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 14,
                  height: 1.5,
                  color: _kBody,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: TextButton.styleFrom(
                    backgroundColor: _kInset,
                    foregroundColor: _kInk,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(AppStrings.t('Tutup', 'Close')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showGuidelines() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _kSwitchOff,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              AppStrings.t(
                'Panduan Komunitas & Syarat',
                'Community Guidelines & Terms',
              ),
              style: TextStyle(
                fontFamily: _kSerif,
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: _kInk,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.t(
                'Terakhir diperbarui: Oktober 2026',
                'Last updated: October 2026',
              ),
              style: TextStyle(fontFamily: _kSans, fontSize: 13, color: _kSub),
            ),
            const SizedBox(height: 20),
            _guideSection(
              AppStrings.t('1. Etika Kurasi Catatan', '1. Note Curation Ethics'),
              [
                AppStrings.t(
                  'Kutipan harus berasal dari buku yang benar-benar Anda baca.',
                  'Quotes must come from books you have actually read.',
                ),
                AppStrings.t(
                  'Sertakan nomor halaman jika memungkinkan.',
                  'Include page numbers whenever possible.',
                ),
                AppStrings.t(
                  'Berikan atribusi yang tepat kepada penulis.',
                  'Give proper attribution to the author.',
                ),
              ],
            ),
            _guideSection(
              AppStrings.t('2. Konten yang Dilarang', '2. Prohibited Content'),
              [
                AppStrings.t(
                  'Spoiler tanpa peringatan yang jelas.',
                  'Spoilers without clear warnings.',
                ),
                AppStrings.t(
                  'Ujaran kebencian atau diskriminasi.',
                  'Hate speech or discrimination.',
                ),
                AppStrings.t(
                  'Spam atau promosi berlebihan.',
                  'Spam or excessive promotion.',
                ),
                AppStrings.t(
                  'Plagiarisme atau pelanggaran hak cipta.',
                  'Plagiarism or copyright infringement.',
                ),
              ],
            ),
            _guideSection(
              AppStrings.t('3. Interaksi Komunitas', '3. Community Interaction'),
              [
                AppStrings.t(
                  'Bersikap sopan dan menghargai pendapat pembaca lain.',
                  'Be polite and respect other readers\' opinions.',
                ),
                AppStrings.t(
                  'Diskusi harus konstruktif dan relevan.',
                  'Discussions must remain constructive and relevant.',
                ),
                AppStrings.t(
                  'Gunakan fitur laporan untuk konten yang melanggar.',
                  'Use the report feature for violating content.',
                ),
              ],
            ),
            _guideSection(
              AppStrings.t('4. Privasi & Data', '4. Privacy & Data'),
              [
                AppStrings.t(
                  'TaleMark menghormati privasi data pembaca.',
                  'TaleMark respects reader data privacy.',
                ),
                AppStrings.t(
                  'Data bacaan Anda tidak dibagikan tanpa izin.',
                  'Your reading data is never shared without permission.',
                ),
                AppStrings.t(
                  'Anda dapat menghapus akun kapan saja.',
                  'You can delete your account at any time.',
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(ctx),
                style: TextButton.styleFrom(
                  backgroundColor: _kInset,
                  foregroundColor: _kInk,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(AppStrings.t('Saya Mengerti', 'I Understand')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _guideSection(String title, List<String> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: _kSans,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _kInk,
            ),
          ),
          const SizedBox(height: 8),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ',
                    style: TextStyle(fontSize: 14, color: _kBody),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        fontFamily: _kSans,
                        fontSize: 14,
                        height: 1.5,
                        color: _kBody,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, _) {
        final settings = AppSettings.instance;
        final currentLangLabel = settings.isEnglish
            ? 'English'
            : 'Bahasa Indonesia';
        final passwordSubtitle = _passwordChangedNow
            ? AppStrings.t('Terakhir diubah baru saja', 'Last changed just now')
            : AppStrings.t(
                'Terakhir diubah 3 bulan lalu',
                'Last changed 3 months ago',
              );

        return Scaffold(
          backgroundColor: _kBg,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 40),
              children: [
                _buildTopBar(),
                const SizedBox(height: 8),
                _buildProfileCard(),
                const SizedBox(height: 32),

                _SectionLabel(
                  AppStrings.t(
                    'PREFERENSI MEMBACA & TAMPILAN',
                    'READING & APPEARANCE PREFERENCES',
                  ),
                ),
                _SettingsCard(
                  children: [
                    _buildThemeBlock(settings),
                    _SettingRow(
                      icon: Icons.translate_rounded,
                      title: AppStrings.t('Bahasa', 'Language'),
                      trailing: _LanguagePill(label: currentLangLabel),
                      showChevron: true,
                      onTap: _pickLanguage,
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                _SectionLabel(
                  AppStrings.t('KEAMANAN AKUN', 'ACCOUNT SECURITY'),
                ),
                _SettingsCard(
                  children: [
                    _SettingRow(
                      icon: Icons.lock_outline_rounded,
                      title: AppStrings.t('Ganti Kata Sandi', 'Change Password'),
                      subtitle: passwordSubtitle,
                      showChevron: true,
                      onTap: _changePassword,
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                _SectionLabel(AppStrings.t('PUSTAKA', 'LIBRARY')),
                _SettingsCard(
                  children: [
                    _SettingRow(
                      icon: Icons.alarm_rounded,
                      title: AppStrings.t('Notifikasi', 'Notifications'),
                      trailing: _Toggle(
                        value: settings.notifOn,
                        onChanged: (v) => settings.setNotifOn(v),
                      ),
                      onTap: () => settings.setNotifOn(!settings.notifOn),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                _SectionLabel(
                  AppStrings.t('TENTANG & DUKUNGAN', 'ABOUT & SUPPORT'),
                ),
                _SettingsCard(
                  children: [
                    _SettingRow(
                      icon: Icons.auto_stories_outlined,
                      title: AppStrings.t('Tentang TaleMark', 'About TaleMark'),
                      subtitle: AppStrings.t(
                        'Edisi Cetak Ke-IV',
                        'Fourth Print Edition',
                      ),
                      trailing: Text(
                        'v2.4.0',
                        style: TextStyle(
                          fontFamily: _kSans,
                          fontSize: 14,
                          color: _kSub,
                        ),
                      ),
                      showChevron: true,
                      onTap: _showAbout,
                    ),
                    _SettingRow(
                      icon: Icons.menu_book_outlined,
                      title: AppStrings.t(
                        'Panduan Komunitas & Syarat',
                        'Community Guidelines & Terms',
                      ),
                      subtitle: AppStrings.t(
                        'Etika kurasi catatan buku',
                        'Book note curation ethics',
                      ),
                      showChevron: true,
                      onTap: _showGuidelines,
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                _buildLogoutButton(),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Top bar ──
  Widget _buildTopBar() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(Icons.chevron_left_rounded, size: 34, color: _kInk),
        ),
        const SizedBox(width: 6),
        Text(
          AppStrings.t('Pengaturan', 'Settings'),
          style: TextStyle(
            fontFamily: _kSerif,
            fontSize: 26,
            fontWeight: FontWeight.w500,
            color: _kInk,
          ),
        ),
      ],
    );
  }

  // ── Kartu profil ──
  Widget _buildProfileCard() {
    return Container(
      decoration: _cardDecoration(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: widget.onEditProfile ?? _soon,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                _Avatar(
                  size: 54,
                  initial: widget.userInitial,
                  avatarUrl: widget.avatarUrl,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.userName,
                        style: TextStyle(
                          fontFamily: _kSerif,
                          fontSize: 24,
                          fontWeight: FontWeight.w500,
                          color: _kInk,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.userHandle}  •  ${AppStrings.t('Pembaca TaleMark', 'TaleMark Reader')}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: _kSans,
                          fontSize: 13,
                          color: _kSub,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 24,
                  color: _kBody,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Blok Tema Tampilan (judul + switch + pilihan tema) ──
  Widget _buildThemeBlock(AppSettings settings) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.palette_outlined, size: 26, color: _kBody),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.t('Tema Tampilan', 'Appearance Theme'),
                      style: TextStyle(
                        fontFamily: _kSans,
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: _kInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.t(
                        'Pilihan nuansa membaca',
                        'Choose your reading ambiance',
                      ),
                      style: TextStyle(
                        fontFamily: _kSans,
                        fontSize: 14,
                        color: _kSub,
                      ),
                    ),
                  ],
                ),
              ),
              _Toggle(
                value: settings.isDark,
                onChanged: (v) => settings.toggleDarkMode(v),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (int i = 0; i < _themeOptions.length; i++)
                _ThemeTile(
                  option: _themeOptions[i],
                  selected: settings.themeIndex == i,
                  onTap: () => settings.setThemeIndex(i),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Tombol keluar ──
  Widget _buildLogoutButton() {
    return Material(
      color: _kInset,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _confirmLogout,
        child: SizedBox(
          height: 58,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.logout_rounded, size: 22, color: _kDanger),
              const SizedBox(width: 12),
              Text(
                AppStrings.t('Keluar dari Akun', 'Sign Out'),
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: _kDanger,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────── Sheet Ganti Kata Sandi ───────────────────────
class _ChangePasswordSheet extends StatefulWidget {
  final ChangePasswordCallback? onSubmit;

  const _ChangePasswordSheet({this.onSubmit});

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _currentC = TextEditingController();
  final _newC = TextEditingController();
  final _confirmC = TextEditingController();

  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;
  bool _loading = false;
  String? _serverError;

  @override
  void dispose() {
    _currentC.dispose();
    _newC.dispose();
    _confirmC.dispose();
    super.dispose();
  }

  int _strength(String p) {
    int score = 0;
    if (p.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[a-z]').hasMatch(p)) score++;
    if (RegExp(r'\d').hasMatch(p) && RegExp(r'[^A-Za-z0-9]').hasMatch(p)) {
      score++;
    }
    return score < 1 ? 1 : score;
  }

  String? _validateCurrent(String? v) {
    if (v == null || v.isEmpty) {
      return AppStrings.t(
        'Masukkan kata sandi saat ini',
        'Enter your current password',
      );
    }
    return null;
  }

  String? _validateNew(String? v) {
    if (v == null || v.isEmpty) {
      return AppStrings.t('Masukkan kata sandi baru', 'Enter a new password');
    }
    if (v.length < 8) {
      return AppStrings.t('Minimal 8 karakter', 'Minimum 8 characters');
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return AppStrings.t(
        'Harus mengandung huruf dan angka',
        'Must contain both letters and numbers',
      );
    }
    if (v == _currentC.text) {
      return AppStrings.t(
        'Tidak boleh sama dengan kata sandi lama',
        'Must be different from your current password',
      );
    }
    return null;
  }

  String? _validateConfirm(String? v) {
    if (v == null || v.isEmpty) {
      return AppStrings.t('Ulangi kata sandi baru', 'Re-enter new password');
    }
    if (v != _newC.text) {
      return AppStrings.t(
        'Konfirmasi kata sandi tidak cocok',
        'Password confirmation does not match',
      );
    }
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _serverError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    String? error;
    try {
      final cb = widget.onSubmit;
      if (cb != null) {
        error = await cb(_currentC.text, _newC.text);
      } else {
        await Future.delayed(const Duration(milliseconds: 800));
      }
    } catch (_) {
      error = AppStrings.t(
        'Terjadi kesalahan. Coba lagi.',
        'Something went wrong. Please try again.',
      );
    }

    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _loading = false;
        _serverError = error;
      });
    }
  }

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required bool visible,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
    TextInputAction action = TextInputAction.next,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: !visible,
      enabled: !_loading,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      textInputAction: action,
      autocorrect: false,
      enableSuggestions: false,
      style: TextStyle(fontFamily: _kSans, fontSize: 15, color: _kInk),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: _kInset,
        labelStyle: TextStyle(
          fontFamily: _kSans,
          fontSize: 14,
          color: _kMuted,
        ),
        floatingLabelStyle: TextStyle(
          fontFamily: _kSans,
          fontSize: 14,
          color: _kInk,
        ),
        errorStyle: TextStyle(
          fontFamily: _kSans,
          fontSize: 12,
          color: _kDanger,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: _border(Colors.transparent),
        enabledBorder: _border(Colors.transparent),
        disabledBorder: _border(Colors.transparent),
        focusedBorder: _border(_kInk, 1.2),
        errorBorder: _border(_kDanger),
        focusedErrorBorder: _border(_kDanger, 1.2),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            size: 20,
            color: _kMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildStrength() {
    if (_newC.text.isEmpty) return const SizedBox.shrink();

    final s = _strength(_newC.text);
    final colors = [_kDanger, _kWarn, _kOk];
    final labels = [
      AppStrings.t('Lemah', 'Weak'),
      AppStrings.t('Sedang', 'Medium'),
      AppStrings.t('Kuat', 'Strong'),
    ];
    final color = colors[s - 1];

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                for (int i = 0; i < 3; i++)
                  Expanded(
                    child: Container(
                      height: 4,
                      margin: EdgeInsets.only(right: i < 2 ? 4 : 0),
                      decoration: BoxDecoration(
                        color: i < s ? color : _kSwitchOff,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            labels[s - 1],
            style: TextStyle(
              fontFamily: _kSans,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(22, 12, 22, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _kSwitchOff,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.t('Ganti Kata Sandi', 'Change Password'),
                    style: TextStyle(
                      fontFamily: _kSerif,
                      fontSize: 26,
                      fontWeight: FontWeight.w500,
                      color: _kInk,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _loading ? null : () => Navigator.pop(context),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 22,
                    color: _kBody,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              AppStrings.t(
                'Gunakan minimal 8 karakter dengan kombinasi huruf dan angka.',
                'Use at least 8 characters with a combination of letters and numbers.',
              ),
              style: TextStyle(
                fontFamily: _kSans,
                fontSize: 14,
                height: 1.4,
                color: _kSub,
              ),
            ),
            const SizedBox(height: 20),
            _field(
              label: AppStrings.t('Kata sandi saat ini', 'Current password'),
              controller: _currentC,
              visible: _showCurrent,
              onToggle: () => setState(() => _showCurrent = !_showCurrent),
              validator: _validateCurrent,
            ),
            const SizedBox(height: 14),
            _field(
              label: AppStrings.t('Kata sandi baru', 'New password'),
              controller: _newC,
              visible: _showNew,
              onToggle: () => setState(() => _showNew = !_showNew),
              validator: _validateNew,
              onChanged: (_) => setState(() {}),
            ),
            _buildStrength(),
            const SizedBox(height: 14),
            _field(
              label: AppStrings.t(
                'Konfirmasi kata sandi baru',
                'Confirm new password',
              ),
              controller: _confirmC,
              visible: _showConfirm,
              onToggle: () => setState(() => _showConfirm = !_showConfirm),
              validator: _validateConfirm,
              action: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
            if (_serverError != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _p.isDark
                      ? _kDanger.withAlpha(32)
                      : const Color(0xFFFDECEA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: _kDanger,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _serverError!,
                        style: TextStyle(
                          fontFamily: _kSans,
                          fontSize: 13,
                          color: _kDanger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: _p.surfaceStrong,
                foregroundColor: _p.onPrimary,
                disabledBackgroundColor: _p.surfaceStrong.withAlpha(150),
                disabledForegroundColor: _p.onPrimary,
                elevation: 0,
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontFamily: _kSans,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: _loading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _p.onPrimary,
                      ),
                    )
                  : Text(
                      AppStrings.t('Simpan Kata Sandi', 'Save Password'),
                    ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _loading ? null : () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: _kBody,
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(
                  fontFamily: _kSans,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              child: Text(AppStrings.t('Batal', 'Cancel')),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────── Komponen ───────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 0, 12),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: _kSans,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.6,
          color: _kBody,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: _kDivider),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;

  const _SettingRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.showChevron = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          children: [
            Icon(icon, size: 26, color: _kBody),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: _kSans,
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: _kInk,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontFamily: _kSans,
                        fontSize: 14,
                        height: 1.4,
                        color: _kSub,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 10), trailing!],
            if (showChevron) ...[
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, size: 24, color: _kBody),
            ],
          ],
        ),
      ),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  final String label;

  const _LanguagePill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _kInset,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: _kSans,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          height: 1.2,
          color: _kInk,
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _Toggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: onChanged,
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? _p.onPrimary
            : (_p.isDark ? _p.ink : Colors.white),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? _p.surfaceStrong
            : _kSwitchOff,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final _ThemeOption option;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? _p.selectedTileBg : _kInset,
          borderRadius: BorderRadius.circular(12),
          border: selected ? Border.all(color: _p.ink, width: 1.2) : null,
        ),
        child: IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: option.previewBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _p.border, width: 0.6),
                ),
                child: Text(
                  'Aa',
                  style: TextStyle(
                    fontFamily: _kSerif,
                    fontSize: 15,
                    color: option.previewInk,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                option.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? _kInk : _kBody,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                selected ? AppStrings.t('Aktif', 'Active') : option.type,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 11,
                  color: _kSub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final double size;
  final String initial;
  final String? avatarUrl;

  const _Avatar({required this.size, this.initial = 'A', this.avatarUrl});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: _p.track,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontFamily: _kSerif,
          fontSize: size * 0.45,
          fontWeight: FontWeight.w500,
          color: _kBody,
        ),
      ),
    );

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipOval(
              child: avatarUrl != null && avatarUrl!.isNotEmpty
                  ? Image.network(
                      avatarUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => fallback,
                    )
                  : fallback,
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: _p.surfaceStrong,
                shape: BoxShape.circle,
                border: Border.all(color: _kCard, width: 2),
              ),
              child: Icon(
                Icons.check_rounded,
                size: 12,
                color: _p.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
