import 'package:flutter/material.dart';
import '../services/auth_services.dart';
import 'talemark_header.dart';

// ─────────────────────── Konstanta desain ───────────────────────
const _kBg = Color(0xFFFAFAF8);
const _kCard = Colors.white;
const _kInk = Color(0xFF111111);
const _kMuted = Color(0xFF8A8A86);
const _kBody = Color(0xFF4A4A48);
const _kTrack = Color(0xFFE9E9E6);
const _kInset = Color(0xFFF4F4F2);
const _kChip = Color(0xFFEFEFED);
const _kSerif = 'Newsreader';
const _kSans = 'Inter';

/// Hanya untuk preview layar ini secara terpisah.
void main() {
  runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: StatsScreen()),
  );
}

BoxDecoration _cardDecoration() => BoxDecoration(
  color: _kCard,
  borderRadius: BorderRadius.circular(16),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withAlpha(10),
      blurRadius: 12,
      offset: const Offset(0, 2),
    ),
  ],
);

// ─────────────────────── Filter periode ───────────────────────
List<String> get _filters => [
  'Minggu Ini',
  'Bulan Ini',
  'Tahun ${DateTime.now().year}',
  'Semua',
];

class _FavBook {
  final String title;
  final String author;
  final String? coverUrl;

  const _FavBook({
    required this.title,
    required this.author,
    this.coverUrl,
  });

  factory _FavBook.fromJson(Map<String, dynamic> json) {
    final rawCover = json['cover_url']?.toString().trim();
    return _FavBook(
      title: (json['title'] ?? '').toString(),
      author: (json['author'] ?? '').toString(),
      coverUrl: (rawCover == null || rawCover.isEmpty) ? null : rawCover,
    );
  }
}

class _Genre {
  final String name;
  final int percent;
  final int books;
  final Color color;

  const _Genre(this.name, this.percent, this.books, this.color);
}

const _genres = [
  _Genre('Sastra Klasik', 45, 15, Color(0xFF111111)),
  _Genre('Filsafat & Eksistensialisme', 30, 10, Color(0xFF5E5A52)),
  _Genre('Realisme Magis', 15, 5, Color(0xFF6E6E6B)),
  _Genre('Lainnya / Esai Kritik', 10, 4, Color(0xFFC4C6C4)),
];

// ─────────────────────── Model Statistik ───────────────────────
class ReadingStats {
  final int? userId;
  final String? userName;
  final String? userEmail;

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

  final String? monthlyLabel;
  final String? monthlyMonthName;
  final String? monthlyStartDate;
  final String? monthlyEndDate;
  final int? monthlyCompletedBooks;
  final int? monthlyTotalPagesRead;
  final num? monthlyAveragePagesPerDay;

  final int? allTimeCompletedBooks;
  final int? allTimeTotalPagesRead;
  final int? allTimeCurrentlyReadingBooks;

