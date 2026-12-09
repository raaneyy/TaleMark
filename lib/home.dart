import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'l10n/app_strings.dart';
import 'scan_book_page.dart';
import 'timer_screen.dart';
import 'tambah_buku_screen.dart';
import 'library_screen.dart';
import 'feed.dart';
import 'widgets/statistik.dart';
import 'widgets/talemark_header.dart';
import 'widgets/add_quote_dialog.dart';
import 'account_screen.dart';

void main() => runApp(const TaleMarkApp());

// ───────────────────────── Theme & Constants ─────────────────────────

AppPalette get _p => AppSettings.instance.palette;
Color get kBg => _p.bg;
Color get kCard => _p.card;
Color get kInk => _p.ink;
Color get kMuted => _p.muted;
Color get kChip => _p.chip;
const kSerif = 'Newsreader';

class TaleMarkApp extends StatelessWidget {
  const TaleMarkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (_, _) => MaterialApp(
        title: 'TaleMark',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.current,
        home: const HomeScreen(),
      ),
    );
  }
}

// ───────────────────────── Data Models ─────────────────────────

class Book {
  final String title, author, genre;
  final double rating;
  final int? pages;
  final int? match;
  final String? note;
  final String? friends;
  final String? coverAsset;

  const Book({
    required this.title,
    required this.author,
    this.genre = '',
    required this.rating,
    this.pages,
    this.match,
    this.note,
    this.friends,
    this.coverAsset,
  });
}

const kaftaPicks = [
  Book(
    title: 'Hujan',
    author: 'Tere Liye',
    rating: 4.3,
    pages: 228,
    match: 98,
    coverAsset: 'assets/images/hujan.jpeg',
  ),
  Book(
    title: 'Hujan',
    author: 'Tere Liye',
    rating: 4.5,
    pages: 123,
    match: 94,
    coverAsset: 'assets/images/hujan.jpeg',
  ),
  Book(
    title: 'Hujan',
    author: 'Tere Liye',
    rating: 4.2,
    pages: 352,
    match: 91,
    coverAsset: 'assets/images/hujan.jpeg',
  ),
];

const trending = [
  Book(
    title: "Bumi Manusia",
    author: 'Pramoedya Ananta Toer',
    genre: 'HISTORICAL FICTION',
    rating: 4.6,
    pages: 505,
    friends: 'Trending this week',
    coverAsset: 'assets/images/bumi_manusia.jpg',
  ),
  Book(
    title: 'A brief history of time',
    author: 'Stephen Hawking',
    genre: 'SCIENCE',
    rating: 4.7,
    pages: 256,
    note: 'Trending this week',
    coverAsset: 'assets/images/brief_history_of_time.jpg',
  ),
  Book(
    title: 'Sapiens: A Brief History of Humankind',
    author: 'Yuval Noah Harari',
    genre: 'HISTORY',
    rating: 4.5,
    pages: 498,
    note: 'Trending this week',
    coverAsset: 'assets/images/sapiens.jpg',
  ),
];

