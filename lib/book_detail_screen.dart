import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'library_screen.dart';
import 'services/book_service.dart';
import 'widgets/add_quote_dialog.dart';

// ─────────────────────── Konstanta desain ───────────────────────
const _kBg = Color(0xFFFAFAF8);
const _kCard = Colors.white;
const _kInk = Color(0xFF111111);
const _kMuted = Color(0xFF8A8A86);
const _kBody = Color(0xFF4A4A48);
const _kTrack = Color(0xFFF1F1EF);
const _kInset = Color(0xFFF4F4F2);
const _kSerif = 'Newsreader';
const _kSans = 'Inter';

const _kStatusLabels = ['Want to Read', 'Currently Reading', 'Read'];
const _kStoredStatuses = [
  'Akan Dibaca (TBR)',
  'Sedang Dibaca',
  'Sudah Selesai',
];

/// Hanya untuk preview layar ini secara terpisah.
/// Aplikasi sebenarnya tetap dijalankan dari main.dart.
void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BookDetailScreen(
        book: BookModel(
          title: 'Hujan',
          author: 'Tere Liye',
          genre: 'Fiction',
          subGenres: 'Fiksi Ilmiah, Distopia, Romance',
          year: 2016,
          format: 'Novella',
          readers: 1240,
          coverTopColor: const Color(0xFF4FB4D8),
          coverBottomColor: const Color(0xFFBEE6F2),
          coverAsset: 'assets/images/hujan.jpeg',
          progress: 0.24,
          totalPages: 320,
          currentPage: 77,
          rating: 4.6,
          description:
              'Novel tentang persahabatan, harapan, dan kenangan masa lalu. Lail berusaha mengatasi trauma masa lalu dan kerinduan mendalam pada sahabatnya, Esok. Di tengah dunia yang terus berubah, ia belajar menerima apa yang telah hilang.',
          quotes: const [
            BookQuote(
              label: 'ENDING',
              text: 'Contoh kutipan pertama. Ganti dengan kutipan favoritmu.',
            ),
          ],
        ),
      ),
    ),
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

// ─────────────────────── Book Detail Screen ───────────────────────
class BookDetailScreen extends StatefulWidget {
  final BookModel book;
  final ValueChanged<bool>? onFavoriteChanged;

