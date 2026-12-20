import 'package:material_ui/material_ui.dart';

import 'scan_book_page.dart';
import 'timer_screen.dart';
import 'tambah_buku_screen.dart';
import 'library_screen.dart';
import 'feed.dart';
import 'widgets/statistik.dart';
import 'widgets/talemark_header.dart';
import 'account_screen.dart';
import 'widgets/recommendation_section.dart';
import 'services/book_service.dart';

void main() => runApp(const TaleMarkApp());

// ───────────────────────── Theme & Constants ─────────────────────────

const kBg = Color(0xFFF7F7F8);
const kCard = Colors.white;
const kInk = Color(0xFF111111);
const kMuted = Color(0xFF6B6B70);
const kChip = Color(0xFFEDEDF0);
const kSerif = 'Newsreader';

class TaleMarkApp extends StatelessWidget {
  const TaleMarkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaleMark',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kBg,
        colorScheme: ColorScheme.fromSeed(seedColor: kInk),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: kBg,
          indicatorColor: Colors.transparent,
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
      ),
      home: const HomeScreen(),
    );
  }
}

// ───────────────────────── Data Models ─────────────────────────

class Book {
  final int? idBuku;
  final String title, author, genre;
  final String? country;
  final String? year;
  final String? synopsis;
  final String? isbn;
  final double rating;
  final int? pages;
  final int? match;
  final String? note;
  final String? friends;
  final String? coverAsset;
  final String? coverUrl;

