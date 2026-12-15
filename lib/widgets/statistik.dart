<<<<<<< HEAD
import 'package:material_ui/material_ui.dart';

import '../services/auth_services.dart';
=======
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../l10n/app_strings.dart';
>>>>>>> front-end_calvin
import 'talemark_header.dart';

// ─────────────────────── Konstanta desain ───────────────────────
AppPalette get _p => AppSettings.instance.palette;
Color get _kBg => _p.bg;
Color get _kCard => _p.card;
Color get _kInk => _p.ink;
Color get _kMuted => _p.muted;
Color get _kBody => _p.body;
Color get _kTrack => _p.track;
Color get _kInset => _p.inset;
Color get _kChip => _p.chip;
const _kSerif = 'Newsreader';
const _kSans = 'Inter';

/// Hanya untuk preview layar ini secara terpisah.
void main() {
  runApp(
    AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (_, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.current,
        home: const StatsScreen(),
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

<<<<<<< HEAD
// ─────────────────────── Filter periode ───────────────────────
List<String> get _filters => [
  'Minggu Ini',
  'Bulan Ini',
  'Tahun ${DateTime.now().year}',
  'Semua',
];
=======
// ─────────────────────── Data (dummy) ───────────────────────
List<String> get _filters => [
      AppStrings.t('Minggu Ini', 'This Week'),
      AppStrings.t('Bulan Ini', 'This Month'),
      AppStrings.t('Tahun 2024', 'Year 2024'),
      AppStrings.t('Semua', 'All Time'),
    ];

List<(String, String)> get _streakDays => [
      (AppStrings.t('S', 'M'), '5'),
      (AppStrings.t('S', 'T'), '6'),
      (AppStrings.t('R', 'W'), '7'),
      (AppStrings.t('K', 'T'), '8'),
      (AppStrings.t('J', 'F'), '9'),
      (AppStrings.t('S', 'S'), '10'),
      (AppStrings.t('M', 'S'), '11'),
    ];
>>>>>>> front-end_calvin

class _FavBook {
  final String title;
  final String author;
  final String? coverUrl;

  const _FavBook({required this.title, required this.author, this.coverUrl});

  factory _FavBook.fromJson(Map<String, dynamic> json) {
    final rawCover = json['cover_url']?.toString().trim();
    return _FavBook(
      title: (json['title'] ?? '').toString(),
      author: (json['author'] ?? '').toString(),
      coverUrl: (rawCover == null || rawCover.isEmpty) ? null : rawCover,
    );
  }
}

// ─────────────────────── Model Statistik ───────────────────────
class ReadingStats {
  final int? userId;
  final String? userName;
  final String? userEmail;

<<<<<<< HEAD
  final int? currentStreak;
  final int? longestStreak;
  final String? lastReadDate;
  final List<
    ({String day, String dayName, String date, String fullDate, bool active})
  >
  streakDaysThisWeek;

  final String? weeklyLabel;
  final String? weeklyStartDate;
  final String? weeklyEndDate;
  final int? weeklyCompletedBooks;
  final int? weeklyTotalPagesRead;
  final num? weeklyAveragePagesPerDay;
  final int? weeklyBookReviews;

  final String? monthlyLabel;
  final String? monthlyMonthName;
  final String? monthlyStartDate;
  final String? monthlyEndDate;
  final int? monthlyCompletedBooks;
  final int? monthlyTotalPagesRead;
  final num? monthlyAveragePagesPerDay;
  final int? monthlyBookReviews;

  final String? yearlyLabel;
  final int? yearlyYear;
  final String? yearlyStartDate;
  final String? yearlyEndDate;
  final int? yearlyCompletedBooks;
  final int? yearlyTotalPagesRead;
  final num? yearlyAveragePagesPerDay;
  final int? yearlyBookReviews;

  final int? allTimeCompletedBooks;
  final int? allTimeTotalPagesRead;
  final int? allTimeCurrentlyReadingBooks;
  final int? allTimeBookReviews;

  final List<({String name, int books, int percent})> genrePreferences;

  // Field berikut belum tersedia pada response GET /api/reading-statistics
  final int? targetBooks;
  final List<({String title, String author, String? coverUrl})>? favoriteBooks;

  const ReadingStats({
    this.userId,
    this.userName,
    this.userEmail,
    this.currentStreak,
    this.longestStreak,
    this.lastReadDate,
    this.streakDaysThisWeek = const [],
    this.weeklyLabel,
    this.weeklyStartDate,
    this.weeklyEndDate,
    this.weeklyCompletedBooks,
    this.weeklyTotalPagesRead,
    this.weeklyAveragePagesPerDay,
    this.weeklyBookReviews,
    this.monthlyLabel,
    this.monthlyMonthName,
    this.monthlyStartDate,
    this.monthlyEndDate,
    this.monthlyCompletedBooks,
    this.monthlyTotalPagesRead,
    this.monthlyAveragePagesPerDay,
    this.monthlyBookReviews,
    this.yearlyLabel,
    this.yearlyYear,
    this.yearlyStartDate,
    this.yearlyEndDate,
    this.yearlyCompletedBooks,
    this.yearlyTotalPagesRead,
    this.yearlyAveragePagesPerDay,
    this.yearlyBookReviews,
    this.allTimeCompletedBooks,
    this.allTimeTotalPagesRead,
    this.allTimeCurrentlyReadingBooks,
    this.allTimeBookReviews,
    this.genrePreferences = const [],
    this.targetBooks,
    this.favoriteBooks,
  });

  factory ReadingStats.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final data = rawData is Map ? rawData : const <String, dynamic>{};

    final rawUser = data['user'];
    final user = rawUser is Map ? rawUser : const <String, dynamic>{};

    final rawStreak = data['streak'];
    final streak = rawStreak is Map ? rawStreak : const <String, dynamic>{};

    final rawWeekly = data['weekly'];
    final weekly = rawWeekly is Map ? rawWeekly : const <String, dynamic>{};

    final rawMonthly = data['monthly'];
    final monthly = rawMonthly is Map ? rawMonthly : const <String, dynamic>{};

    final rawYearly = data['yearly'];
    final yearly = rawYearly is Map ? rawYearly : const <String, dynamic>{};

    final rawAllTime = data['all_time'];
    final allTime = rawAllTime is Map ? rawAllTime : const <String, dynamic>{};

    final rawDays = streak['days_this_week'];
    final parsedDays =
        <
          ({
            String day,
            String dayName,
            String date,
            String fullDate,
            bool active,
          })
        >[];
    if (rawDays is List) {
      for (final item in rawDays) {
        if (item is Map) {
          final day = (item['day'] ?? '').toString();
          final dayName = (item['day_name'] ?? '').toString();
          final date = (item['date'] ?? '').toString();
          final fullDate = (item['full_date'] ?? '').toString();
          final active = item['active'] == true;
          parsedDays.add((
            day: day,
            dayName: dayName,
            date: date,
            fullDate: fullDate,
            active: active,
          ));
        }
      }
    }

    final rawGenres = data['genre_preferences'];
    final parsedGenres = <({String name, int books, int percent})>[];
    if (rawGenres is List) {
      for (final item in rawGenres) {
        if (item is Map) {
          final name = (item['name'] ?? '').toString().trim();
          if (name.isEmpty) continue;
          final books = (item['books'] as num?)?.toInt() ?? 0;
          final percent = (item['percent'] as num?)?.toInt() ?? 0;
          parsedGenres.add((name: name, books: books, percent: percent));
        }
      }
    }

    return ReadingStats(
      userId: (user['id'] as num?)?.toInt(),
      userName: user['name']?.toString(),
      userEmail: user['email']?.toString(),
      currentStreak: (streak['current_streak'] as num?)?.toInt(),
      longestStreak: (streak['longest_streak'] as num?)?.toInt(),
      lastReadDate: streak['last_read_date']?.toString(),
      streakDaysThisWeek: parsedDays,
      weeklyLabel: weekly['label']?.toString(),
      weeklyStartDate: weekly['start_date']?.toString(),
      weeklyEndDate: weekly['end_date']?.toString(),
      weeklyCompletedBooks: (weekly['completed_books'] as num?)?.toInt(),
      weeklyTotalPagesRead: (weekly['total_pages_read'] as num?)?.toInt(),
      weeklyAveragePagesPerDay: weekly['average_pages_per_day'] as num?,
      weeklyBookReviews: (weekly['book_reviews'] as num?)?.toInt(),
      monthlyLabel: monthly['label']?.toString(),
      monthlyMonthName: monthly['month_name']?.toString(),
      monthlyStartDate: monthly['start_date']?.toString(),
      monthlyEndDate: monthly['end_date']?.toString(),
      monthlyCompletedBooks: (monthly['completed_books'] as num?)?.toInt(),
      monthlyTotalPagesRead: (monthly['total_pages_read'] as num?)?.toInt(),
      monthlyAveragePagesPerDay: monthly['average_pages_per_day'] as num?,
      monthlyBookReviews: (monthly['book_reviews'] as num?)?.toInt(),
      yearlyLabel: yearly['label']?.toString(),
      yearlyYear: (yearly['year'] as num?)?.toInt(),
      yearlyStartDate: yearly['start_date']?.toString(),
      yearlyEndDate: yearly['end_date']?.toString(),
      yearlyCompletedBooks: (yearly['completed_books'] as num?)?.toInt(),
      yearlyTotalPagesRead: (yearly['total_pages_read'] as num?)?.toInt(),
      yearlyAveragePagesPerDay: yearly['average_pages_per_day'] as num?,
      yearlyBookReviews: (yearly['book_reviews'] as num?)?.toInt(),
      allTimeCompletedBooks: (allTime['total_completed_books'] as num?)
          ?.toInt(),
      allTimeTotalPagesRead: (allTime['total_pages_read'] as num?)?.toInt(),
      allTimeCurrentlyReadingBooks: (allTime['currently_reading_books'] as num?)
          ?.toInt(),
      allTimeBookReviews: (allTime['book_reviews'] as num?)?.toInt(),
      genrePreferences: parsedGenres,
    );
  }

  ({
    int? completedBooks,
    int? totalPagesRead,
    int? bookReviews,
    int? targetBooks,
  })
  periodForFilter(int filterIndex) {
    switch (filterIndex) {
      case 0:
        return (
          completedBooks: weeklyCompletedBooks,
          totalPagesRead: weeklyTotalPagesRead,
          bookReviews: weeklyBookReviews,
          targetBooks: targetBooks,
        );
      case 1:
        return (
          completedBooks: monthlyCompletedBooks,
          totalPagesRead: monthlyTotalPagesRead,
          bookReviews: monthlyBookReviews,
          targetBooks: targetBooks,
        );
      case 2:
        return (
          completedBooks: yearlyCompletedBooks,
          totalPagesRead: yearlyTotalPagesRead,
          bookReviews: yearlyBookReviews,
          targetBooks: targetBooks,
        );
      case 3:
        return (
          completedBooks: allTimeCompletedBooks,
          totalPagesRead: allTimeTotalPagesRead,
          bookReviews: allTimeBookReviews,
          targetBooks: targetBooks,
        );
      default:
        return (
          completedBooks: null,
          totalPagesRead: null,
          bookReviews: null,
          targetBooks: null,
        );
    }
  }
}

=======
class _Genre {
  final String nameId;
  final String nameEn;
  final int percent;
  final int books;
  final Color color;

  const _Genre(this.nameId, this.nameEn, this.percent, this.books, this.color);

  String get name => AppStrings.t(nameId, nameEn);
}

List<_Genre> get _genres => [
      _Genre(
        'Sastra Klasik',
        'Classic Literature',
        45,
        15,
        _p.isDark ? const Color(0xFFF5F5F5) : const Color(0xFF111111),
      ),
      _Genre(
        'Filsafat & Eksistensialisme',
        'Philosophy & Existentialism',
        30,
        10,
        _p.isDark ? const Color(0xFF9C988F) : const Color(0xFF5E5A52),
      ),
      _Genre(
        'Realisme Magis',
        'Magical Realism',
        15,
        5,
        _p.isDark ? const Color(0xFF70706C) : const Color(0xFF6E6E6B),
      ),
      _Genre(
        'Lainnya / Esai Kritik',
        'Others / Critical Essays',
        10,
        4,
        _p.isDark ? const Color(0xFF424442) : const Color(0xFFC4C6C4),
      ),
    ];

>>>>>>> front-end_calvin
// ─────────────────────── Stats Screen ───────────────────────
class StatsScreen extends StatefulWidget {
  /// Tampilkan bottom navigation bar bawaan layar ini.
  /// Set false kalau navigasi sudah ditangani di main.dart / shell lain.
  final bool showBottomNav;

  /// Dipanggil saat item bottom nav ditekan (0 Home … 4 Account).
  final ValueChanged<int>? onNavTap;

  const StatsScreen({super.key, this.showBottomNav = true, this.onNavTap});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int _filter = 0;
  ReadingStats? _stats;
  List<_FavBook> _favoriteBooks = const [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final statsFuture = AuthService.getReadingStatistics();
      final favsFuture = AuthService.getFavoriteBooks();
      final json = await statsFuture;
      final favsJson = await favsFuture;
      if (!mounted) return;
      setState(() {
        _stats = ReadingStats.fromJson(json);
        _favoriteBooks = favsJson.map(_FavBook.fromJson).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stats = null;
        _favoriteBooks = const [];
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Scaffold(
      backgroundColor: _kBg,
      bottomNavigationBar: widget.showBottomNav
          ? _BottomNav(currentIndex: 3, onTap: widget.onNavTap)
          : null,
      body: SafeArea(
        bottom: false,
<<<<<<< HEAD
        child: RefreshIndicator(
          color: _kInk,
          onRefresh: _loadStats,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              const TaleMarkHeader(),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Statistik Baca',
                  style: TextStyle(
                    fontFamily: _kSerif,
                    fontSize: 26,
                    fontWeight: FontWeight.w500,
                    color: _kInk,
                  ),
=======
        child: ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            const TaleMarkHeader(),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                AppStrings.t('Statistik Baca', 'Reading Stats'),
                style: TextStyle(
                  fontFamily: _kSerif,
                  fontSize: 26,
                  fontWeight: FontWeight.w500,
                  color: _kInk,
>>>>>>> front-end_calvin
                ),
              ),
              const SizedBox(height: 18),
              _FilterChips(
                selected: _filter,
                onChanged: (i) => setState(() => _filter = i),
              ),
              if (_isLoading) ...[
                const SizedBox(height: 14),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    color: _kInk,
                    backgroundColor: _kTrack,
                  ),
                ),
              ],
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _ErrorBanner(
                    message: _errorMessage!,
                    onRetry: _loadStats,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _StreakCard(
                  currentStreak: _stats?.currentStreak,
                  streakDays: _stats?.streakDaysThisWeek,
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _SummaryGrid(stats: _stats, filterIndex: _filter),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _FavoriteBooksCard(books: _favoriteBooks),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _GenreCard(
                  genrePreferences: _stats?.genrePreferences ?? const [],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _kInset,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kTrack),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, size: 18, color: _kBody),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontFamily: _kSans,
                fontSize: 12.5,
                color: _kBody,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: _kInk,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Coba Lagi',
              style: TextStyle(
                fontFamily: _kSans,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────── Brand ───────────────────────
/// Alias untuk kompatibilitas jika masih ada yang memanggil _Brand
typedef _Brand = TaleMarkHeader;

// ─────────────────────── Filter chips ───────────────────────
class _FilterChips extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const _FilterChips({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    final filters = _filters;
=======
    AppSettings.of(context);
>>>>>>> front-end_calvin
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (int i = 0; i < filters.length; i++) ...[
            GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: i == selected ? _p.surfaceStrong : _kChip,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  filters[i],
                  style: TextStyle(
                    fontFamily: _kSans,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: i == selected ? _p.onPrimary : _kBody,
                  ),
                ),
              ),
            ),
            if (i != filters.length - 1) const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────── Streak card ───────────────────────
class _StreakCard extends StatelessWidget {
  final int? currentStreak;
  final List<
    ({String day, String dayName, String date, String fullDate, bool active})
  >?
  streakDays;

  const _StreakCard({this.currentStreak, this.streakDays});

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    const dayInitials = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final activeDates = <String>{};
    if (streakDays != null) {
      for (final item in streakDays!) {
        if (item.active && item.fullDate.isNotEmpty) {
          activeDates.add(item.fullDate);
        }
      }
    }

    // 7 hari terakhir (6 hari lalu sampai hari ini), sama seperti backend
    final days = List.generate(7, (i) {
      final date = today.subtract(Duration(days: 6 - i));
      final fullDate =
          '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';
      return (
        day: dayInitials[date.weekday - 1],
        date: date.day.toString(),
        active: activeDates.contains(fullDate),
      );
    });

    final count = currentStreak ?? 0;

=======
    AppSettings.of(context);
>>>>>>> front-end_calvin
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
<<<<<<< HEAD
              const Icon(
                Icons.local_fire_department_rounded,
                size: 18,
                color: _kInk,
              ),
              const SizedBox(width: 2),
              Text(
                '$count DAYS STREAK',
                style: const TextStyle(
=======
              Icon(Icons.local_fire_department_rounded, size: 18, color: _kInk),
              const SizedBox(width: 2),
              Text(
                AppStrings.t(
                  '7 HARI BERUNTUN MINGGU INI',
                  '7 DAYS STREAK IN THIS WEEK',
                ),
                style: TextStyle(
>>>>>>> front-end_calvin
                  fontFamily: _kSans,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: _kInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final d in days)
                Expanded(
                  child: Column(
                    children: [
                      Text(
<<<<<<< HEAD
                        d.day,
                        style: const TextStyle(
=======
                        d.$1,
                        style: TextStyle(
>>>>>>> front-end_calvin
                          fontFamily: _kSans,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _kBody,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 26,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
<<<<<<< HEAD
                          color: d.active ? _kInk : _kInset,
=======
                          color: _p.surfaceStrong,
>>>>>>> front-end_calvin
                          borderRadius: BorderRadius.circular(5),
                          border: d.active ? null : Border.all(color: _kTrack),
                        ),
                        child: Text(
<<<<<<< HEAD
                          d.date,
=======
                          d.$2,
>>>>>>> front-end_calvin
                          style: TextStyle(
                            fontFamily: _kSans,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
<<<<<<< HEAD
                            color: d.active ? Colors.white : _kMuted,
=======
                            color: _p.onPrimary,
>>>>>>> front-end_calvin
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────── Summary grid ───────────────────────
String _formatThousands(int value) {
  final isNegative = value < 0;
  final str = value.abs().toString();
  final buf = StringBuffer();
  if (isNegative) buf.write('-');
  for (int i = 0; i < str.length; i++) {
    final remaining = str.length - i;
    if (i > 0 && remaining % 3 == 0) buf.write('.');
    buf.write(str[i]);
  }
  return buf.toString();
}

class _SummaryGrid extends StatelessWidget {
  final ReadingStats? stats;
  final int filterIndex;

  const _SummaryGrid({this.stats, this.filterIndex = 0});

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    final period = stats?.periodForFilter(filterIndex);
    final completedBooks = period?.completedBooks;
    final totalPagesRead = period?.totalPagesRead;
    final bookReviews = period?.bookReviews;
    final targetBooks = period?.targetBooks;

    final reviewsText = '${bookReviews ?? 0} Books';
    final pagesText = _formatThousands(totalPagesRead ?? 0);
    final String avgPagesText;
    if (totalPagesRead == null ||
        totalPagesRead == 0 ||
        completedBooks == null ||
        completedBooks == 0) {
      avgPagesText = '0 hal/buku';
    } else {
      avgPagesText = '~${(totalPagesRead / completedBooks).round()} hal/buku';
    }
    final completedText = '${completedBooks ?? 0} Buku';
    final progressValue =
        (completedBooks != null && targetBooks != null && targetBooks > 0)
        ? (completedBooks / targetBooks).clamp(0.0, 1.0)
        : 0.0;

=======
    AppSettings.of(context);
>>>>>>> front-end_calvin
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              _MetricCard(
                label: AppStrings.t('ULASAN BUKU', 'BOOK REVIEW'),
                icon: Icons.menu_book_outlined,
                minHeight: 112,
                child: Text(
<<<<<<< HEAD
                  reviewsText,
                  style: const TextStyle(
=======
                  AppStrings.t('10 Buku', '10 Books'),
                  style: TextStyle(
>>>>>>> front-end_calvin
                    fontFamily: _kSerif,
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: _kInk,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _MetricCard(
                label: AppStrings.t('HALAMAN', 'PAGES'),
                icon: Icons.menu_book_outlined,
                minHeight: 112,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      pagesText,
                      style: const TextStyle(
                        fontFamily: _kSerif,
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: _kInk,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
<<<<<<< HEAD
                        avgPagesText,
=======
                        AppStrings.t('~317 hal/buku', '~317 p/book'),
>>>>>>> front-end_calvin
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: _kSerif,
                          fontSize: 11,
                          color: _kBody,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MetricCard(
            label: AppStrings.t('BUKU TUNTAS', 'BOOKS FINISHED'),
            icon: Icons.auto_stories_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
<<<<<<< HEAD
                  completedText,
                  style: const TextStyle(
=======
                  AppStrings.t('20 Buku', '20 Books'),
                  style: TextStyle(
>>>>>>> front-end_calvin
                    fontFamily: _kSerif,
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: _kInk,
                  ),
                ),
                const SizedBox(height: 14),
<<<<<<< HEAD
                _ProgressBar(value: progressValue),
=======
                const _ProgressBar(value: 0.83),
>>>>>>> front-end_calvin
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Widget child;
  final double minHeight;

  const _MetricCard({
    required this.label,
    required this.icon,
    required this.child,
    this.minHeight = 0,
  });

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: _kSans,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.1,
                    color: _kBody,
                  ),
                ),
              ),
              Icon(icon, size: 18, color: _kBody),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double value; // 0..1

  const _ProgressBar({required this.value});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: SizedBox(
        height: 6,
        child: Stack(
          children: [
            Positioned.fill(child: Container(color: _kTrack)),
            FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0),
              child: Container(color: _p.surfaceStrong),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────── Favorite books ───────────────────────
class _FavoriteBooksCard extends StatelessWidget {
  final List<_FavBook> books;

  const _FavoriteBooksCard({required this.books});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              AppStrings.t('Buku Favorit', 'Favorite Books'),
              style: TextStyle(
                fontFamily: _kSerif,
                fontSize: 19,
                fontWeight: FontWeight.w500,
                color: _kInk,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (books.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
              decoration: BoxDecoration(
                color: _kInset,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Belum ada buku favorit',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 13.5,
                  color: _kMuted,
                ),
              ),
            )
          else
            for (int i = 0; i < books.length; i++) ...[
              _FavBookTile(book: books[i]),
              if (i != books.length - 1) const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}

class _FavBookTile extends StatelessWidget {
  final _FavBook book;

  const _FavBookTile({required this.book});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final placeholder = Container(color: const Color(0xFF4DB6C8));

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: _kInset,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              width: 34,
              height: 48,
              child: book.coverUrl == null
                  ? placeholder
                  : Image.network(
                      book.coverUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => placeholder,
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: _kSerif,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: _kInk,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: _kSans,
                    fontSize: 12.5,
                    color: _kMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

// Bagian Kartu Genre di Statistik
class _GenreCard extends StatelessWidget {
  static const _palette = [
    Color(0xFF111111),
    Color(0xFF5E5A52),
    Color(0xFF6E6E6B),
    Color(0xFFC4C6C4),
  ];

  final List<({String name, int books, int percent})> genrePreferences;

  const _GenreCard({required this.genrePreferences});

  Color _colorFor(int index, String name) {
    if (name.toLowerCase().startsWith('lainnya')) {
      return _palette.last;
    }
    return _palette[index % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    final hasPositivePercent = genrePreferences.any((g) => g.percent > 0);

=======
    AppSettings.of(context);
    final genres = _genres;
>>>>>>> front-end_calvin
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Judul kartu (dipindah ke atas) ──
<<<<<<< HEAD
          const Text(
            'Preferensi Bacaan',
=======
          Text(
            AppStrings.t('Preferensi Bacaan', 'Reading Preferences'),
>>>>>>> front-end_calvin
            style: TextStyle(
              fontFamily: _kSerif,
              fontSize: 19,
              fontWeight: FontWeight.w500,
              color: _kInk,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.t('GENRE & TEMATIK', 'GENRES & THEMES'),
            style: TextStyle(
              fontFamily: _kSans,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
              color: _kBody,
            ),
          ),
          const SizedBox(height: 14),
<<<<<<< HEAD
          if (genrePreferences.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
              decoration: BoxDecoration(
                color: _kInset,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Belum ada data genre. Tambahkan buku dengan genre ke library-mu.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 13.5,
                  color: _kMuted,
                ),
              ),
            )
          else ...[
            if (hasPositivePercent) ...[
              // ── Garis persentase semua genre ──
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: SizedBox(
                  height: 8,
                  child: Row(
                    children: [
                      for (int i = 0; i < genrePreferences.length; i++)
                        if (genrePreferences[i].percent > 0)
                          Expanded(
                            flex: genrePreferences[i].percent,
                            child: Container(
                              color: _colorFor(i, genrePreferences[i].name),
                            ),
                          ),
                    ],
=======

          // ── Garis persentase semua genre ──
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  for (final g in genres)
                    Expanded(
                      flex: g.percent,
                      child: Container(color: g.color),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // ── Daftar genre (sekarang di bawah judul) ──
          for (final g in genres)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: g.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      g.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: _kSans,
                        fontSize: 14,
                        color: _kInk,
                      ),
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontFamily: _kSans,
                        fontSize: 13.5,
                        color: _kBody,
                      ),
                      children: [
                        TextSpan(
                          text: '${g.percent}%',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _kInk,
                          ),
                        ),
                        TextSpan(
                          text: AppStrings.t(
                            ' (${g.books} buku)',
                            ' (${g.books} books)',
                          ),
                        ),
                      ],
                    ),
>>>>>>> front-end_calvin
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // ── Daftar genre (sekarang di bawah judul) ──
            for (int i = 0; i < genrePreferences.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _colorFor(i, genrePreferences[i].name),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        genrePreferences[i].name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: _kSans,
                          fontSize: 14,
                          color: _kInk,
                        ),
                      ),
                    ),
                    Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          fontFamily: _kSans,
                          fontSize: 13.5,
                          color: _kBody,
                        ),
                        children: [
                          TextSpan(
                            text: '${genrePreferences[i].percent}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: _kInk,
                            ),
                          ),
                          TextSpan(
                            text: ' (${genrePreferences[i].books} buku)',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────── Bottom Navigation ───────────────────────
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const _BottomNav({required this.currentIndex, this.onTap});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final items = [
      (Icons.home_outlined, Icons.home_rounded, AppStrings.navHome),
      (Icons.local_library_outlined, Icons.local_library_rounded, AppStrings.navLibrary),
      (Icons.explore_outlined, Icons.explore_rounded, AppStrings.navFeed),
      (Icons.bar_chart_rounded, Icons.bar_chart_rounded, AppStrings.navStats),
      (Icons.account_circle_outlined, Icons.account_circle_rounded, AppStrings.navAccount),
    ];

    return Container(
      decoration: BoxDecoration(
        color: _kBg,
        border: Border(
          top: BorderSide(color: _p.divider, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              for (int i = 0; i < items.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap?.call(i),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          i == currentIndex ? items[i].$2 : items[i].$1,
                          size: 22,
                          color: i == currentIndex ? _kInk : _kMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].$3,
                          style: TextStyle(
                            fontFamily: _kSans,
                            fontSize: 10,
                            fontWeight: i == currentIndex
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: i == currentIndex ? _kInk : _kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
