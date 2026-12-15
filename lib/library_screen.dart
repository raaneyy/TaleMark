import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'book_detail_screen.dart';
<<<<<<< HEAD
import 'services/book_service.dart';
=======
import 'l10n/app_strings.dart';
>>>>>>> front-end_calvin

// ─────────────────────── Konstanta desain ───────────────────────
AppPalette get _p => AppSettings.instance.palette;
Color get _kBg => _p.bg;
Color get _kCard => _p.card;
Color get _kInk => _p.ink;
Color get _kMuted => _p.muted;
Color get _kTrack => _p.track;
const _kSerif = 'Newsreader';
const _kSans = 'Inter';

/// Hanya untuk preview layar ini secara terpisah.
/// Aplikasi sebenarnya tetap dijalankan dari main.dart.
void main() {
  runApp(
    AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (_, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.current,
        home: const LibraryScreen(),
      ),
    ),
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
  final idx =
      title.codeUnits.fold<int>(0, (sum, c) => sum + c) % palettes.length;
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
  final int? libraryId;
  final String? status;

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
    this.libraryId,
    this.status,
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
      libraryId: libraryId,
      status: status,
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

  factory BookModel.fromLibraryJson(JsonMap json, {bool? isFavorite}) {
    final title = '${json['title'] ?? 'Tanpa Judul'}';
    final colors = _resolveCoverGradient(title);
    int toInt(dynamic v) => int.tryParse('$v') ?? 0;

    return BookModel(
      libraryId: toInt(json['id']),
      status: json['status']?.toString(),
      title: title,
      author: '${json['author'] ?? '-'}',
      genre: '${json['genre'] ?? ''}',
      coverTopColor: colors.$1,
      coverBottomColor: colors.$2,
      coverAsset: _resolveLocalCoverAsset(title),
      coverUrl: json['cover_url']?.toString(),
      progress: double.tryParse('${json['progress']}') ?? 0,
      totalPages: toInt(json['total_pages']),
      currentPage: toInt(json['current_page']),
      rating: double.tryParse('${json['rating']}') ?? 0,
      description: '${json['description'] ?? ''}',
      year: int.tryParse('${json['year']}'),
      format: json['format']?.toString(),
      isFavorite:
          isFavorite ?? json['is_favorite'] == true || json['is_favorite'] == 1,
    );
  }
}

/// Kutipan / marginalia yang disimpan pembaca.
class BookQuote {
  final String label; // contoh: 'ENDING'
  final String text;

  const BookQuote({required this.label, required this.text});
}

// ─────────────────────── Library Screen ───────────────────────
class LibraryScreen extends StatefulWidget {
  final bool showBottomNav;
  final ValueChanged<int>? onNavTap;

  const LibraryScreen({super.key, this.showBottomNav = true, this.onNavTap});

  @override
  State<LibraryScreen> createState() => LibraryScreenState();
}