  // Field berikut belum tersedia pada response GET /api/reading-statistics
  final int? bookReviews;
  final int? targetBooks;
  final List<({String title, String author, String? coverUrl})>? favoriteBooks;
  final List<({String name, int percent, int books, Color color})>? genres;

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
    this.monthlyLabel,
    this.monthlyMonthName,
    this.monthlyStartDate,
    this.monthlyEndDate,
    this.monthlyCompletedBooks,
    this.monthlyTotalPagesRead,
    this.monthlyAveragePagesPerDay,
    this.allTimeCompletedBooks,
    this.allTimeTotalPagesRead,
    this.allTimeCurrentlyReadingBooks,
    this.bookReviews,
    this.targetBooks,
    this.favoriteBooks,
    this.genres,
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
      monthlyLabel: monthly['label']?.toString(),
      monthlyMonthName: monthly['month_name']?.toString(),
      monthlyStartDate: monthly['start_date']?.toString(),
      monthlyEndDate: monthly['end_date']?.toString(),
      monthlyCompletedBooks: (monthly['completed_books'] as num?)?.toInt(),
      monthlyTotalPagesRead: (monthly['total_pages_read'] as num?)?.toInt(),
      monthlyAveragePagesPerDay: monthly['average_pages_per_day'] as num?,
      allTimeCompletedBooks:
          (allTime['total_completed_books'] as num?)?.toInt(),
      allTimeTotalPagesRead: (allTime['total_pages_read'] as num?)?.toInt(),
      allTimeCurrentlyReadingBooks:
          (allTime['currently_reading_books'] as num?)?.toInt(),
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
          bookReviews: bookReviews,
          targetBooks: targetBooks,
        );
      case 1:
        return (
          completedBooks: monthlyCompletedBooks,
          totalPagesRead: monthlyTotalPagesRead,
          bookReviews: bookReviews,
          targetBooks: targetBooks,
        );
      case 3:
        return (
          completedBooks: allTimeCompletedBooks,
          totalPagesRead: allTimeTotalPagesRead,
          bookReviews: bookReviews,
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
    return Scaffold(
      backgroundColor: _kBg,
      bottomNavigationBar: widget.showBottomNav
          ? _BottomNav(currentIndex: 3, onTap: widget.onNavTap)
          : null,
      body: SafeArea(
        bottom: false,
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
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: _GenreCard(),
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
    final filters = _filters;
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
                  color: i == selected ? _kInk : _kChip,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  filters[i],
                  style: TextStyle(
                    fontFamily: _kSans,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: i == selected ? Colors.white : _kBody,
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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                size: 18,
                color: _kInk,
              ),
              const SizedBox(width: 2),
              Text(
                '$count DAYS STREAK',
                style: const TextStyle(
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
                        d.day,
                        style: const TextStyle(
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
                          color: d.active ? _kInk : _kInset,
                          borderRadius: BorderRadius.circular(5),
                          border: d.active ? null : Border.all(color: _kTrack),
                        ),
                        child: Text(
                          d.date,
                          style: TextStyle(
                            fontFamily: _kSans,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: d.active ? Colors.white : _kMuted,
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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              _MetricCard(
                label: 'BOOK REVIEW',
                icon: Icons.menu_book_outlined,
                minHeight: 112,
                child: Text(
                  reviewsText,
                  style: const TextStyle(
                    fontFamily: _kSerif,
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: _kInk,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _MetricCard(
                label: 'HALAMAN',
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
                        avgPagesText,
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
            label: 'BUKU TUNTAS',
            icon: Icons.auto_stories_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  completedText,
                  style: const TextStyle(
                    fontFamily: _kSerif,
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: _kInk,
                  ),
                ),
                const SizedBox(height: 14),
                _ProgressBar(value: progressValue),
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
                  style: const TextStyle(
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: SizedBox(
        height: 6,
        child: Stack(
          children: [
            Positioned.fill(child: Container(color: _kTrack)),
            FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0),
              child: Container(color: _kInk),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Favorite Books',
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
                  style: const TextStyle(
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
                  style: const TextStyle(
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
  const _GenreCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Judul kartu (dipindah ke atas) ──
          const Text(
            'Preferensi Bacaan',
            style: TextStyle(
              fontFamily: _kSerif,
              fontSize: 19,
              fontWeight: FontWeight.w500,
              color: _kInk,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'GENRE & TEMATIK',
            style: TextStyle(
              fontFamily: _kSans,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
              color: _kBody,
            ),
          ),
          const SizedBox(height: 14),

          // ── Garis persentase semua genre ──
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  for (final g in _genres)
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
          for (final g in _genres)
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
                          text: '${g.percent}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _kInk,
                          ),
                        ),
                        TextSpan(text: ' (${g.books} buku)'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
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

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.local_library_outlined, Icons.local_library_rounded, 'Library'),
    (Icons.explore_outlined, Icons.explore_rounded, 'Feed'),
    (Icons.bar_chart_rounded, Icons.bar_chart_rounded, 'Stats'),
    (Icons.account_circle_outlined, Icons.account_circle_rounded, 'Account'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _kBg,
        border: Border(
          top: BorderSide(color: Colors.black.withAlpha(10), width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              for (int i = 0; i < _items.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap?.call(i),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          i == currentIndex ? _items[i].$2 : _items[i].$1,
                          size: 22,
                          color: i == currentIndex ? _kInk : _kMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _items[i].$3,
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