// ───────────────────────── Home Screen ─────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  int _chip = 0;
  final _chips = const ['All', 'Fiction', 'Philosophy', 'Sci-Fi'];

  // ── state pop up tombol + ──
  bool _menuOpen = false;

  void _toggleMenu() => setState(() => _menuOpen = !_menuOpen);
  void _closeMenu() => setState(() => _menuOpen = false);

  Future<void> _openScanner() async {
    _closeMenu();
    final result = await Navigator.push<ScannedBook>(
      context,
      MaterialPageRoute(builder: (_) => const ScanBookPage()),
    );
    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.t(
              'Buku "${result.title}" berhasil dipindai & disimpan!',
              'Book "${result.title}" scanned & saved!',
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _onAddBook() {
    _closeMenu();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TambahBukuScreen()),
    );
  }

  void _onSetTimer() {
    _closeMenu();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TimerScreen()),
    );
  }

  void _onAddQuote() {
    _closeMenu();
    showAddQuoteDialog(context);
  }

  Widget _menuItem(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: _p.onPrimary, size: 20),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: _p.onPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFabMenu() {
    return IgnorePointer(
      ignoring: !_menuOpen,
      child: AnimatedScale(
        scale: _menuOpen ? 1 : 0.6,
        alignment: Alignment.bottomRight,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: _menuOpen ? 1 : 0,
          duration: const Duration(milliseconds: 160),
          child: Material(
            color: _p.surfaceStrong,
            elevation: 6,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _menuItem(
                    Icons.book,
                    AppStrings.t('Tambah Buku', 'Add Book'),
                    _onAddBook,
                  ),
                  _menuItem(
                    Icons.schedule,
                    AppStrings.t('Atur Timer', 'Set Timer'),
                    _onSetTimer,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Scaffold(
      backgroundColor: kBg,
      body: IndexedStack(
        index: _tab,
        children: [
          // Tab 0: Home
          Stack(
            children: [
              SafeArea(
                bottom: false,
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 90),
                  children: [
                    const TaleMarkHeader(),
                    _SearchBar(onScan: _openScanner),
                    const SizedBox(height: 10),
                    _buildChips(),
                    const SizedBox(height: 14),
                    _ScanCard(onTap: _openScanner),
                    const SizedBox(height: 20),
                    _SectionTitle(
                      eyebrow: AppStrings.t('EDISI PILIHAN', 'SELECTED EDITION'),
                      title: AppStrings.t('Rekomendasi', 'Recommendation'),
                    ),
                    const SizedBox(height: 10),
                    const _FeaturedCard(),
                    const SizedBox(height: 22),
                    const SizedBox(height: 10),
                    _buildAffinityList(),
                    const SizedBox(height: 22),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        AppStrings.t('Sedang Tren', 'Trending Now'),
                        style: TextStyle(
                          fontFamily: kSerif,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: kInk,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final b in trending) _TrendingTile(book: b),
                  ],
                ),
              ),
              // area transparan: tap di luar menu untuk menutup
              if (_menuOpen)
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _closeMenu,
                    child: const SizedBox.expand(),
                  ),
                ),
              // menu pop up di atas tombol + (FAB 50 + margin 16 + jarak 8)
              Positioned(
                right: 16,
                bottom: 16 + 50 + 8,
                child: _buildFabMenu(),
              ),
            ],
          ),
          // Tab 1–4: halaman lain (bottom nav bawaannya dimatikan)
          const LibraryScreen(showBottomNav: false),
          const FeedPage(),
          const StatsScreen(showBottomNav: false),
          const AccountScreen(showBottomNav: false),
        ],
      ),
      floatingActionButton: _tab == 0
          ? SizedBox(
              width: 50,
              height: 50,
              child: FloatingActionButton(
                onPressed: _toggleMenu,
                backgroundColor: _p.surfaceStrong,
                foregroundColor: _p.onPrimary,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: AnimatedRotation(
                  turns: _menuOpen ? 0.125 : 0, // + berputar jadi ×
                  duration: const Duration(milliseconds: 160),
                  child: const Icon(Icons.add, size: 24),
                ),
              ),
            )
          : null, // tombol + hanya muncul di tab Home
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: kBg,
          indicatorColor: _p.navIndicator,
          iconTheme: WidgetStateProperty.resolveWith(
            (s) => IconThemeData(
              color: s.contains(WidgetState.selected) ? kInk : kMuted,
            ),
          ),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (s) => TextStyle(
              fontSize: 11,
              fontWeight: s.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: s.contains(WidgetState.selected) ? kInk : kMuted,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          height: 62,
          onDestinationSelected: (i) {
            setState(() {
              _tab = i;
              _menuOpen = false; // tutup menu + kalau masih terbuka
            });
          },
          backgroundColor: kBg,
          indicatorColor: _p.navIndicator,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined, size: 22),
              selectedIcon: const Icon(Icons.home, size: 22),
              label: AppStrings.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined, size: 22),
              selectedIcon: const Icon(Icons.menu_book, size: 22),
              label: AppStrings.navLibrary,
            ),
            NavigationDestination(
              icon: const Icon(Icons.explore_outlined, size: 22),
              selectedIcon: const Icon(Icons.explore, size: 22),
              label: AppStrings.navFeed,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart_outlined, size: 22),
              selectedIcon: const Icon(Icons.bar_chart, size: 22),
              label: AppStrings.navStats,
            ),
            NavigationDestination(
              icon: const Icon(Icons.account_circle_outlined, size: 22),
              selectedIcon: const Icon(Icons.account_circle, size: 22),
              label: AppStrings.navAccount,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChips() {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (int i = 0; i < _chips.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(AppStrings.translateGenre(_chips[i])),
                selected: _chip == i,
                onSelected: (_) => setState(() => _chip = i),
                showCheckmark: false,
                selectedColor: _p.surfaceStrong,
                backgroundColor: kChip,
                side: BorderSide.none,
                shape: const StadiumBorder(),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _chip == i ? _p.onPrimary : kInk,
                ),
              ),
            ),
          ActionChip(
            avatar: Icon(Icons.tune, size: 14, color: kMuted),
            label: Text(
              AppStrings.t('Lainnya', 'More'),
              style: TextStyle(color: kMuted, fontSize: 12),
            ),
            onPressed: () {},
            backgroundColor: kChip,
            side: BorderSide.none,
            shape: const StadiumBorder(),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
            labelPadding: const EdgeInsets.symmetric(horizontal: 2),
          ),
        ],
      ),
    );
  }

  Widget _buildAffinityList() {
    return SizedBox(
      height: 245,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: kaftaPicks.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (_, i) => _AffinityCard(book: kaftaPicks[i]),
      ),
    );
  }
}