class LibraryScreenState extends State<LibraryScreen> {
  Future<void> refresh() => _loadLibrary();
  int _tabIndex = 0;
  int _sortIndex = 0;
  List<BookModel> _books = [];
  final _searchCtrl = TextEditingController();
  bool _showSearch = false;
  String _query = '';
  String _genre = 'All';
  String _year = 'All';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLibrary();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _loadLibrary() async {
    setState(() => _isLoading = true);
    final res = await BookService.getLibrary();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (res['success'] == true) {
        _books = (res['data'] as List)
            .map((e) => BookModel.fromLibraryJson(JsonMap.from(e as Map)))
            .toList();
      }
    });
    if (res['success'] != true) _showMessage('${res['message']}');
  }

  Future<void> _setFavorite(BookModel book, bool value) async {
    if (book.libraryId == null) return;
    final ok = await BookService.setLibraryFavorite(book.libraryId!, value);
    if (!mounted) return;
    if (!ok) _showMessage('Gagal memperbarui favorit.');
    await _loadLibrary();
  }

  Future<void> _openBookDetail(BookModel book) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BookDetailScreen(
          book: book,
          onFavoriteChanged: (newFav) => _setFavorite(book, newFav),
        ),
      ),
    );
    if (mounted) await _loadLibrary();
  }

  // ── Pencarian & filter ──
  bool get _isFiltering =>
      _query.trim().isNotEmpty || _genre != 'All' || _year != 'All';

  List<String> _splitGenre(String genre) =>
      genre.split(',').map((g) => g.trim()).where((g) => g.isNotEmpty).toList();

  List<String> get _genreOptions {
    final set = <String>{
      if (_genre != 'All') _genre,
      for (final b in _books) ..._splitGenre(b.genre),
    };
    return ['All', ...set.toList()..sort()];
  }

  List<String> get _yearOptions {
    final set = <String>{
      if (_year != 'All') _year,
      for (final b in _books)
        if (b.year != null) '${b.year}',
    };
    return ['All', ...set.toList()..sort((a, b) => b.compareTo(a))];
  }

  bool _matches(BookModel b) {
    final q = _query.trim().toLowerCase();
    return (q.isEmpty ||
            b.title.toLowerCase().contains(q) ||
            b.author.toLowerCase().contains(q) ||
            b.genre.toLowerCase().contains(q)) &&
        (_genre == 'All' || _splitGenre(b.genre).contains(_genre)) &&
        (_year == 'All' || '${b.year}' == _year);
  }

  void _resetFilter() {
    _searchCtrl.clear();
    setState(() {
      _query = '';
      _genre = 'All';
      _year = 'All';
    });
  }

  int _tabOf(BookModel b) => switch (b.status) {
    'Sedang Dibaca' => 0,
    'Sudah Selesai' => 1,
    _ => 2,
  };

  List<BookModel> get _gridBooks {
    final list = _books
        .where((b) => _tabOf(b) == _tabIndex && _matches(b))
        .toList();
    if (_sortIndex == 1) list.sort((a, b) => b.rating.compareTo(a.rating));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final gridBooks = _gridBooks;

    return Scaffold(
      backgroundColor: _kBg,
      bottomNavigationBar: widget.showBottomNav
          ? _BottomNav(currentIndex: 1, onTap: widget.onNavTap)
          : null,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _loadLibrary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              if (_showSearch) SliverToBoxAdapter(child: _buildSearchPanel()),
              SliverToBoxAdapter(child: _buildTabs()),
              if (!_isFiltering)
                SliverToBoxAdapter(child: _buildFavoritesSection()),
              SliverToBoxAdapter(child: _buildSortChips()),
              if (!_isLoading && gridBooks.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        _isFiltering
                            ? 'Buku tidak ditemukan.'
                            : 'Belum ada buku di tab ini.',
                      ),
                    ),
                  ),
                ),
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
                    (context, i) => _BookGridCard(
                      book: gridBooks[i],
                      onTap: () => _openBookDetail(gridBooks[i]),
                      onToggleFavorite: () =>
                          _setFavorite(gridBooks[i], !gridBooks[i].isFavorite),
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 16),
      child: Row(
        children: [
<<<<<<< HEAD
          const Expanded(
            child: Text(
              'My Library',
              style: TextStyle(
                fontFamily: _kSerif,
                fontSize: 32,
                fontWeight: FontWeight.w500,
                color: _kInk,
              ),
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
=======
          const SizedBox(height: 36),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.t('Pustakaku', 'My Library'),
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
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _kTrack,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.search_rounded, size: 20, color: _kInk),
>>>>>>> front-end_calvin
              ),
            ),
          IconButton(
            onPressed: () {
              if (_showSearch) _resetFilter();
              setState(() => _showSearch = !_showSearch);
            },
            style: IconButton.styleFrom(backgroundColor: _kTrack),
            icon: Icon(
              _showSearch ? Icons.close_rounded : Icons.search_rounded,
              size: 20,
              color: _kInk,
            ),
          ),
        ],
      ),
    );
  }

<<<<<<< HEAD
  Widget _buildSearchPanel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Cari judul, penulis, atau genre',
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildDropdown(
                'Genre',
                _genre,
                _genreOptions,
                (v) => setState(() => _genre = v),
              ),
              const SizedBox(width: 10),
              _buildDropdown(
                'Tahun',
                _year,
                _yearOptions,
                (v) => setState(() => _year = v),
              ),
            ],
          ),
          if (_isFiltering)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _resetFilter,
                child: const Text('Reset'),
              ),
            ),
        ],
      ),
    );
  }
