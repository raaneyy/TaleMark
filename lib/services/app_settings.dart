import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Palet warna dinamis untuk 3 tema TaleMark:
/// 0 = Kertas Hangat (Warm Paper Light)
/// 1 = Gelap Lilin (Warm Sepia)
/// 2 = Malam Pekat (OLED Dark)
class AppPalette {
  final int index;
  final Brightness brightness;
  final Color bg;
  final Color card;
  final Color ink;
  final Color body;
  final Color muted;
  final Color sub;
  final Color inset;
  final Color track;
  final Color chip;
  final Color divider;
  final Color border;
  final Color switchOff;
  final Color danger;
  final Color warn;
  final Color ok;
  final Color accent;
  final Color accentBg;
  final Color selectedTileBg;
  final Color onPrimary;
  final Color surfaceStrong;
  final Color shadowColor;
  final Color navIndicator;

  const AppPalette({
    required this.index,
    required this.brightness,
    required this.bg,
    required this.card,
    required this.ink,
    required this.body,
    required this.muted,
    required this.sub,
    required this.inset,
    required this.track,
    required this.chip,
    required this.divider,
    required this.border,
    required this.switchOff,
    required this.danger,
    required this.warn,
    required this.ok,
    required this.accent,
    required this.accentBg,
    required this.selectedTileBg,
    required this.onPrimary,
    required this.surfaceStrong,
    required this.shadowColor,
    required this.navIndicator,
  });

  bool get isDark => brightness == Brightness.dark;
  
  static const AppPalette paper = AppPalette(
    index: 0,
    brightness: Brightness.light,
    bg: Color(0xFFF6F5F1),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF141413),
    body: Color(0xFF2D2D2A),
    muted: Color(0xFF8C8B87),
    sub: Color(0xFF6B6A66),
    inset: Color(0xFFF1F0EC),
    track: Color(0xFFE7E6E1),
    chip: Color(0xFFEDECE8),
    divider: Color(0xFFEAE9E4),
    border: Color(0xFFE2E0DA),
    switchOff: Color(0xFFE0DFDA),
    danger: Color(0xFFD93F35),
    warn: Color(0xFFD06A00),
    ok: Color(0xFF1C8E4C),
    accent: Color(0xFF22A06B),
    accentBg: Color(0xFFE3F5ED),
    selectedTileBg: Color(0xFFF7F7F4),
    onPrimary: Color(0xFFFFFFFF),
    surfaceStrong: Color(0xFF141413),
    shadowColor: Color(0x0D000000),
    navIndicator: Color(0xFFEBEAE4),
  );

  static const AppPalette sepia = AppPalette(
    index: 1,
    brightness: Brightness.light,
    bg: Color(0xFFF5EBD3),
    card: Color(0xFFFAF3E3),
    ink: Color(0xFF3E3320),
    body: Color(0xFF4A3F2A),
    muted: Color(0xFF87785C),
    sub: Color(0xFF6E6047),
    inset: Color(0xFFEDE0C4),
    track: Color(0xFFE2D3B3),
    chip: Color(0xFFE9DBBC),
    divider: Color(0xFFE3D5B6),
    border: Color(0xFFD9C9A5),
    switchOff: Color(0xFFD8C8A6),
    danger: Color(0xFFC93B30),
    warn: Color(0xFFC26200),
    ok: Color(0xFF1E7E46),
    accent: Color(0xFF2B8C62),
    accentBg: Color(0xFFDDEBD8),
    selectedTileBg: Color(0xFFF0E4C8),
    onPrimary: Color(0xFFFAF3E3),
    surfaceStrong: Color(0xFF4A3F2A),
    shadowColor: Color(0x123E3320),
    navIndicator: Color(0xFFE5D7B6),
  );

  static const AppPalette oled = AppPalette(
    index: 2,
    brightness: Brightness.dark,
    bg: Color(0xFF000000),
    card: Color(0xFF121212),
    ink: Color(0xFFF5F5F5),
    body: Color(0xFFD6D6D3),
    muted: Color(0xFF9A9A95),
    sub: Color(0xFFB3B3AE),
    inset: Color(0xFF1E1E1E),
    track: Color(0xFF2C2C2C),
    chip: Color(0xFF242424),
    divider: Color(0xFF242424),
    border: Color(0xFF2E2E2E),
    switchOff: Color(0xFF3A3A3A),
    danger: Color(0xFFFF6B61),
    warn: Color(0xFFFFA94D),
    ok: Color(0xFF4ADE80),
    accent: Color(0xFF34D399),
    accentBg: Color(0xFF133326),
    selectedTileBg: Color(0xFF1C1C1C),
    onPrimary: Color(0xFF000000),
    surfaceStrong: Color(0xFFFFFFFF),
    shadowColor: Color(0x00000000),
    navIndicator: Color(0xFF242424),
  );

  static AppPalette byIndex(int idx) {
    switch (idx) {
      case 1:
        return sepia;
      case 2:
        return oled;
      case 0:
      default:
        return paper;
    }
  }
}

/// Pengelola global Tema Tampilan & Bahasa yang tersimpan di SharedPreferences.
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  /// Mendaftarkan BuildContext agar widget (termasuk widget `const` di dalam
  /// `IndexedStack` maupun route lain) otomatis rebuild saat tema atau bahasa berubah.
  static AppSettings of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<AppSettingsScope>()
            ?.notifier ??
        instance;
  }

  static const _kThemeKey = 'talemark_theme_index';
  static const _kLangKey = 'talemark_language_code';

  int _themeIndex = 0;
  String _languageCode = 'id'; // 'id' | 'en'
  bool _notifOn = true;

  int get themeIndex => _themeIndex;
  String get languageCode => _languageCode;
  bool get isEnglish => _languageCode == 'en';
  bool get isIndonesian => _languageCode != 'en';
  bool get isDark => _themeIndex == 2;
  bool get notifOn => _notifOn;
  AppPalette get palette => AppPalette.byIndex(_themeIndex);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getInt(_kThemeKey) ?? 0;
    final savedLang = prefs.getString(_kLangKey) ?? 'id';
    _themeIndex = savedTheme.clamp(0, 2);
    _languageCode = savedLang == 'en' ? 'en' : 'id';
    notifyListeners();
  }

  Future<void> setThemeIndex(int index) async {
    final normalized = index.clamp(0, 2);
    if (_themeIndex == normalized) return;
    _themeIndex = normalized;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kThemeKey, normalized);
  }

  Future<void> toggleDarkMode(bool enabled) async {
    await setThemeIndex(enabled ? 2 : 0);
  }

  Future<void> setLanguageCode(String code) async {
    final normalized = code == 'en' ? 'en' : 'id';
    if (_languageCode == normalized) return;
    _languageCode = normalized;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLangKey, normalized);
  }

  void setNotifOn(bool value) {
    if (_notifOn == value) return;
    _notifOn = value;
    notifyListeners();
  }
}

/// InheritedNotifier agar setiap widget yang memanggil `AppSettings.of(context)`
/// / `AppTheme.of(context)` / `AppStrings.tr(context, ...)` selalu sinkron.
class AppSettingsScope extends InheritedNotifier<AppSettings> {
  const AppSettingsScope({
    super.key,
    required AppSettings notifier,
    required super.child,
  }) : super(notifier: notifier);
}
