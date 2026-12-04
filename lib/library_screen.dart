import 'package:flutter/material.dart';

import 'book_detail_screen.dart';
import 'services/book_service.dart';

// ─────────────────────── Konstanta desain ───────────────────────
const _kBg = Color(0xFFFAFAF8);
const _kCard = Colors.white;
const _kInk = Color(0xFF111111);
const _kMuted = Color(0xFF8A8A86);
const _kTrack = Color(0xFFF1F1EF); // latar tab & chip tidak aktif
const _kSerif = 'Newsreader';
const _kSans = 'Inter';

/// Hanya untuk preview layar ini secara terpisah.
/// Aplikasi sebenarnya tetap dijalankan dari main.dart.
void main() {
  runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: LibraryScreen()),
  );
}

// ─────────────────────── Helper Aset Lokal & Warna Sampul ───────────────────────
String? _resolveLocalCoverAsset(String title) {
  final key = title.trim().toLowerCase();
  if (key.contains('hujan')) return 'assets/images/hujan.jpeg';
  if (key.contains('aldebaran')) return 'assets/images/aldebaran.jpeg';
  if (key.contains('bumi manusia')) return 'assets/images/bumi_manusia.jpg';
  if (key.contains('brief history of time')) {
    return 'assets/images/brief_history_of_time.jpg';
  }
  if (key.contains('sapiens')) return 'assets/images/sapiens.jpg';
  return null;
}

(Color, Color) _resolveCoverGradient(String title) {
  const palettes = [
    (Color(0xFF2C3E50), Color(0xFF1A252F)),
    (Color(0xFF4A3B32), Color(0xFF261E19)),
    (Color(0xFF2E4A3E), Color(0xFF172620)),
    (Color(0xFF3D354B), Color(0xFF1F1B26)),
    (Color(0xFF5A3E36), Color(0xFF2E1F1B)),
    (Color(0xFF2B4450), Color(0xFF152329)),
  ];
  final idx = title.codeUnits.fold<int>(0, (sum, c) => sum + c) % palettes.length;
  return palettes[idx];
}

// ─────────────────────── Book Model ───────────────────────
class BookModel {
  final int? idBuku;
  final String title;
  final String author;
  final String genre;
  final Color coverTopColor;
  final Color coverBottomColor;
  final double progress; // 0.0 – 1.0
  final int totalPages;
  final int currentPage;
  final double rating;
  final String description;
  final bool isFavorite;
  final bool isArchivePick;

  /// Path gambar cover (opsional). Kalau null / gagal dimuat,
  /// cover otomatis memakai gradient dari dua warna di atas.
  final String? coverAsset;
  final String? coverUrl;

  /// Info tambahan untuk halaman detail (semua opsional).
  final String? subGenres;
  final int? year;
  final String? format;
  final int? readers;
  final List<BookQuote> quotes;

  const BookModel({
    this.idBuku,
    required this.title,
    required this.author,
    required this.genre,
    required this.coverTopColor,
    required this.coverBottomColor,
    required this.progress,
    required this.totalPages,
    required this.currentPage,
    required this.rating,
    required this.description,
    this.isFavorite = false,
    this.isArchivePick = false,
    this.coverAsset,
    this.coverUrl,
    this.subGenres,
    this.year,
    this.format,
    this.readers,
    this.quotes = const [],
  });

  BookModel copyWith({bool? isFavorite}) {
    return BookModel(
      idBuku: idBuku,
      title: title,
      author: author,
      genre: genre,
      coverTopColor: coverTopColor,
      coverBottomColor: coverBottomColor,
      progress: progress,
      totalPages: totalPages,
      currentPage: currentPage,
      rating: rating,
      description: description,
      isFavorite: isFavorite ?? this.isFavorite,
      isArchivePick: isArchivePick,
      coverAsset: coverAsset,
      coverUrl: coverUrl,
      subGenres: subGenres,
      year: year,
      format: format,
      readers: readers,
      quotes: quotes,
    );
  }

