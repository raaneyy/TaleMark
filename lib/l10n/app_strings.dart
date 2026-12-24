import 'package:flutter/widgets.dart';
import '../services/app_settings.dart';

/// Helper lokalisasi aplikasi TaleMark.
/// Menggunakan AppSettings.instance.isEnglish agar konsisten:
/// - Mode Bahasa Indonesia -> 100% Bahasa Indonesia
/// - Mode English          -> 100% English
class AppStrings {
  AppStrings._();

  static bool get en => AppSettings.instance.isEnglish;

  /// Mengembalikan teks Indonesia atau Inggris sesuai pengaturan aktif.
  static String t(String id, String english) => en ? english : id;

  /// Versi reaktif yang mendaftarkan dependensi `BuildContext`.
  static String tr(BuildContext context, String id, String english) =>
      AppSettings.of(context).isEnglish ? english : id;

  // ── Navigasi Bawah ──────────────────────────────────────────────
  static String get navHome => t('Beranda', 'Home');
  static String get navLibrary => t('Pustaka', 'Library');
  static String get navFeed => t('Linimasa', 'Feed');
  static String get navStats => t('Statistik', 'Stats');
  static String get navAccount => t('Akun', 'Account');

  // ── Genre & Kategori ────────────────────────────────────────────
  static String translateGenre(String raw) {
    final lower = raw.trim().toLowerCase();
    switch (lower) {
      case 'all':
      case 'semua':
        return t('Semua', 'All');
      case 'fiction':
      case 'fiksi':
        return t('Fiksi', 'Fiction');
      case 'philosophy':
      case 'filsafat':
        return t('Filsafat', 'Philosophy');
      case 'sci-fi':
      case 'science fiction':
      case 'fiksi ilmiah':
        return t('Fiksi Ilmiah', 'Sci-Fi');
      case 'more':
      case 'lainnya':
        return t('Lainnya', 'More');
      case 'self-improvement':
      case 'self development':
      case 'pengembangan diri':
        return t('Pengembangan Diri', 'Self-Improvement');
      case 'classics':
      case 'klasik':
        return t('Klasik', 'Classics');
      case 'history':
      case 'sejarah':
        return t('Sejarah', 'History');
      case 'poetry':
      case 'puisi':
        return t('Puisi', 'Poetry');
      case 'biography':
      case 'biografi':
        return t('Biografi', 'Biography');
      case 'psychology':
      case 'psikologi':
        return t('Psikologi', 'Psychology');
      case 'mystery':
      case 'misteri':
        return t('Misteri', 'Mystery');
      case 'romance':
      case 'romansa':
        return t('Romansa', 'Romance');
      case 'non-fiction':
      case 'nonfiction':
      case 'non-fiksi':
      case 'nonfiksi':
        return t('Non-Fiksi', 'Non-Fiction');
      case 'fantasy':
      case 'fantasi':
        return t('Fantasi', 'Fantasy');
      case 'literature':
      case 'sastra':
        return t('Sastra', 'Literature');
      default:
        return raw;
    }
  }

  // ── Status Baca ─────────────────────────────────────────────────
  static String translateReadStatus(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'want to read':
      case 'ingin dibaca':
        return t('Ingin Dibaca', 'Want to Read');
      case 'reading':
      case 'currently reading':
      case 'sedang dibaca':
        return t('Sedang Dibaca', 'Reading');
      case 'finished':
      case 'read':
      case 'selesai':
      case 'telah dibaca':
        return t('Selesai', 'Finished');
      default:
        return raw;
    }
  }
}