  const BookDetailScreen({
    super.key,
    required this.book,
    this.onFavoriteChanged,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late int _status; // 0 = Want to Read, 1 = Reading, 2 = Finished
  late int _currentPage;
  late int _totalPages;
  late final TextEditingController _pageCtrl;
  late final List<BookQuote> _quotes;
  bool _expanded = false;
  int _myScore = 0;
  bool _isUpdatingStatus = false;
  bool _isSavingProgress = false;
  bool _isDeleting = false;

  late bool _isFavorite;
  bool _isTogglingFavorite = false;

  final TextEditingController _reviewCtrl = TextEditingController();
  bool _isSavingReview = false;
  int? _myReviewId; // id ulasan milikku (null = belum pernah mengulas)
  List<Map<String, dynamic>> _reviews = [];

  BookModel get book => widget.book;

  double? _averageRating;

  @override
  void initState() {
    super.initState();
    final p = book.progress;
    _status = switch (book.status?.trim().toLowerCase()) {
      'currently reading' || 'reading' || 'sedang dibaca' => 1,
      'read' || 'finished' || 'sudah selesai' => 2,
      'want to read' || 'akan dibaca (tbr)' => 0,
      _ => p >= 1.0 ? 2 : (p > 0 ? 1 : 0),
    };
    _totalPages = book.totalPages < 0 ? 0 : book.totalPages;
    _currentPage = _totalPages > 0
        ? book.currentPage.clamp(0, _totalPages).toInt()
        : (book.currentPage < 0 ? 0 : book.currentPage);
    _pageCtrl = TextEditingController(text: '$_currentPage');
    _quotes = List<BookQuote>.of(book.quotes);
    _isFavorite = book.isFavorite;
    if (book.rating > 0) {
      _myScore = book.rating.round().clamp(1, 5);
      _averageRating = book.rating;
    }
    _loadReviews();
    if (_totalPages == 0) {
      _loadOpenLibraryPages();
    }
  }

  Future<void> _loadOpenLibraryPages() async {
    final pages = await BookService.fetchTotalPagesFromOpenLibrary(
      title: book.title,
      author: book.author,
    );
    if (!mounted || pages == null || pages <= 0) return;

    final adjustedPage = _currentPage > pages ? pages : _currentPage;
    setState(() {
      _totalPages = pages;
      _currentPage = adjustedPage;
      _pageCtrl.text = '$adjustedPage';
    });

    if (book.libraryId != null) {
      await BookService.updateLibraryReadingState(
        id: book.libraryId!,
        totalPages: pages,
        currentPage: adjustedPage,
      );
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _reviewCtrl.dispose();
    super.dispose();
  }

  // ── Helper hitung ──
  int get _percent =>
      _totalPages == 0 ? 0 : (_currentPage / _totalPages * 100).round();

  double get _progressValue => _totalPages == 0
      ? 0.0
      : (_currentPage / _totalPages).clamp(0.0, 1.0).toDouble();

  String _fmtNumber(int n) => n.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => ',',
  );

  // ── Aksi Favorit (F010) ──
  Future<void> _toggleFavorite() async {
    if (_isTogglingFavorite) return;

    if (book.idBuku == null) {
      setState(() => _isFavorite = !_isFavorite);
      widget.onFavoriteChanged?.call(_isFavorite);
      _snack(
        _isFavorite
            ? 'Ditandai sebagai favorit'
            : 'Dihapus dari favorit',
      );
      return;
    }

    setState(() => _isTogglingFavorite = true);

    final res = await BookService.toggleFavorite(book.idBuku!);
    if (!mounted) return;

    setState(() => _isTogglingFavorite = false);

    if (res['success'] == true) {
      final newState = res['is_favorite'] == true;
      setState(() => _isFavorite = newState);
      widget.onFavoriteChanged?.call(newState);
      _snack(res['message']?.toString() ?? 'Status favorit diperbarui.');
    } else {
      _snack(res['message']?.toString() ?? 'Gagal memperbarui favorit.');
    }
  }

  // ── Ulasan & Penilaian (F015) ──
  Future<void> _loadReviews() async {
    if (book.idBuku == null) return;
    final res = await BookService.getReviews(book.idBuku!);
    if (!mounted || res['success'] != true) return;

    final mine = res['my_review'];
    final avg = double.tryParse('${res['average_rating'] ?? ''}');
    setState(() {
      if (avg != null && avg > 0) {
        _averageRating = avg;
      }
      _reviews = List<Map<String, dynamic>>.from(res['data'] as List);
      if (mine != null) {
        _myReviewId = mine['id_review'] as int;
        _myScore = mine['rating'] as int;
        _reviewCtrl.text = (mine['review'] ?? '').toString();
      } else {
        _myReviewId = null;
      }
    });
  }

  Future<void> _submitReview() async {
    if (_isSavingReview) return;
    if (_myScore == 0) {
      _snack('Pilih rating bintang dulu ya.');
      return;
    }
    if (book.idBuku == null && book.libraryId == null) {
      _snack('Mode pratinjau: ulasan tidak disimpan.');
      return;
    }

    setState(() => _isSavingReview = true);

    bool ok = false;
    String message = 'Rating berhasil disimpan.';

    if (book.libraryId != null) {
      final libRes = await BookService.updateLibraryReadingState(
        id: book.libraryId!,
        rating: _myScore.toDouble(),
      );
      ok = libRes['success'] == true;
      if (!ok) {
        message = libRes['message']?.toString() ?? 'Gagal menyimpan rating.';
      }
    }

    if (book.idBuku != null) {
      final res = await BookService.saveReview(
        idBuku: book.idBuku!,
        rating: _myScore,
        review: _reviewCtrl.text.trim(),
      );
      ok = res['success'] == true || ok;
      message = res['message']?.toString() ?? message;
    }

    if (!mounted) return;
    setState(() {
      _isSavingReview = false;
      if (ok && book.idBuku == null) {
        _averageRating = _myScore.toDouble();
      }
    });

    _snack(message);
    if (ok) {
      FocusScope.of(context).unfocus();
      if (book.idBuku != null) {
        _loadReviews(); // muat ulang daftar ulasan
      }
    }
  }

  Future<void> _setLibraryRating(int score) async {
    final nextScore = _myScore == score ? 0 : score;
    setState(() => _myScore = nextScore);

    if (book.libraryId == null) return;

    final res = await BookService.updateLibraryReadingState(
      id: book.libraryId!,
      rating: nextScore.toDouble(),
    );
    if (!mounted) return;

    if (res['success'] == true) {
      setState(() {
        if (book.idBuku == null) {
          _averageRating = nextScore > 0 ? nextScore.toDouble() : 0.0;
        }
      });
      _snack(nextScore > 0
          ? 'Rating $nextScore bintang disimpan.'
          : 'Rating dihapus.');
    } else {
      _snack(res['message']?.toString() ?? 'Gagal menyimpan rating.');
    }
  }

  Future<void> _deleteReview() async {
    if (_myReviewId == null) return;
    final res = await BookService.deleteReview(_myReviewId!);
    if (!mounted) return;

    _snack(res['message']?.toString() ?? 'Selesai.');
    if (res['success'] == true) {
      setState(() {
        _myScore = 0;
        _reviewCtrl.clear();
      });
      _loadReviews();
    }
  }

  // ── Aksi ──
  Future<void> _updateStatus(int status) async {
    if (_isUpdatingStatus || status == _status) return;

    if (book.libraryId == null) {
      setState(() => _status = status);
      _snack('Status diperbarui dalam mode pratinjau.');
      return;
    }

    setState(() => _isUpdatingStatus = true);
    final result = await BookService.updateLibraryReadingState(
      id: book.libraryId!,
      status: _kStoredStatuses[status],
    );
    if (!mounted) return;

    final updatedData = result['data'];
    setState(() {
      _isUpdatingStatus = false;
      if (result['success'] == true) {
        _status = status;
        if (updatedData is Map && updatedData['current_page'] != null) {
          final serverPage =
              int.tryParse('${updatedData['current_page']}') ?? _currentPage;
          _currentPage = serverPage;
          _pageCtrl.text = '$serverPage';
        }
      }
    });
    _snack(
      result['message']?.toString() ??
          (result['success'] == true
              ? 'Status buku diperbarui.'
              : 'Gagal memperbarui status buku.'),
    );
  }

  Future<void> _saveProgress() async {
    if (_isSavingProgress) return;
    final v = int.tryParse(_pageCtrl.text.trim());
    if (v == null) {
      _snack('Masukkan nomor halaman yang valid');
      return;
    }

    if (v < 0 || (_totalPages > 0 && v > _totalPages)) {
      _snack('Masukkan halaman antara 0 dan $_totalPages.');
      return;
    }

    if (book.libraryId == null) {
      setState(() {
        _currentPage = v;
        _pageCtrl.text = '$v';
      });
      FocusScope.of(context).unfocus();
      _snack('Progres diperbarui dalam mode pratinjau.');
      return;
    }

    setState(() => _isSavingProgress = true);
    final result = await BookService.updateLibraryReadingState(
      id: book.libraryId!,
      status: _kStoredStatuses[_status],
      currentPage: v,
    );
    if (!mounted) return;

    final updatedData = result['data'];
    setState(() {
      _isSavingProgress = false;
      if (result['success'] == true) {
        final serverPage = updatedData is Map && updatedData['current_page'] != null
            ? (int.tryParse('${updatedData['current_page']}') ?? v)
            : v;
        _currentPage = serverPage;
        _pageCtrl.text = '$serverPage';
      }
    });
    if (result['success'] == true) FocusScope.of(context).unfocus();
    _snack(
      result['message']?.toString() ??
          (result['success'] == true
              ? 'Progres tersimpan: halaman $_currentPage dari $_totalPages.'
              : 'Gagal menyimpan progres membaca.'),
    );
  }

  Future<void> _editTotalPages() async {
    final ctrl = TextEditingController(
      text: _totalPages > 0 ? '$_totalPages' : '',
    );
    final newTotal = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Total Halaman Buku'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            hintText: 'Contoh: 320',
            suffixText: 'Hlm',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _kInk),
            onPressed: () {
              final val = int.tryParse(ctrl.text.trim());
              if (val != null && val > 0 && val <= 5000) {
                Navigator.pop(ctx, val);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    ctrl.dispose();

    if (newTotal == null || !mounted) return;

    final adjustedPage = _currentPage > newTotal ? newTotal : _currentPage;
    if (book.libraryId == null) {
      setState(() {
        _totalPages = newTotal;
        _currentPage = adjustedPage;
        _pageCtrl.text = '$adjustedPage';
      });
      return;
    }

    final result = await BookService.updateLibraryReadingState(
      id: book.libraryId!,
      totalPages: newTotal,
      currentPage: adjustedPage,
    );
    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        _totalPages = newTotal;
        _currentPage = adjustedPage;
        _pageCtrl.text = '$adjustedPage';
      });
      _snack('Total halaman diperbarui: $_totalPages halaman.');
    } else {
      _snack(result['message']?.toString() ?? 'Gagal memperbarui total halaman.');
    }
  }