// ───────────────────────── Header & Search ─────────────────────────

/// Alias untuk kompatibilitas jika ada yang memanggil _Header
typedef _Header = TaleMarkHeader;

void _showHomeNotifications(BuildContext context) =>
    showTaleMarkNotifications(context);

class _SearchBar extends StatelessWidget {
  final VoidCallback? onScan;
  const _SearchBar({this.onScan});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(10),
          border: _p.isDark ? Border.all(color: _p.border, width: 0.8) : null,
          boxShadow: _p.isDark
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 10),
            Icon(Icons.search, color: kMuted, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                style: TextStyle(fontSize: 13, color: kInk),
                decoration: InputDecoration(
                  hintText: AppStrings.t(
                    'Cari buku, penulis, ISBN, genre…',
                    'Search books, authors, ISBN, genres…',
                  ),
                  hintStyle: TextStyle(color: kMuted, fontSize: 13),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: kChip,
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(10),
                ),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: AppStrings.t('Pindai Barcode', 'Scan Barcode'),
                onPressed:
                    onScan ??
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ScanBookPage()),
                    ),
                icon: Icon(Icons.qr_code_scanner, size: 20, color: kInk),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Scan Card ─────────────────────────

class _ScanCard extends StatelessWidget {
  final VoidCallback? onTap;
  const _ScanCard({this.onTap});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: kCard,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap:
              onTap ??
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScanBookPage()),
              ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.photo_camera_outlined,
                            size: 18,
                            color: kInk,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            AppStrings.t(
                              'PINDAI RAK INSTAN',
                              'INSTANT SHELF SCAN',
                            ),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              fontSize: 11,
                              color: kInk,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.t(
                          'Pindai punggung buku atau barcode dalam hitungan detik.',
                          'Scan any book spine or barcode to log in seconds.',
                        ),
                        style: TextStyle(
                          fontFamily: kSerif,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                          color: kInk,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppStrings.t(
                          'Otomatis mengisi tanggal terbit, jumlah halaman, dan edisi.',
                          'Autofills publication date, page count, and editions.',
                        ),
                        style: TextStyle(color: kMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: kChip,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.qr_code_scanner,
                    size: 20,
                    color: kInk,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Section Title ─────────────────────────

class _SectionTitle extends StatelessWidget {
  final String eyebrow, title;
  final bool small;
  const _SectionTitle({required this.eyebrow, required this.title})
    : small = false;

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: TextStyle(
              color: kMuted,
              letterSpacing: 1.0,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontFamily: kSerif,
              fontSize: small ? 18 : 22,
              fontWeight: FontWeight.w600,
              color: kInk,
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Shared Widgets ─────────────────────────

class _Stars extends StatelessWidget {
  final double rating;
  const _Stars(this.rating);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 1; i <= 5; i++)
          Icon(
            i <= rating.round() ? Icons.star : Icons.star_border,
            size: 15,
            color: kInk,
          ),
        const SizedBox(width: 4),
        Text(
          rating.toString(),
          style: TextStyle(color: kMuted, fontSize: 13),
        ),
      ],
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  final double? width, height;
  const _CoverPlaceholder({this.width, this.height});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
    );
  }
}

class _CoverImage extends StatelessWidget {
  final String? asset;
  final double width, height;

  const _CoverImage({
    required this.asset,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (asset == null) {
      return _CoverPlaceholder(width: width, height: height);
    }

    return Image.asset(
      asset!,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) =>
          _CoverPlaceholder(width: width, height: height),
    );
  }
}