  factory BookModel.fromApiJson(
    JsonMap json, {
    bool isFavorite = false,
  }) {
    final title = (json['book_name'] ?? 'Tanpa Judul').toString();
    final colors = _resolveCoverGradient(title);

    final rawRating = json['rating'];
    final parsedRating = rawRating is num
        ? rawRating.toDouble()
        : double.tryParse(rawRating?.toString() ?? '0') ?? 0.0;

    final rawPage = json['page'];
    final parsedPage = rawPage is int
        ? rawPage
        : int.tryParse(rawPage?.toString() ?? '0') ?? 0;

    final parsedYear = int.tryParse(json['tahun']?.toString() ?? '');

    return BookModel(
      idBuku: json['id_buku'] is int
          ? json['id_buku'] as int
          : int.tryParse(json['id_buku']?.toString() ?? ''),
      title: title,
      author: (json['author'] ?? 'Penulis Tidak Diketahui').toString(),
      genre: (json['genre'] ?? '-').toString(),
      coverTopColor: colors.$1,
      coverBottomColor: colors.$2,
      progress: 0.0,
      totalPages: parsedPage,
      currentPage: 0,
      rating: parsedRating,
      description: (json['synopsis'] ?? '').toString(),
      isFavorite: isFavorite,
      coverAsset: _resolveLocalCoverAsset(title),
      coverUrl: json['cover_url']?.toString(),
      year: parsedYear,
    );
  }
}

/// Kutipan / marginalia yang disimpan pembaca.
class BookQuote {
  final String label; // contoh: 'ENDING'
  final String text;

  const BookQuote({required this.label, required this.text});
}

const _hujanQuotes = [
  BookQuote(
    label: 'ENDING',
    text:
        'Bukan seberapa lama umat manusia bisa bertahan hidup sebagai ukuran kebahagiaan, tapi seberapa besar kemampuan mereka memeluk erat-erat semua hal menyakitkan yang mereka alami.',
  ),
  BookQuote(
    label: 'CONTOH',
    text: 'Contoh kutipan kedua. Ganti dengan kutipan favoritmu.',
  ),
  BookQuote(
    label: 'CONTOH',
    text: 'Contoh kutipan ketiga. Tekan "New Quote" untuk menambah sendiri.',
  ),
];

// ─────────────────────── Dummy data (Cadangan jika offline) ───────────────────────
final List<BookModel> _allBooks = [
  const BookModel(
    title: 'Hujan',
    author: 'Tere Liye',
    genre: 'History',
    coverTopColor: Color(0xFF4FB4D8),
    coverBottomColor: Color(0xFFBEE6F2),
    coverAsset: 'assets/images/hujan.jpeg',
    progress: 0.24,
    totalPages: 320,
    currentPage: 77,
    rating: 5.0,
    description:
        'Novel tentang persahabatan, harapan, dan kenangan masa lalu yang tak bisa dilupakan.',
    isFavorite: true,
    isArchivePick: true,
    subGenres: 'Fiksi Ilmiah, Distopia, Romance',
    year: 2016,
    format: 'Novella',
    readers: 1240,
    quotes: _hujanQuotes,
  ),
  const BookModel(
    title: 'Aldebaran',
    author: 'Tere Liye',
    genre: 'Essays',
    coverTopColor: Color(0xFF3F8F78),
    coverBottomColor: Color(0xFF16402F),
    coverAsset: 'assets/images/aldebaran.jpeg',
    progress: 0.0,
    totalPages: 400,
    currentPage: 0,
    rating: 4.9,
    description: 'Petualangan epik di negeri yang penuh misteri dan sihir.',
    isFavorite: true,
  ),
  const BookModel(
    title: 'Bumi Manusia',
    author: 'Pramoedya Ananta Toer',
    genre: 'Historical Fiction',
    coverTopColor: Color(0xFFBFAE8F),
    coverBottomColor: Color(0xFF7A5C3B),
    coverAsset: 'assets/images/bumi_manusia.jpg',
    progress: 0.5,
    totalPages: 500,
    currentPage: 250,
    rating: 4.8,
    description:
        'Kisah tentang perjuangan dan cinta di masa kolonial Belanda.',
    isFavorite: false,
  ),
  const BookModel(
    title: 'A Brief History of Time',
    author: 'Stephen Hawking',
    genre: 'Science',
    coverTopColor: Color(0xFF1E1E1E),
    coverBottomColor: Color(0xFF4B4B4B),
    coverAsset: 'assets/images/brief_history_of_time.jpg',
    progress: 0.75,
    totalPages: 256,
    currentPage: 192,
    rating: 4.7,
    description:
        'Penjelasan tentang alam semesta, waktu, dan teori relativitas dengan cara yang mudah dipahami.',
    isFavorite: true,
  ),
  const BookModel(
    title: 'Sapiens: A Brief History of Humankind',
    author: 'Yuval Noah Harari',
    genre: 'History',
    coverTopColor: Color(0xFF8B4513),
    coverBottomColor: Color(0xFFA0522D),
    coverAsset: 'assets/images/sapiens.jpg',
    progress: 0.0,
    totalPages: 400,
    currentPage: 0,
    rating: 4.6,
    description:
        'Perjalanan menarik melalui sejarah umat manusia dari zaman prasejarah hingga kini.',
    isFavorite: false,
  ),
];

