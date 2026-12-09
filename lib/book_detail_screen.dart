import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';
import 'l10n/app_strings.dart';
import 'library_screen.dart';
import 'widgets/add_quote_dialog.dart';

// ─────────────────────── Konstanta desain ───────────────────────
AppPalette get _p => AppSettings.instance.palette;
Color get _kBg => _p.bg;
Color get _kCard => _p.card;
Color get _kInk => _p.ink;
Color get _kMuted => _p.muted;
Color get _kBody => _p.body;
Color get _kTrack => _p.track;
Color get _kInset => _p.inset;
const _kSerif = 'Newsreader';
const _kSans = 'Inter';

List<String> get _kStatusLabels => [
      AppStrings.t('Ingin Dibaca', 'Want to Read'),
      AppStrings.t('Sedang Dibaca', 'Reading'),
      AppStrings.t('Selesai', 'Finished'),
    ];

/// Hanya untuk preview layar ini secara terpisah.
/// Aplikasi sebenarnya tetap dijalankan dari main.dart.
void main() {
  runApp(
    AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (_, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.current,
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

// ─────────────────────── Book Detail Screen ───────────────────────
class BookDetailScreen extends StatefulWidget {
  final BookModel book;

  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  /// Asumsi kecepatan baca, dipakai untuk estimasi waktu.
  static const double _minutesPerPage = 0.5;

  late int _status; // 0 = Want to Read, 1 = Reading, 2 = Finished
  late int _currentPage;
  late final TextEditingController _pageCtrl;
  late final List<BookQuote> _quotes;
  bool _expanded = false;
  int _myScore = 0;

  BookModel get book => widget.book;

  @override
  void initState() {
    super.initState();
    final p = book.progress;
    _status = p >= 1.0 ? 2 : (p > 0 ? 1 : 0);
    _currentPage = book.currentPage.clamp(0, book.totalPages).toInt();
    _pageCtrl = TextEditingController(text: '$_currentPage');
    _quotes = List<BookQuote>.of(book.quotes);
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  // ── Helper hitung ──
  int get _percent =>
      book.totalPages == 0 ? 0 : (_currentPage / book.totalPages * 100).round();

  double get _progressValue => book.totalPages == 0
      ? 0.0
      : (_currentPage / book.totalPages).clamp(0.0, 1.0).toDouble();

  String _fmtNumber(int n) => n.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => ',',
      );

  // ── Aksi ──
  void _saveProgress() {
    final v = int.tryParse(_pageCtrl.text.trim());
    if (v == null) {
      _snack(
        AppStrings.t(
          'Masukkan nomor halaman yang valid',
          'Please enter a valid page number',
        ),
      );
      return;
    }
    final page = v.clamp(0, book.totalPages).toInt();
    setState(() {
      _currentPage = page;
      _pageCtrl.text = '$page';
    });
    FocusScope.of(context).unfocus();
    _snack(
      AppStrings.t(
        'Progres tersimpan: halaman $page dari ${book.totalPages}',
        'Progress saved: page $page of ${book.totalPages}',
      ),
    );
  }

  Future<void> _addQuote() async {
    final text = await showAddQuoteDialog(context);
    if (text == null || text.trim().isEmpty || !mounted) return;
    setState(
      () => _quotes.add(
        BookQuote(
          label: AppStrings.t('HALAMAN $_currentPage', 'PAGE $_currentPage'),
          text: text.trim(),
        ),
      ),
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
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, _) => Scaffold(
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

  // ── Tombol kembali ──
  Widget _buildTopBar() {
    return Align(
      alignment: Alignment.centerLeft,
      child: IconButton(
        onPressed: () => Navigator.of(context).maybePop(),
        icon: Icon(Icons.arrow_back_rounded, color: _kInk, size: 22),
      ),
    );
  }

  // ── Cover ──
  Widget _buildCover() {
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [book.coverTopColor, book.coverBottomColor],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            book.title.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              height: 1.1,
            ),
          ),
        ),
      ),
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
              Positioned.fill(
                child: book.coverAsset == null
                    ? fallback
                    : Image.asset(
                        book.coverAsset!,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) => fallback,
                      ),
              ),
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
          (book.subGenres ?? AppStrings.translateGenre(book.genre))
              .toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(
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
          style: TextStyle(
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
          style: TextStyle(
            fontFamily: _kSerif,
            fontSize: 16,
            fontStyle: FontStyle.italic,
            color: _p.sub,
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
      AppStrings.t('${book.totalPages} halaman', '${book.totalPages} pages'),
    ];

    final spans = <InlineSpan>[];
    for (int i = 0; i < parts.length; i++) {
      if (i > 0) {
        spans.add(
          TextSpan(
            text: '  •  ',
            style: TextStyle(color: _p.border),
          ),
        );
      }
      spans.add(TextSpan(text: parts[i]));
    }

    return Text.rich(
      TextSpan(
        style: TextStyle(fontFamily: _kSans, fontSize: 12, color: _kBody),
        children: spans,
      ),
      textAlign: TextAlign.center,
    );
  }

  // ── Pil rating ──
  Widget _buildRatingPill() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: _kTrack,
          borderRadius: BorderRadius.circular(12),
          boxShadow: _p.isDark
              ? null
              : [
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
            _stars(book.rating),
            const SizedBox(width: 8),
            Text(
              book.rating.toStringAsFixed(1),
              style: TextStyle(
                fontFamily: _kSans,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _kInk,
              ),
            ),
            if (book.readers != null) ...[
              const SizedBox(width: 8),
              Text(
                '/',
                style: TextStyle(fontSize: 13, color: _p.border),
              ),
              const SizedBox(width: 8),
              Text(
                AppStrings.t(
                  '${_fmtNumber(book.readers!)} pembaca',
                  '${_fmtNumber(book.readers!)} readers',
                ),
                style: TextStyle(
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
    final labels = _kStatusLabels;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _kTrack,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _status = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _status == i ? _p.surfaceStrong : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_status == i && i == 1) ...[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _p.onPrimary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: _kSans,
                            fontSize: 12.5,
                            fontWeight: _status == i
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: _status == i ? _p.onPrimary : _kBody,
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
              Flexible(
                child: Text(
                  AppStrings.t(
                    'PROGRES SESI SAAT INI',
                    'CURRENT SESSION PROGRESS',
                  ),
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
                AppStrings.t(
                  'hal. $_currentPage dari ${book.totalPages} ($_percent%)',
                  'p. $_currentPage of ${book.totalPages} ($_percent%)',
                ),
                style: TextStyle(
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
              valueColor: AlwaysStoppedAnimation<Color>(_p.surfaceStrong),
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
                Text(
                  AppStrings.t('HALAMAN TERAKHIR', 'LAST PAGE'),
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
                  children: [
                    SizedBox(
                      width: 62,
                      child: TextField(
                        controller: _pageCtrl,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.right,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: TextStyle(
                          fontFamily: _kSerif,
                          fontSize: 26,
                          fontWeight: FontWeight.w500,
                          color: _kInk,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    Text(
                      '/${book.totalPages}',
                      style: TextStyle(
                        fontFamily: _kSerif,
                        fontSize: 26,
                        fontWeight: FontWeight.w400,
                        color: _kBody,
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
              onPressed: _saveProgress,
              icon: const Icon(Icons.bookmark_added_outlined, size: 18),
              label: Text(
                AppStrings.t(
                  'Simpan progres membaca',
                  'Save reading progress',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: _kSans,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _p.surfaceStrong,
                foregroundColor: _p.onPrimary,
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
          Text(
            AppStrings.t('Ringkasan', 'Overview'),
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
              style: TextStyle(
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
                  _expanded
                      ? AppStrings.t('Lebih sedikit', 'Read less')
                      : AppStrings.t('Baca selengkapnya', 'Read more'),
                  style: TextStyle(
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
          Text(
            AppStrings.t('Penilaian Anda', 'Your Rating'),
            style: TextStyle(
              fontFamily: _kSans,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.7,
              color: _kBody,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.t(
              'Beri nilai untuk buku ini',
              'Give rating for this book',
            ),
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
                Text(
                  AppStrings.t('Skor', 'Score'),
                  style: TextStyle(
                    fontFamily: _kSans,
                    fontSize: 13,
                    color: _kBody,
                  ),
                ),
                const Spacer(),
                for (int i = 1; i <= 5; i++)
                  GestureDetector(
                    onTap: () =>
                        setState(() => _myScore = _myScore == i ? 0 : i),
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
                TextSpan(
                  text: AppStrings.t('Kutipan Anda', 'Your Quotes'),
                  style: TextStyle(
                    fontFamily: _kSerif,
                    fontSize: 19,
                    fontWeight: FontWeight.w500,
                    color: _kInk,
                  ),
                ),
                TextSpan(
                  text: AppStrings.t(
                    '   (${_quotes.length} Tersimpan)',
                    '   (${_quotes.length} Saved)',
                  ),
                  style: TextStyle(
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
          label: Text(
            AppStrings.t('Kutipan Baru', 'New Quote'),
            style: const TextStyle(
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
          child: Center(
            child: Text(
              AppStrings.t(
                'Belum ada kutipan tersimpan.',
                'No saved quotes yet.',
              ),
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
            onPost: () => _snack(
              AppStrings.t(
                'Fitur berbagi segera hadir',
                'Share feature coming soon',
              ),
            ),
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
    AppSettings.of(context);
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
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.7,
                  color: _kBody,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.bookmark_added_outlined,
                size: 20,
                color: _kBody,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '\u201C${quote.text}\u201D',
            style: TextStyle(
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
              label: Text(
                AppStrings.t('Bagikan', 'Post'),
                style: const TextStyle(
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