// ───────────────────────── Featured Card ─────────────────────────

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard();

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(12),
          border: _p.isDark ? Border.all(color: _p.border, width: 0.8) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover
            Stack(
              children: [
                Container(
                  width: 95,
                  height: 140,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    image: const DecorationImage(
                      image: AssetImage('assets/images/hujan.jpeg'),
                      fit: BoxFit.cover,
                    ),
                    borderRadius: BorderRadius.circular(6),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF4FB4D8), Color(0xFFBEE6F2)],
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x22000000),
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.t(
                      'FIKSI ILMIAH, DISTOPIA, ROMANSA',
                      'SCI-FI, DYSTOPIA, ROMANCE',
                    ),
                    style: TextStyle(
                      color: kMuted,
                      fontSize: 10,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Hujan',
                    style: TextStyle(
                      fontFamily: kSerif,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: kInk,
                    ),
                  ),
                  Text(
                    'Tere Liye · 2016',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  const _Stars(4.4),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.t(
                      'Novel Hujan mengisahkan Lail yang berjuang mengatasi trauma masa lalu dan kerinduan.',
                      'The novel Hujan follows Lail as she overcomes past trauma and deep longing.',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: kMuted,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 36,
                          child: FilledButton.icon(
                            onPressed: () {},
                            icon: const Icon(
                              Icons.bookmark_add_outlined,
                              size: 16,
                            ),
                            label: Text(
                              AppStrings.t('+Pustaka', '+Library'),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: _p.surfaceStrong,
                              foregroundColor: _p.onPrimary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.horizontal(
                                  left: Radius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        height: 36,
                        width: 38,
                        decoration: BoxDecoration(
                          color: kChip,
                          borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(8),
                          ),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {},
                          icon: Icon(
                            Icons.visibility_outlined,
                            size: 18,
                            color: kInk,
                          ),
                        ),
                      ),
                    ],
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

// ───────────────────────── Affinity Card ─────────────────────────

class _AffinityCard extends StatelessWidget {
  final Book book;
  const _AffinityCard({required this.book});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return SizedBox(
      width: 140,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 165,
              width: double.infinity,
              color: kCard,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (book.coverAsset != null)
                    _CoverImage(
                      asset: book.coverAsset,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Material(
                      color: kCard,
                      shape: const CircleBorder(),
                      elevation: 1.5,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {},
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Icon(Icons.add, size: 16, color: kInk),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 6,
                    bottom: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _p.surfaceStrong,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        AppStrings.t(
                          '${book.match}% cocok',
                          '${book.match}% match',
                        ),
                        style: TextStyle(
                          color: _p.onPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            book.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: kSerif,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: kInk,
            ),
          ),
          Text(
            book.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: kMuted, fontSize: 11),
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Icon(Icons.star_border, size: 14, color: kInk),
              const SizedBox(width: 3),
              Text(
                '${book.rating}',
                style: TextStyle(fontSize: 12, color: kInk),
              ),
              const Spacer(),
              Text(
                AppStrings.t('${book.pages} hal', '${book.pages}p'),
                style: TextStyle(color: kMuted, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Trending Tile ─────────────────────────

class _TrendingTile extends StatelessWidget {
  final Book book;
  const _TrendingTile({required this.book});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(12),
          border: _p.isDark ? Border.all(color: _p.border, width: 0.8) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CoverImage(asset: book.coverAsset, width: 70, height: 105),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 105,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _translateGenreUpper(book.genre),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: kMuted,
                              fontSize: 10,
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(Icons.star_border, size: 14, color: kInk),
                        const SizedBox(width: 2),
                        Text(
                          '${book.rating}',
                          style: TextStyle(fontSize: 11, color: kInk),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: kSerif,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.t(
                        '${book.author} · ${book.pages} hal',
                        '${book.author} · ${book.pages} pages',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: kMuted, fontSize: 11),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _translateTrendNote(book.friends ?? book.note ?? ''),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: kMuted,
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 30,
                          child: FilledButton.tonalIcon(
                            onPressed: () {},
                            icon: const Icon(
                              Icons.bookmark_add_outlined,
                              size: 14,
                            ),
                            label: Text(
                              AppStrings.t('Tambah', 'Add'),
                              style: const TextStyle(fontSize: 11),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: kChip,
                              foregroundColor: kInk,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              visualDensity: VisualDensity.compact,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ],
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

  static String _translateGenreUpper(String g) {
    switch (g.toUpperCase()) {
      case 'HISTORICAL FICTION':
        return AppStrings.t('FIKSI SEJARAH', 'HISTORICAL FICTION');
      case 'SCIENCE':
        return AppStrings.t('SAINS', 'SCIENCE');
      case 'HISTORY':
        return AppStrings.t('SEJARAH', 'HISTORY');
      default:
        return AppStrings.translateGenre(g).toUpperCase();
    }
  }

  static String _translateTrendNote(String note) {
    if (note == 'Trending this week') {
      return AppStrings.t('Sedang tren minggu ini', 'Trending this week');
    }
    return note;
  }
}