// ─────────────────────── Library Screen ───────────────────────
class LibraryScreen extends StatefulWidget {
  final bool showBottomNav;
  final ValueChanged<int>? onNavTap;

  const LibraryScreen({super.key, this.showBottomNav = true, this.onNavTap});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  int _tabIndex = 0;
  int _sortIndex = 0;

  List<BookModel> _books = List<BookModel>.of(_allBooks);
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadLibraryAndFavorites();
  }

  Future<void> _loadLibraryAndFavorites() async {
    setState(() => _isLoading = true);

    final booksRes = await BookService.getBooks();
    final favRes = await BookService.getFavorites();

    if (!mounted) return;

    final favIds = Set<int>.from(
      (favRes['favorite_ids'] as List<int>?) ?? <int>[],
    );

    if (booksRes['success'] == true) {
      final rawBooks = List<JsonMap>.from(
        booksRes['data'] ?? <JsonMap>[],
      );
      if (rawBooks.isNotEmpty) {
        setState(() {
          _books = rawBooks.map((item) {
            final id = item['id_buku'] is int
                ? item['id_buku'] as int
                : int.tryParse(item['id_buku']?.toString() ?? '');
            return BookModel.fromApiJson(
              item,
              isFavorite: id != null && favIds.contains(id),
            );
          }).toList();
          _isLoading = false;
        });
        return;
      }
    }

    setState(() => _isLoading = false);
  }

  Future<void> _handleToggleFavorite(BookModel book) async {
    if (book.idBuku == null) {
      setState(() {
        _books = _books
            .map(
              (b) => b.title == book.title
                  ? b.copyWith(isFavorite: !b.isFavorite)
                  : b,
            )
            .toList();
      });
      return;
    }

    final res = await BookService.toggleFavorite(book.idBuku!);
    if (!mounted) return;

    if (res['success'] == true) {
      final newState = res['is_favorite'] == true;
      setState(() {
        _books = _books
            .map(
              (b) => b.idBuku == book.idBuku
                  ? b.copyWith(isFavorite: newState)
                  : b,
            )
            .toList();
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              res['message']?.toString() ?? 'Status favorit diperbarui.',
            ),
          ),
        );
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              res['message']?.toString() ?? 'Gagal memperbarui favorit.',
            ),
          ),
        );
    }
  }

  void _openBookDetail(BookModel book) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            BookDetailScreen(
              book: book,
              onFavoriteChanged: (newFav) {
                if (!mounted) return;
                setState(() {
                  _books = _books.map((b) {
                    if (book.idBuku != null && b.idBuku == book.idBuku) {
                      return b.copyWith(isFavorite: newFav);
                    }
                    if (book.idBuku == null && b.title == book.title) {
                      return b.copyWith(isFavorite: newFav);
                    }
                    return b;
                  }).toList();
                });
              },
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 280),
      ),
    );
  }

  List<BookModel> get _gridBooks {
    final list = _books.toList();
    if (_sortIndex == 1) {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  List<BookModel> get _favoriteBooks =>
      _books.where((b) => b.isFavorite).toList();

  @override
  Widget build(BuildContext context) {
    final gridBooks = _gridBooks;

    return Scaffold(
      backgroundColor: _kBg,
      bottomNavigationBar: widget.showBottomNav
          ? _BottomNav(currentIndex: 1, onTap: widget.onNavTap)
          : null,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _loadLibraryAndFavorites,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildTabs()),
              SliverToBoxAdapter(child: _buildFavoritesSection()),
              SliverToBoxAdapter(child: _buildSortChips()),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 24,
                    mainAxisExtent: 340,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _BookGridCard(
                      book: gridBooks[index],
                      onTap: () => _openBookDetail(gridBooks[index]),
                      onToggleFavorite: () =>
                          _handleToggleFavorite(gridBooks[index]),
                    ),
                    childCount: gridBooks.length,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header: logo, judul, "My Library", tombol search ──
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 36),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Library',
                      style: TextStyle(
                        fontFamily: _kSerif,
                        fontSize: 32,
                        fontWeight: FontWeight.w500,
                        color: _kInk,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(right: 12, bottom: 8),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _kTrack,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.search_rounded, size: 20, color: _kInk),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ── Tab segmented: Currently Reading / Read / Want to Read ──
  Widget _buildTabs() {
    const tabs = [('Currently Reading', 2), ('Read', 28), ('Want to Read', 12)];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: _kTrack.withAlpha(180),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            for (int i = 0; i < tabs.length; i++)
              Expanded(
                child: _SegmentTab(
                  label: tabs[i].$1,
                  count: tabs[i].$2,
                  isSelected: _tabIndex == i,
                  onTap: () => setState(() => _tabIndex = i),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── Favorite Books (F010) ──
  Widget _buildFavoritesSection() {
    final favorites = _favoriteBooks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 26, 20, 14),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome_outlined, size: 18, color: _kInk),
              const SizedBox(width: 8),
              Text(
                'Favorite Books (${favorites.length})',
                style: const TextStyle(
                  fontFamily: _kSerif,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: _kInk,
                ),
              ),
            ],
          ),
        ),
        if (favorites.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _kCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Belum ada buku favorit. Ketuk ikon bintang pada buku di bawah atau di halaman detail buku untuk menambahkannya.',
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 12.5,
                  color: _kMuted,
                  height: 1.4,
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 295,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: favorites.length,
              separatorBuilder: (_, _) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final fav = favorites[index];
                return SizedBox(
                  width: 155,
                  child: _FavoriteCard(
                    book: fav,
                    onTap: () => _openBookDetail(fav),
                    onToggleFavorite: () => _handleToggleFavorite(fav),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  // ── Chip urutan ──
  Widget _buildSortChips() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Row(
        children: [
          _SortChip(
            label: 'Recently Added',
            icon: Icons.history_rounded,
            isSelected: _sortIndex == 0,
            onTap: () => setState(() => _sortIndex = 0),
          ),
          const SizedBox(width: 8),
          _SortChip(
            label: 'Highest Rated',
            icon: Icons.auto_awesome_outlined,
            isSelected: _sortIndex == 1,
            onTap: () => setState(() => _sortIndex = 1),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────── Segment Tab ───────────────────────
class _SegmentTab extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withAlpha(12),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: _kInk,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$count',
                style: const TextStyle(
                  fontFamily: _kSans,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _kMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────── Sort Chip ───────────────────────
class _SortChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _SortChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? _kCard : _kTrack,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withAlpha(14),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: _kInk),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontFamily: _kSans,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _kInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────── Cover buku (Aset Lokal / Network Valid / Tipografi) ───────────────────────
class BookCoverWidget extends StatelessWidget {
  final BookModel book;
  final double radius;
  final double titleSize;
  final bool compact; // true = cover cadangan hanya berisi judul

  const BookCoverWidget({
    super.key,
    required this.book,
    this.radius = 12,
    this.titleSize = 18,
    this.compact = false,
  });

  // Cover cadangan: kotak berwarna berisi judul (dan genre + penulis)
  Widget _buildFallback() {
    // Mode ringkas (dipakai di halaman detail): hanya judul di tengah
    if (compact) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [book.coverTopColor, book.coverBottomColor],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              book.title,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: _kSerif,
                color: Colors.white,
                fontSize: titleSize,
                fontWeight: FontWeight.w600,
                height: 1.15,
              ),
            ),
          ),
        ),
      );
    }

    // Mode biasa (dipakai di Library): genre, judul, dan penulis
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [book.coverTopColor, book.coverBottomColor],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(30),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                book.genre.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: _kSans,
                  color: Colors.white70,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            Text(
              book.title,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: _kSerif,
                color: Colors.white,
                fontSize: titleSize,
                fontWeight: FontWeight.w600,
                height: 1.15,
              ),
            ),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: _kSans,
                color: Colors.white70,
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Coba cover dari internet; kalau gagal atau belum selesai, pakai cadangan
  Widget _buildNetworkOrFallback() {
    final url = book.coverUrl;
    if (url == null || url.isEmpty) return _buildFallback();

    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        return progress == null ? child : _buildFallback();
      },
      errorBuilder: (_, _, _) => _buildFallback(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final asset = book.coverAsset;

    // Urutan: 1) gambar lokal di folder assets, 2) gambar internet, 3) cadangan
    final Widget content = (asset != null && asset.isNotEmpty)
        ? Image.asset(
            asset,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _buildNetworkOrFallback(),
          )
        : _buildNetworkOrFallback();

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.expand(child: content),
    );
  }
}