  const Book({
    this.idBuku,
    required this.title,
    required this.author,
    this.genre = '',
    this.country,
    this.year,
    this.synopsis,
    this.isbn,
    required this.rating,
    this.pages,
    this.match,
    this.note,
    this.friends,
    this.coverAsset,
    this.coverUrl,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    final rawRating = json['rating'] ?? json['average_rating'];
    final parsedRating = rawRating is num
        ? rawRating.toDouble()
        : double.tryParse(rawRating?.toString() ?? '0') ?? 0.0;

    final rawPage = json['page'];
    final parsedPage = rawPage is int
        ? rawPage
        : int.tryParse(rawPage?.toString() ?? '0') ?? 0;

    return Book(
      idBuku: json['id_buku'] is int
          ? json['id_buku'] as int
          : int.tryParse(json['id_buku']?.toString() ?? ''),
      title: (json['book_name'] ?? 'Tanpa Judul').toString(),
      author: (json['author'] ?? 'Penulis Tidak Diketahui').toString(),
      genre: (json['genre'] ?? '-').toString(),
      country: json['country']?.toString(),
      year: json['tahun']?.toString(),
      synopsis: json['synopsis']?.toString(),
      isbn: json['isbn']?.toString(),
      rating: parsedRating,
      pages: parsedPage,
      coverUrl: json['cover_url']?.toString(),
      note: '${json['country'] ?? '-'} · ${json['tahun'] ?? '-'}',
    );
  }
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
  final GlobalKey<LibraryScreenState> _libraryKey =
      GlobalKey<LibraryScreenState>();
  int _tab = 0;

  // ── state F009: Filter Buku (Genre, Negara, Tahun) & Pencarian ──
  List<String> _genres = ['All', 'Fiksi', 'Filsafat', 'Fantasi'];
  List<String> _countries = ['All'];
  List<String> _years = ['All'];

  String _selectedGenre = 'All';
  String _selectedCountry = 'All';
  String _selectedYear = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  List<Book> _apiBooks = [];
  List<Book> _trendingBooks = [];
  int _bookTotal = 0;
  bool _isLoadingBooks = true;
  String? _errorMessage;

  // ── state pop up tombol + ──
  bool _menuOpen = false;

  @override
  void initState() {
    super.initState();
    _loadFilterOptions();
    _fetchBooks();
    _fetchTrendingBooks();
  }

  Future<void> _fetchTrendingBooks() async {
    final res = await BookService.getTrendingBooks();
    if (!mounted) return;
    if (res['success'] == true) {
      final rawList = (res['data'] as List<dynamic>?) ?? [];
      final books = rawList
          .map((e) => Book.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      setState(() => _trendingBooks = books);
      _enrichBooksWithOpenLibrary(books, isTrending: true);
    }
  }

  Future<void> _enrichBooksWithOpenLibrary(
    List<Book> books, {
    required bool isTrending,
  }) async {
    final targets = books.take(20).toList();
    bool changed = false;
    final updated = List<Book>.of(books);

    await Future.wait(
      targets.asMap().entries.map((entry) async {
        final idx = entry.key;
        final book = entry.value;
        final needsRating = book.rating <= 0;
        final needsPages = book.pages == null || book.pages! <= 0;
        if (!needsRating && !needsPages) return;

        final meta = await BookService.fetchOpenLibraryMetadata(
          title: book.title,
          author: book.author,
          isbn: book.isbn,
        );
        if (meta == null) return;

        final newRating = (needsRating && meta.rating != null && meta.rating! > 0)
            ? meta.rating!
            : book.rating;
        final newPages =
            (needsPages && meta.totalPages != null && meta.totalPages! > 0)
                ? meta.totalPages
                : book.pages;

        if (newRating != book.rating || newPages != book.pages) {
          updated[idx] = Book(
            idBuku: book.idBuku,
            title: book.title,
            author: book.author,
            genre: book.genre,
            country: book.country,
            year: book.year,
            synopsis: book.synopsis,
            isbn: book.isbn,
            rating: newRating,
            pages: newPages,
            match: book.match,
            note: book.note,
            friends: book.friends,
            coverAsset: book.coverAsset,
            coverUrl: book.coverUrl,
          );
          changed = true;
        }
      }),
    );

    if (!changed || !mounted) return;
    if (isTrending && !identical(_trendingBooks, books)) return;
    if (!isTrending && !identical(_apiBooks, books)) return;
    setState(() {
      if (isTrending) {
        _trendingBooks = updated;
      } else {
        _apiBooks = updated;
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilter =>
      _selectedGenre != 'All' ||
      _selectedCountry != 'All' ||
      _selectedYear != 'All' ||
      _searchQuery.trim().isNotEmpty;

  int get _activeAdvancedFilterCount {
    int count = 0;
    if (_selectedGenre != 'All') count++;
    if (_selectedCountry != 'All') count++;
    if (_selectedYear != 'All') count++;
    return count;
  }

  Future<void> _loadFilterOptions() async {
    final res = await BookService.getFilterOptions();
    if (!mounted) return;
    if (res['success'] == true) {
      final fetchedGenres = List<String>.from(res['genres'] ?? []);
      final fetchedCountries = List<String>.from(res['countries'] ?? []);
      final fetchedYears = List<String>.from(res['years'] ?? []);

      setState(() {
        if (fetchedGenres.isNotEmpty) {
          _genres = ['All', ...fetchedGenres];
        }
        if (fetchedCountries.isNotEmpty) {
          _countries = ['All', ...fetchedCountries];
        }
        if (fetchedYears.isNotEmpty) {
          _years = ['All', ...fetchedYears];
        }
      });
    }
  }

  Future<void> _fetchBooks({String? search}) async {
    final query = search ?? _searchQuery;
    setState(() {
      _isLoadingBooks = true;
      _errorMessage = null;
    });

    final hasAdvancedFilter =
        _selectedGenre != 'All' ||
        _selectedCountry != 'All' ||
        _selectedYear != 'All';
    final res = query.trim().isNotEmpty && !hasAdvancedFilter
        ? await BookService.searchBooks(query)
        : await BookService.getBooks(
            genre: _selectedGenre,
            country: _selectedCountry,
            year: _selectedYear,
            search: query,
          );

    if (!mounted) return;

    if (res['success'] == true) {
      final rawList = List<Map<String, dynamic>>.from(
        res['data'] ?? [],
      );
      final total =
          int.tryParse(res['total']?.toString() ?? '') ?? rawList.length;
      final books = rawList.map((e) => Book.fromJson(e)).toList();
      setState(() {
        _apiBooks = books;
        _bookTotal = total;
        _isLoadingBooks = false;
      });
      _enrichBooksWithOpenLibrary(books, isTrending: false);
    } else {
      setState(() {
        _errorMessage = res['message']?.toString() ?? 'Gagal memuat buku.';
        _isLoadingBooks = false;
      });
    }
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _selectedGenre = 'All';
      _selectedCountry = 'All';
      _selectedYear = 'All';
      _searchQuery = '';
    });
    _fetchBooks();
  }

  void _showAdvancedFilterSheet() {
    String tempGenre = _selectedGenre;
    String tempCountry = _selectedCountry;
    String tempYear = _selectedYear;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: kChip,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Katalog Buku',
                          style: TextStyle(
                            fontFamily: kSerif,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              tempGenre = 'All';
                              tempCountry = 'All';
                              tempYear = 'All';
                            });
                          },
                          child: const Text(
                            'Reset',
                            style: TextStyle(
                              color: kMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 1. Filter Genre
                    const Text(
                      'GENRE',
                      style: TextStyle(
                        color: kMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _genres.map((g) {
                        final active = tempGenre == g;
                        return ChoiceChip(
                          label: Text(g),
                          selected: active,
                          showCheckmark: false,
                          selectedColor: kInk,
                          backgroundColor: kChip,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : kInk,
                          ),
                          onSelected: (_) => setModalState(() => tempGenre = g),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    // 2. Filter Negara
                    const Text(
                      'NEGARA ASAL',
                      style: TextStyle(
                        color: kMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _countries.map((c) {
                        final active = tempCountry == c;
                        return ChoiceChip(
                          label: Text(c),
                          selected: active,
                          showCheckmark: false,
                          selectedColor: kInk,
                          backgroundColor: kChip,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : kInk,
                          ),
                          onSelected: (_) =>
                              setModalState(() => tempCountry = c),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    // 3. Filter Tahun Terbit
                    const Text(
                      'TAHUN TERBIT',
                      style: TextStyle(
                        color: kMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _years.map((y) {
                        final active = tempYear == y;
                        return ChoiceChip(
                          label: Text(y),
                          selected: active,
                          showCheckmark: false,
                          selectedColor: kInk,
                          backgroundColor: kChip,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : kInk,
                          ),
                          onSelected: (_) => setModalState(() => tempYear = y),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Tombol Terapkan Filter
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: FilledButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          setState(() {
                            _selectedGenre = tempGenre;
                            _selectedCountry = tempCountry;
                            _selectedYear = tempYear;
                          });
                          _fetchBooks();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: kInk,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Terapkan Filter',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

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
          content: Text('Buku "${result.title}" berhasil dipindai & disimpan!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _onAddBook() async {
    _closeMenu();
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TambahBukuScreen()),
    );
    if (added == true) {
      _libraryKey.currentState?.refresh();
    }
  }

  Future<void> _addBookToLibrary(Book book) async {
    final genres = book.genre
        .split(RegExp(r'[,·]'))
        .map((g) => g.trim())
        .where((g) => g.isNotEmpty)
        .toList();

    int? totalPages = book.pages;
    double rating = book.rating;
    if (totalPages == null || totalPages <= 0 || rating <= 0) {
      final meta = await BookService.fetchOpenLibraryMetadata(
        title: book.title,
        author: book.author,
        isbn: book.isbn,
      );
      if ((totalPages == null || totalPages <= 0) && meta?.totalPages != null) {
        totalPages = meta!.totalPages;
      }
      if (rating <= 0 && meta?.rating != null) {
        rating = meta!.rating!;
      }
    }

    final res = await BookService.addBookToLibrary(
      title: book.title,
      author: book.author,
      isbn: book.isbn,
      publicationYear: int.tryParse(book.year ?? ''),
      totalPages: totalPages,
      genres: genres,
      status: 'Akan Dibaca (TBR)',
      rating: rating,
      description: book.synopsis,
      coverUrl: book.coverUrl,
    );

    if (!mounted) return;
    if (res['success'] == true) {
      _libraryKey.currentState?.refresh();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('"${book.title}" ditambahkan ke Library'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${res['message'] ?? 'Gagal menambahkan buku.'}'),
            backgroundColor: Colors.red.shade800,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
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
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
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
            color: kInk,
            elevation: 6,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _menuItem(Icons.book, 'Add Book', _onAddBook),
                  _menuItem(Icons.schedule, 'Set Timer', _onSetTimer),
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
    final displayCatalog = _trendingBooks.isNotEmpty
        ? _trendingBooks
        : (_apiBooks.isNotEmpty ? _apiBooks : trending);
  
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          // Tab 0: Home
          Stack(
            children: [
              SafeArea(
                bottom: false,
                child: RefreshIndicator(
                  onRefresh: () async {
                    await _loadFilterOptions();
                    await _fetchBooks();
                    await _fetchTrendingBooks();
                  },
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 90),
                    children: [
                      const TaleMarkHeader(),
                      _SearchBar(
                        controller: _searchController,
                        onScan: _openScanner,
                        onSubmitted: (_) {
                          final query = _searchController.text.trim();
                          setState(() => _searchQuery = query);
                          _fetchBooks(search: query);
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildChips(),
                      const SizedBox(height: 14),
                      // Jika pengguna sedang memakai filter / pencarian, tampilkan hasil saringan di atas
                      if (_hasActiveFilter) ...[
                        _buildActiveFilterBanner(),
                        const SizedBox(height: 10),
                        _buildCatalogSection(
                          title: 'Hasil Pencarian ($_bookTotal buku)',
                          books: _apiBooks,
                          isFiltered: true,
                        ),
                      ] else ...[
                        _ScanCard(onTap: _openScanner),
                        const SizedBox(height: 20),
                        const _SectionTitle(
                          eyebrow: 'SELECTED EDITION',
                          title: 'Recommendation',
                        ),
                        const SizedBox(height: 10),
                        const RecommendationSection(),
                        const SizedBox(height: 22),
                        _buildCatalogSection(
                          title: 'Catalog & Trending',
                          books: displayCatalog,
                          isFiltered: false,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_menuOpen)
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _closeMenu,
                    child: const SizedBox.expand(),
                  ),
                ),
              Positioned(
                right: 16,
                bottom: 16 + 50 + 8,
                child: _buildFabMenu(),
              ),
            ],
          ),
          // Tab 1–4
          // Tab 1–4: halaman lain (bottom nav bawaannya dimatikan)
          LibraryScreen(key: _libraryKey, showBottomNav: false),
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
                backgroundColor: kInk,
                foregroundColor: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: AnimatedRotation(
                  turns: _menuOpen ? 0.125 : 0,
                  duration: const Duration(milliseconds: 160),
                  child: const Icon(Icons.add, size: 24),
                ),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        height: 62,
        onDestinationSelected: (i) {
          setState(() {
            _tab = i;
            _menuOpen = false;
          });
          if (i == 1) {
            _libraryKey.currentState?.refresh();
          }
        },
        backgroundColor: kBg,
        indicatorColor: kChip,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, size: 22),
            selectedIcon: Icon(Icons.home, size: 22),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined, size: 22),
            selectedIcon: Icon(Icons.menu_book, size: 22),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined, size: 22),
            selectedIcon: Icon(Icons.explore, size: 22),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined, size: 22),
            selectedIcon: Icon(Icons.bar_chart, size: 22),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_circle_outlined, size: 22),
            selectedIcon: Icon(Icons.account_circle, size: 22),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  Widget _buildActiveFilterBanner() {
    final activeLabels = <String>[];
    if (_selectedGenre != 'All') activeLabels.add('Genre: $_selectedGenre');
    if (_selectedCountry != 'All') activeLabels.add('Negara: $_selectedCountry');
    if (_selectedYear != 'All') activeLabels.add('Tahun: $_selectedYear');
    if (_searchQuery.trim().isNotEmpty) {
      activeLabels.add('Cari: "${_searchQuery.trim()}"');
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.filter_alt_outlined, size: 16, color: kInk),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                activeLabels.join('  •  '),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: kInk,
                ),
              ),
            ),
            GestureDetector(
              onTap: _resetFilters,
              child: const Text(
                'Reset',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.redAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCatalogSection({
    required String title,
    required List<Book> books,
    required bool isFiltered,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: kSerif,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (_isLoadingBooks)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off, color: kMuted, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(fontSize: 12, color: kMuted),
                    ),
                  ),
                  TextButton(
                    onPressed: _fetchBooks,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          )
        else if (!_isLoadingBooks && books.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Icon(Icons.menu_book_outlined, size: 36, color: kMuted),
                  const SizedBox(height: 8),
                  const Text(
                    'Tidak ada buku yang cocok dengan filter ini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: kSerif,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Coba ubah kombinasi genre, negara, atau tahun terbit.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: kMuted),
                  ),
                  if (isFiltered) ...[
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _resetFilters,
                      child: const Text('Tampilkan Semua Buku'),
                    ),
                  ],
                ],
              ),
            ),
          )
        else
          for (final b in books)
            _TrendingTile(
              book: b,
              onAddToLibrary: () => _addBookToLibrary(b),
            ),
      ],
    );
  }

  Widget _buildChips() {
    final quickGenres = _genres.take(4).toList();
    final hasExtraFilter =
        _selectedCountry != 'All' ||
        _selectedYear != 'All' ||
        !quickGenres.contains(_selectedGenre);

    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final genre in quickGenres)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(genre),
                selected: genre == 'All'
                    ? !_hasActiveFilter
                    : _selectedGenre == genre,
                onSelected: (_) {
                  if (genre == 'All') {
                    _resetFilters();
                  } else {
                    setState(() => _selectedGenre = genre);
                    _fetchBooks();
                  }
                },
                showCheckmark: false,
                selectedColor: kInk,
                backgroundColor: kChip,
                side: BorderSide.none,
                shape: const StadiumBorder(),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: (genre == 'All'
                          ? !_hasActiveFilter
                          : _selectedGenre == genre)
                      ? Colors.white
                      : kInk,
                ),
              ),
            ),
          ActionChip(
            avatar: Icon(
              Icons.tune,
              size: 14,
              color: hasExtraFilter ? Colors.white : kMuted,
            ),
            label: Text(
              _activeAdvancedFilterCount > 0
                  ? 'More ($_activeAdvancedFilterCount)'
                  : 'More',
              style: TextStyle(
                color: hasExtraFilter ? Colors.white : kMuted,
                fontSize: 12,
                fontWeight: hasExtraFilter ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            onPressed: _showAdvancedFilterSheet,
            backgroundColor: hasExtraFilter ? kInk : kChip,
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

typedef _Header = TaleMarkHeader;

void _showHomeNotifications(BuildContext context) =>
    showTaleMarkNotifications(context);

class _SearchBar extends StatelessWidget {
  final VoidCallback? onScan;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;
  const _SearchBar({this.onScan, this.onSubmitted, this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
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
            const Icon(Icons.search, color: kMuted, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                style: const TextStyle(fontSize: 13),
                textInputAction: TextInputAction.search,
                onSubmitted: onSubmitted,
                decoration: const InputDecoration(
                  hintText: 'Search books, authors, ISBN, genres…',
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
              decoration: const BoxDecoration(
                color: kChip,
                borderRadius: BorderRadius.horizontal(
                  right: Radius.circular(10),
                ),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: 'Scan Barcode',
                onPressed:
                    onScan ??
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ScanBookPage()),
                    ),
                icon: const Icon(Icons.qr_code_scanner, size: 20),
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
                          const Text(
                            'INSTANT SHELF SCAN',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Scan any book spine or barcode to log in seconds.',
                        style: TextStyle(
                          fontFamily: kSerif,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Autofills publication date, page count, and editions.',
                        style: TextStyle(color: kMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: kChip,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: const TextStyle(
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
          Icon(i <= rating.round() ? Icons.star : Icons.star_border, size: 15),
        const SizedBox(width: 4),
        Text(
          rating.toString(),
          style: const TextStyle(color: kMuted, fontSize: 13),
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
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: kChip,
        borderRadius: BorderRadius.circular(6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(Icons.menu_book_outlined, color: kMuted, size: 22),
    );
  }
}

class _CoverImage extends StatelessWidget {
  final String? asset;
  final String? imageUrl;
  final double width, height;

  const _CoverImage({
    this.asset,
    this.imageUrl,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          imageUrl!,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              _CoverPlaceholder(width: width, height: height),
        ),
      );
    }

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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                  const Text(
                    'FIKSI ILMIAH, DISTOPIA, ROMANCE',
                    style: TextStyle(
                      color: kMuted,
                      fontSize: 10,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Hujan',
                    style: TextStyle(
                      fontFamily: kSerif,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Text(
                    'Tere Liye · 2016',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  const _Stars(4.4),
                  const SizedBox(height: 6),
                  const Text(
                    'Novel Hujan mengisahkan Lail yang berjuang mengatasi trauma masa lalu dan kerinduan.',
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
                            label: const Text(
                              '+Library',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: kInk,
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
                        decoration: const BoxDecoration(
                          color: kChip,
                          borderRadius: BorderRadius.horizontal(
                            right: Radius.circular(8),
                          ),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {},
                          icon: const Icon(Icons.visibility_outlined, size: 18),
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
                  _CoverImage(
                    asset: book.coverAsset,
                    imageUrl: book.coverUrl,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      elevation: 1.5,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {},
                        child: const Padding(
                          padding: EdgeInsets.all(5),
                          child: Icon(Icons.add, size: 16),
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
                        color: kInk,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${book.match}% match',
                        style: const TextStyle(
                          color: Colors.white,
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
            style: const TextStyle(
              fontFamily: kSerif,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            book.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: kMuted, fontSize: 11),
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              const Icon(Icons.star_border, size: 14),
              const SizedBox(width: 3),
              Text('${book.rating}', style: const TextStyle(fontSize: 12)),
              const Spacer(),
              Text(
                '${book.pages}p',
                style: const TextStyle(color: kMuted, fontSize: 11),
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
  final VoidCallback? onAddToLibrary;
  const _TrendingTile({required this.book, this.onAddToLibrary});

  @override
  Widget build(BuildContext context) {
    final detail = book.pages != null && book.pages! > 0
        ? '${book.pages} pages'
        : book.year ?? '-';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CoverImage(
              asset: book.coverAsset,
              imageUrl: book.coverUrl,
              width: 70,
              height: 105,
            ),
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
                            book.genre.toUpperCase(),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: kMuted,
                              fontSize: 10,
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          book.rating > 0
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 14,
                          color: book.rating > 0 ? Colors.amber : kMuted,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          book.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: kSerif,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${book.author} · $detail',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: kMuted, fontSize: 11),
                    ),
                    if (book.synopsis != null && book.synopsis!.trim().isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        book.synopsis!.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: kMuted,
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            book.friends ?? book.note ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: kMuted,
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 30,
                          child: FilledButton.tonalIcon(
                            onPressed: onAddToLibrary,
                            icon: const Icon(
                              Icons.bookmark_add_outlined,
                              size: 14,
                            ),
                            label: const Text(
                              'Add',
                              style: TextStyle(fontSize: 11),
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
}