=======
  // ── Tab segmented: Currently Reading / Read / Want to Read ──
  Widget _buildTabs() {
    final tabs = [
      (AppStrings.t('Sedang Dibaca', 'Currently Reading'), 2),
      (AppStrings.t('Dibaca', 'Read'), 28),
      (AppStrings.t('Ingin Dibaca', 'Want to Read'), 12),
    ];
>>>>>>> front-end_calvin

  Widget _buildDropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String> onChanged,
  ) {
    return Expanded(
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isDense: true,
            isExpanded: true,
            items: [
              for (final o in options)
                DropdownMenuItem(
                  value: o,
                  child: Text(o, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => onChanged(v ?? 'All'),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    const labels = ['Currently Reading', 'Read', 'Want to Read'];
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
            for (int i = 0; i < labels.length; i++)
              Expanded(
                child: _SegmentTab(
                  label: labels[i],
                  count: _books.where((b) => _tabOf(b) == i).length,
                  isSelected: _tabIndex == i,
                  onTap: () => setState(() => _tabIndex = i),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoritesSection() {
    final favorites = _books.where((b) => b.isFavorite).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 26, 20, 14),
<<<<<<< HEAD
          child: Text(
            'Favorite Books (${favorites.length})',
            style: const TextStyle(
              fontFamily: _kSerif,
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: _kInk,
            ),
          ),
        ),
        if (favorites.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Belum ada buku favorit. Ketuk ikon bintang pada buku.',
              style: TextStyle(fontSize: 12.5, color: _kMuted),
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
              itemBuilder: (context, i) => SizedBox(
                width: 155,
                child: _FavoriteCard(
                  book: favorites[i],
                  onTap: () => _openBookDetail(favorites[i]),
                  onToggleFavorite: () => _setFavorite(favorites[i], false),
=======
          child: Row(
            children: [
              Icon(Icons.auto_awesome_outlined, size: 18, color: _kInk),
              const SizedBox(width: 8),
              Text(
                AppStrings.t('Buku Favorit', 'Favorite Books'),
                style: TextStyle(
                  fontFamily: _kSerif,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: _kInk,
>>>>>>> front-end_calvin
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSortChips() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Row(
        children: [
          _SortChip(
            label: AppStrings.t('Baru Ditambahkan', 'Recently Added'),
            icon: Icons.history_rounded,
            isSelected: _sortIndex == 0,
            onTap: () => setState(() => _sortIndex = 0),
          ),
          const SizedBox(width: 8),
          _SortChip(
            label: AppStrings.t('Rating Tertinggi', 'Highest Rated'),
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
    AppSettings.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? _kCard : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected && !_p.isDark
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
                style: TextStyle(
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
    AppSettings.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? _kCard : _kTrack,
          borderRadius: BorderRadius.circular(20),
          border: _p.isDark && isSelected
              ? Border.all(color: _p.border, width: 0.8)
              : null,
          boxShadow: isSelected && !_p.isDark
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
              style: TextStyle(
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
    AppSettings.of(context);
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
                        child: Text(
                          AppStrings.t('PILIHAN ARSIP', 'ARCHIVE PICK'),
                          style: const TextStyle(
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
<<<<<<< HEAD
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
=======
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: _p.surfaceStrong,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.star_border_rounded,
                      size: 15,
                      color: _p.onPrimary,
>>>>>>> front-end_calvin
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
            style: TextStyle(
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
            style: TextStyle(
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
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _kInk,
                ),
              ),
              Text(
                '  ·  ',
                style: TextStyle(fontSize: 12, color: _kMuted),
              ),
              Expanded(
                child: Text(
                  AppStrings.translateGenre(book.genre),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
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
    AppSettings.of(context);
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
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _p.surfaceStrong,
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
                          color: _p.surfaceStrong,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '$progressPct%',
                          style: TextStyle(
                            fontFamily: _kSans,
                            color: _p.onPrimary,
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
            style: TextStyle(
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
            style: TextStyle(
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
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _kMuted,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.star_border_rounded, size: 14, color: _kInk),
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
                          size: 24,
                          color: i == currentIndex ? _kInk : _kMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].$3,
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
