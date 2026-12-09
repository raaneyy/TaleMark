import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../l10n/app_strings.dart';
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

class _FavBook {
  final String title;
  final String author;
  final String days;
  final String? coverAsset;

  const _FavBook(this.title, this.author, this.days, {this.coverAsset});
}

const _favBooks = [
  _FavBook(
    'Hujan',
    'Tere Liye',
    '22 Days',
    coverAsset: 'assets/images/hujan.jpeg',
  ),
  _FavBook(
    'Aldebaran',
    'Tere Liye',
    '10 Days',
    coverAsset: 'assets/images/aldebaran.jpeg',
  ),
];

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
                ),
              ),
            ),
            const SizedBox(height: 18),
            _FilterChips(
              selected: _filter,
              onChanged: (i) => setState(() => _filter = i),
            ),
            const SizedBox(height: 22),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _StreakCard(),
            ),
            const SizedBox(height: 14),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _SummaryGrid(),
            ),
            const SizedBox(height: 22),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _FavoriteBooksCard(),
            ),
            const SizedBox(height: 22),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _GenreCard(),
            ),
          ],
        ),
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
    AppSettings.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (int i = 0; i < _filters.length; i++) ...[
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
                  _filters[i],
                  style: TextStyle(
                    fontFamily: _kSans,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: i == selected ? _p.onPrimary : _kBody,
                  ),
                ),
              ),
            ),
            if (i != _filters.length - 1) const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────── Streak card ───────────────────────
class _StreakCard extends StatelessWidget {
  const _StreakCard();

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_fire_department_rounded, size: 18, color: _kInk),
              const SizedBox(width: 2),
              Text(
                AppStrings.t(
                  '7 HARI BERUNTUN MINGGU INI',
                  '7 DAYS STREAK IN THIS WEEK',
                ),
                style: TextStyle(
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
              for (final d in _streakDays)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        d.$1,
                        style: TextStyle(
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
                          color: _p.surfaceStrong,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          d.$2,
                          style: TextStyle(
                            fontFamily: _kSans,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _p.onPrimary,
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
class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid();

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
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
                  AppStrings.t('10 Buku', '10 Books'),
                  style: TextStyle(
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
                      '9.840',
                      style: TextStyle(
                        fontFamily: _kSerif,
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: _kInk,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        AppStrings.t('~317 hal/buku', '~317 p/book'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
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
                  AppStrings.t('20 Buku', '20 Books'),
                  style: TextStyle(
                    fontFamily: _kSerif,
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: _kInk,
                  ),
                ),
                const SizedBox(height: 14),
                const _ProgressBar(value: 0.83),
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
  const _FavoriteBooksCard();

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
          for (int i = 0; i < _favBooks.length; i++) ...[
            _FavBookTile(book: _favBooks[i]),
            if (i != _favBooks.length - 1) const SizedBox(height: 14),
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
              child: book.coverAsset == null
                  ? placeholder
                  : Image.asset(
                      book.coverAsset!,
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
  const _GenreCard();

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final genres = _genres;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Judul kartu (dipindah ke atas) ──
          Text(
            AppStrings.t('Preferensi Bacaan', 'Reading Preferences'),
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