// ─────────────────────── Favorite Card ───────────────────────
class _FavoriteCard extends StatelessWidget {
  final BookModel book;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const _FavoriteCard({
    required this.book,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 0.74,
            child: Stack(
              children: [
                Positioned.fill(child: BookCoverWidget(book: book)),
                if (book.isArchivePick)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(12, 22, 12, 10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withAlpha(150),
                            ],
                          ),
                        ),
                        child: const Text(
                          'ARCHIVE PICK',
                          style: TextStyle(
                            fontFamily: _kSans,
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: GestureDetector(
                    onTap: onToggleFavorite,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: _kInk,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: Colors.amber,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            book.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: _kSerif,
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: _kInk,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            book.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: _kSans,
              fontSize: 12,
              color: _kMuted,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                book.rating.toStringAsFixed(1),
                style: const TextStyle(
                  fontFamily: _kSans,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _kInk,
                ),
              ),
              const Text(
                '  ·  ',
                style: TextStyle(fontSize: 12, color: _kMuted),
              ),
              Expanded(
                child: Text(
                  book.genre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: _kSans,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _kMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────── Book Grid Card ───────────────────────
class _BookGridCard extends StatelessWidget {
  final BookModel book;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const _BookGridCard({
    required this.book,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final hasProgress = book.progress > 0;
    final progressPct = (book.progress * 100).round();

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(20),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: BookCoverWidget(book: book, titleSize: 17),
                  ),
                  // Tombol bintang favorit di pojok kanan atas kartu buku Library
                  Positioned(
                    top: 10,
                    right: 10,
                    child: GestureDetector(
                      onTap: onToggleFavorite,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: book.isFavorite
                              ? _kInk
                              : Colors.white.withAlpha(230),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          book.isFavorite
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 16,
                          color: book.isFavorite ? Colors.amber : _kInk,
                        ),
                      ),
                    ),
                  ),
                  if (hasProgress) ...[
                    // Bar progres di dasar cover
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(12),
                          bottomRight: Radius.circular(12),
                        ),
                        child: LinearProgressIndicator(
                          value: book.progress.clamp(0.0, 1.0),
                          minHeight: 4,
                          backgroundColor: Colors.black.withAlpha(40),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            _kInk,
                          ),
                        ),
                      ),
                    ),
                    // Badge persen di kiri atas
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _kInk,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '$progressPct%',
                          style: const TextStyle(
                            fontFamily: _kSans,
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            book.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: _kSerif,
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: _kInk,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            book.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: _kSans,
              fontSize: 12,
              color: _kMuted,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                book.rating.toStringAsFixed(1),
                style: const TextStyle(
                  fontFamily: _kSans,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _kMuted,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.star_border_rounded, size: 14, color: _kInk),
            ],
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
                          size: 24,
                          color: i == currentIndex ? _kInk : _kMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _items[i].$3,
                          style: TextStyle(
                            fontFamily: _kSans,
                            fontSize: 11,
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