  Future<void> _confirmDeleteBook() async {
    if (_isDeleting || book.libraryId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus dari Library?'),
        content: Text(
          'Buku "${book.title}" akan dihapus dari perpustakaanmu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    final res = await BookService.deleteLibraryBook(book.libraryId!);
    if (!mounted) return;

    setState(() => _isDeleting = false);
    if (res['success'] == true) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              res['message']?.toString() ??
                  '"${book.title}" dihapus dari Library.',
            ),
          ),
        );
      Navigator.of(context).pop(true);
    } else {
      _snack(
        res['message']?.toString() ?? 'Gagal menghapus buku dari library.',
      );
    }
  }

  Future<void> _addQuote() async {
    final text = await showAddQuoteDialog(context);
    if (text == null || text.trim().isEmpty || !mounted) return;
    setState(
      () =>
          _quotes.add(BookQuote(label: 'PAGE $_currentPage', text: text.trim())),
    );
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ─────────────────────── BUILD ───────────────────────
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSavingProgress && !_isDeleting,
      child: Scaffold(
        backgroundColor: _kBg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTopBar(),
                const SizedBox(height: 4),
                _buildCover(),
                const SizedBox(height: 22),
                _buildTitleBlock(),
                const SizedBox(height: 16),
                _buildRatingPill(),
                const SizedBox(height: 20),
                _buildStatusTabs(),
                if (_status == 1) ...[
                  const SizedBox(height: 12),
                  _buildProgressCard(),
                ],
                const SizedBox(height: 16),
                _buildOverview(),
                const SizedBox(height: 16),
                _buildVerdict(),
                const SizedBox(height: 16),
                _buildReviewList(),
                const SizedBox(height: 24),
                _buildMarginaliaHeader(),
                const SizedBox(height: 10),
                ..._buildQuoteCards(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Tombol kembali & tombol favorit ──
  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: (_isSavingProgress || _isDeleting)
              ? null
              : () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded, color: _kInk, size: 22),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (book.libraryId != null) ...[
              IconButton(
                onPressed: _isDeleting ? null : _confirmDeleteBook,
                tooltip: 'Hapus dari Library',
                style: IconButton.styleFrom(
                  backgroundColor: _kTrack,
                  minimumSize: const Size(34, 34),
                  padding: const EdgeInsets.all(7),
                ),
                icon: _isDeleting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.red,
                        ),
                      )
                    : Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: Colors.red.shade700,
                      ),
              ),
              const SizedBox(width: 8),
            ],
            GestureDetector(
              onTap: _isTogglingFavorite ? null : _toggleFavorite,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _isFavorite ? _kInk : _kTrack,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isTogglingFavorite)
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _isFavorite ? Colors.white : _kInk,
                        ),
                      )
                    else
                      Icon(
                        _isFavorite
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 17,
                        color: _isFavorite ? Colors.amber : _kInk,
                      ),
                    const SizedBox(width: 6),
                    Text(
                      _isFavorite ? 'Favorited' : 'Favorite',
                      style: TextStyle(
                        fontFamily: _kSans,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _isFavorite ? Colors.white : _kInk,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Cover ──
  Widget _buildCover() {
        final Widget coverWidget = BookCoverWidget(
      book: book,
      radius: 6,
      titleSize: 20,
      compact: true,
    );
    return Center(
      child: Container(
        width: 150,
        height: 225,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(60),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            children: [
              Positioned.fill(child: coverWidget),
              Positioned(
                left: 8,
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B6B6B).withAlpha(210),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    book.genre.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: _kSans,
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Sub-genre, judul, penulis, meta ──
  Widget _buildTitleBlock() {
    return Column(
      children: [
        Text(
          (book.subGenres ?? book.genre).toUpperCase(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: _kSans,
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.9,
            color: _kBody,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          book.title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: _kSerif,
            fontSize: 30,
            fontWeight: FontWeight.w500,
            color: _kInk,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          book.author,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: _kSerif,
            fontSize: 16,
            fontStyle: FontStyle.italic,
            color: Color(0xFF6B6B6B),
          ),
        ),
        const SizedBox(height: 12),
        _buildMeta(),
      ],
    );
  }

  Widget _buildMeta() {
    final parts = <String>[
      if (book.year != null) '${book.year}',
      if (book.format != null) book.format!,
      '$_totalPages pages',
    ];

    final spans = <InlineSpan>[];
    for (int i = 0; i < parts.length; i++) {
      if (i > 0) {
        spans.add(
          const TextSpan(
            text: '  •  ',
            style: TextStyle(color: Color(0xFFC8C8C4)),
          ),
        );
      }
      spans.add(TextSpan(text: parts[i]));
    }

    return Text.rich(
      TextSpan(
        style: const TextStyle(fontFamily: _kSans, fontSize: 12, color: _kBody),
        children: spans,
      ),
      textAlign: TextAlign.center,
    );
  }

  // ── Pil rating ──
  Widget _buildRatingPill() {
    final displayRating = (_averageRating != null && _averageRating! > 0)
        ? _averageRating!
        : book.rating;
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: _kTrack,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _stars(displayRating),
            const SizedBox(width: 8),
            Text(
              displayRating.toStringAsFixed(1),
              style: const TextStyle(
                fontFamily: _kSans,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _kInk,
              ),
            ),
            if (book.readers != null) ...[
              const SizedBox(width: 8),
              const Text(
                '/',
                style: TextStyle(fontSize: 13, color: Color(0xFFC8C8C4)),
              ),
              const SizedBox(width: 8),
              Text(
                '${_fmtNumber(book.readers!)} readers',
                style: const TextStyle(
                  fontFamily: _kSans,
                  fontSize: 12,
                  color: _kMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _stars(double rating, {double size = 15}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final v = rating - i;
        final icon = v >= 0.75
            ? Icons.star_rounded
            : v >= 0.25
            ? Icons.star_half_rounded
            : Icons.star_border_rounded;
        return Icon(icon, size: size, color: _kInk);
      }),
    );
  }

  // ── Tab status: Want to Read / Reading / Finished ──
  Widget _buildStatusTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _kTrack,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (int i = 0; i < _kStatusLabels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _isUpdatingStatus ? null : () => _updateStatus(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _status == i ? _kInk : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isUpdatingStatus && _status == i) ...[
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.5,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ] else if (_status == i && i == 1) ...[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(
                          _kStatusLabels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: _kSans,
                            fontSize: 12.5,
                            fontWeight: _status == i
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: _status == i ? Colors.white : _kBody,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Kartu progres sesi membaca ──
  Widget _buildProgressCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'CURRENT SESSION PROGRESS',
                  style: TextStyle(
                    fontFamily: _kSans,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                    color: _kBody,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'p. $_currentPage of $_totalPages ($_percent%)',
                style: const TextStyle(
                  fontFamily: _kSans,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: _kInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _progressValue,
              minHeight: 5,
              backgroundColor: _kTrack,
              valueColor: const AlwaysStoppedAnimation<Color>(_kInk),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: _kInset,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text(
                  'LAST PAGE',
                  style: TextStyle(
                    fontFamily: _kSans,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.9,
                    color: _kBody,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    IntrinsicWidth(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 44),
                        child: TextField(
                          controller: _pageCtrl,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          textAlign: TextAlign.right,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onSubmitted: (_) => _saveProgress(),
                          style: const TextStyle(
                            fontFamily: _kSerif,
                            fontSize: 26,
                            fontWeight: FontWeight.w500,
                            color: _kInk,
                          ),
                          decoration: const InputDecoration(
                            filled: false,
                            isDense: true,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _editTotalPages,
                      child: Text(
                        '/$_totalPages',
                        style: TextStyle(
                          fontFamily: _kSerif,
                          fontSize: 26,
                          fontWeight: FontWeight.w400,
                          color: _totalPages > 0 ? _kBody : _kMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: _isSavingProgress ? null : _saveProgress,
              icon: _isSavingProgress
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.bookmark_added_outlined, size: 18),
              label: const Text(
                'Save reading progress',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                elevation: 0,
                alignment: Alignment.center,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Overview ──
  Widget _buildOverview() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sinopsis',
            style: TextStyle(
              fontFamily: _kSerif,
              fontSize: 19,
              fontWeight: FontWeight.w500,
              color: _kInk,
            ),
          ),
          const SizedBox(height: 10),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: Text(
              book.description,
              maxLines: _expanded ? null : 2,
              overflow: _expanded ? TextOverflow.visible : TextOverflow.fade,
              style: const TextStyle(
                fontFamily: _kSans,
                fontSize: 13.5,
                height: 1.6,
                color: _kBody,
              ),
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _expanded ? 'Read less' : 'Read more',
                  style: const TextStyle(
                    fontFamily: _kSans,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: _kInk,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: _kInk,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Penilaian pribadi ──
  Widget _buildVerdict() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Rating',
            style: TextStyle(
              fontFamily: _kSans,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.7,
              color: _kBody,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Give rating for this book',
            style: TextStyle(
              fontFamily: _kSerif,
              fontSize: 19,
              fontWeight: FontWeight.w500,
              color: _kInk,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: _kInset,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Text(
                  'Score',
                  style: TextStyle(
                    fontFamily: _kSans,
                    fontSize: 13,
                    color: _kBody,
                  ),
                ),
                const Spacer(),
                for (int i = 1; i <= 5; i++)
                  GestureDetector(
                    onTap: () => _setLibraryRating(i),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Icon(
                        i <= _myScore
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 24,
                        color: _kInk,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ===== TAMBAHAN F015 =====
          const SizedBox(height: 12),
          TextField(
            controller: _reviewCtrl,
            maxLines: 4,
            maxLength: 2000,
            decoration: InputDecoration(
              hintText: 'Tulis ulasanmu (opsional)...',
              filled: true,
              fillColor: _kInset,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSavingReview ? null : _submitReview,
              style: ElevatedButton.styleFrom(
                backgroundColor: _kInk,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                _isSavingReview
                    ? 'Menyimpan...'
                    : (_myReviewId == null ? 'Kirim Ulasan' : 'Perbarui Ulasan'),
              ),
            ),
          ),
          if (_myReviewId != null)
            Center(
              child: TextButton(
                onPressed: _deleteReview,
                child: const Text('Hapus ulasanku'),
              ),
            ),
        ],
      ),
    );
  }

    // ── Daftar ulasan pembaca lain (F015) ──
  Widget _buildReviewList() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ulasan Pembaca (${_reviews.length})',
            style: const TextStyle(
              fontFamily: _kSerif,
              fontSize: 19,
              fontWeight: FontWeight.w500,
              color: _kInk,
            ),
          ),
          const SizedBox(height: 12),
          if (_reviews.isEmpty)
            const Text(
              'Belum ada ulasan. Jadilah yang pertama!',
              style: TextStyle(fontFamily: _kSans, fontSize: 13, color: _kMuted),
            ),
          for (final r in _reviews)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r['is_mine'] == true ? '${r['name']} (kamu)' : '${r['name']}',
                    style: const TextStyle(
                      fontFamily: _kSans,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _kInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _stars((r['rating'] as num).toDouble(), size: 14),
                  if ((r['review'] as String).isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      r['review'] as String,
                      style: const TextStyle(
                        fontFamily: _kSans,
                        fontSize: 13,
                        color: _kBody,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── Marginalia & Excerpts ──
  Widget _buildMarginaliaHeader() {
    return Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: 'Your Quotes',
                  style: TextStyle(
                    fontFamily: _kSerif,
                    fontSize: 19,
                    fontWeight: FontWeight.w500,
                    color: _kInk,
                  ),
                ),
                TextSpan(
                  text: '   (${_quotes.length} Saved)',
                  style: const TextStyle(
                    fontFamily: _kSans,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: _kMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
        TextButton.icon(
          onPressed: _addQuote,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text(
            'New Quote',
            style: TextStyle(
              fontFamily: _kSans,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: TextButton.styleFrom(
            foregroundColor: _kInk,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildQuoteCards() {
    if (_quotes.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: _cardDecoration(),
          child: const Center(
            child: Text(
              'Belum ada kutipan tersimpan.',
              style: TextStyle(
                fontFamily: _kSans,
                fontSize: 12.5,
                color: _kMuted,
              ),
            ),
          ),
        ),
      ];
    }

    return [
      for (final q in _quotes)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _QuoteCard(
            quote: q,
            onPost: () => _snack('not ready implemented'),
          ),
        ),
    ];
  }
}

// ─────────────────────── Quote Card ───────────────────────
class _QuoteCard extends StatelessWidget {
  final BookQuote quote;
  final VoidCallback onPost;

  const _QuoteCard({required this.quote, required this.onPost});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                quote.label.toUpperCase(),
                style: const TextStyle(
                  fontFamily: _kSans,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.7,
                  color: _kBody,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.bookmark_added_outlined,
                size: 20,
                color: _kBody,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '\u201C${quote.text}\u201D',
            style: const TextStyle(
              fontFamily: _kSerif,
              fontSize: 17,
              fontStyle: FontStyle.italic,
              height: 1.5,
              color: _kInk,
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onPost,
              icon: const Icon(Icons.ios_share_rounded, size: 16),
              label: const Text(
                'Post',
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: TextButton.styleFrom(foregroundColor: _kBody),
            ),
          ),
        ],
      ),
    );
  }
}
