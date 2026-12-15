import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() => runApp(const TalemarkApp());

class TalemarkApp extends StatelessWidget {
  const TalemarkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Talemark Wrapped',
      home: const WrappedPage(),
    );
  }
}

// ---------------------------------------------------------------------------
// Warna
// ---------------------------------------------------------------------------
class _C {
  static const ink = Color(0xFF1E1A18);
  static const brown = Color(0xFF3B2F25);
  static const muted = Color(0xFF7A7570);
  static const bgTop = Color(0xFFF4F8FA);
  static const bgBottom = Color(0xFFB3CAD6);
  static const cardTop = Color(0xFFEEF4F7);
  static const cardBottom = Color(0xFFB4CBD6);
}

// ---------------------------------------------------------------------------
// Model data
// ---------------------------------------------------------------------------
class FavoriteBook {
  final String title;
  final String author;
  final Color color;
  const FavoriteBook(this.title, this.author, this.color);
}

// ---------------------------------------------------------------------------
// Halaman utama
// ---------------------------------------------------------------------------
class WrappedPage extends StatelessWidget {
  const WrappedPage({super.key});

  static const _books = [
    FavoriteBook('Aldebaran bagian 1', 'Tere Liye', Color(0xFF2E7F86)),
    FavoriteBook('Brief History of Time', 'S. Hawking', Color(0xFF2F3E7A)),
    FavoriteBook('Cantik Itu Luka', 'Eka K.', Color(0xFFB03A3A)),
    FavoriteBook('Dunia Sophie', 'Jostein G.', Color(0xFF4F6B4A)),
    FavoriteBook('The Shadow of Wind', 'Zafón', Color(0xFF6B4F3A)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_C.bgTop, Color(0xFFEAF1F4)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back, color: _C.ink),
                    ),
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.close, color: _C.ink),
                    ),
                  ],
                ),
              ),
              // Kartu Wrapped
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  child: _WrappedCard(books: _books),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Kartu
// ---------------------------------------------------------------------------
class _WrappedCard extends StatelessWidget {
  final List<FavoriteBook> books;
  const _WrappedCard({required this.books});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: _C.ink, width: 1.2),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_C.cardTop, _C.cardBottom],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 40,
            offset: const Offset(0, 24),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
          child: Column(
            children: [
              // Judul
              Text(
                'TALEMARK',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  letterSpacing: 6,
                  fontWeight: FontWeight.w600,
                  color: _C.brown,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'WRAPPED',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 46,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                  color: _C.brown,
                ),
              ),
              const SizedBox(height: 12),

              // Sampul buku
              Expanded(
                flex: 5,
                child: AspectRatio(
                  aspectRatio: 0.65,
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/images/hujan.jpeg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _CoverPlaceholder(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Streak
              const _StreakPill(days: 24),
              const SizedBox(height: 14),

              // Tiket halaman
              const _PagesTicket(pages: '1.234'),
              const SizedBox(height: 14),

              // Buku favorit
              _FavoriteList(books: books),
              const SizedBox(height: 12),

              // Tombol aksi
              const _ActionRow(),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF7FAFB),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Tere Liye',
              style: GoogleFonts.cormorantGaramond(
                  fontSize: 13, color: _C.ink, letterSpacing: 1)),
          const SizedBox(height: 8),
          Text('HUJAN',
              textAlign: TextAlign.center,
              style: GoogleFonts.cormorantGaramond(
                  fontSize: 22,
                  height: 1.1,
                  color: const Color(0xFFB3262E))),
          const SizedBox(height: 8),
          const Icon(Icons.person, size: 64, color: _C.muted),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Streak
// ---------------------------------------------------------------------------
class _StreakPill extends StatelessWidget {
  final int days;
  const _StreakPill({required this.days});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF8FA9B6), width: 1),
        gradient: const LinearGradient(
          colors: [Color(0xFFE3EDF1), Color(0xFFC3D5DE)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.local_fire_department, color: _C.ink, size: 26),
          const SizedBox(width: 14),
          Text(
            '$days-Day Reading Streak',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: _C.ink,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tiket "You read X pages"
// ---------------------------------------------------------------------------
class _PagesTicket extends StatelessWidget {
  final String pages;
  const _PagesTicket({required this.pages});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: CustomPaint(
        painter: _DashedRRectPainter(
          color: _C.ink,
          radius: 22,
          dash: 5,
          gap: 4,
          strokeWidth: 1.4,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.55),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  Text(
                    'YOU READ',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      letterSpacing: 3,
                      color: _C.muted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$pages Pages',
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      color: _C.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'THIS WEEK',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      letterSpacing: 3,
                      color: _C.muted,
                    ),
                  ),
                ],
              ),
            ),
            // Lekukan tiket kiri & kanan
            const Positioned(left: -8, top: 0, bottom: 0, child: _Notch()),
            const Positioned(right: -8, top: 0, bottom: 0, child: _Notch()),
          ],
        ),
      ),
    );
  }
}

class _Notch extends StatelessWidget {
  const _Notch();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFDDE8ED),
          border: Border.all(color: _C.ink.withOpacity(0.5), width: 1),
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double radius, dash, gap, strokeWidth;

  _DashedRRectPainter({
    required this.color,
    required this.radius,
    required this.dash,
    required this.gap,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(radius),
      ));

    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.dash != dash ||
      old.gap != gap ||
      old.strokeWidth != strokeWidth;
}

// ---------------------------------------------------------------------------
// Buku favorit
// ---------------------------------------------------------------------------
class _FavoriteList extends StatelessWidget {
  final List<FavoriteBook> books;
  const _FavoriteList({required this.books});

  static const _roman = ['I.', 'II.', 'III.', 'IV.', 'V.'];

  @override
  Widget build(BuildContext context) {
    final divider = Divider(
      height: 1,
      thickness: 1,
      color: Colors.black.withOpacity(0.12),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        divider,
        const SizedBox(height: 10),
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration:
                  const BoxDecoration(color: _C.brown, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Text(
              'BUKU FAVORIT',
              style: GoogleFonts.playfairDisplay(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 3,
                color: _C.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (int i = 0; i < books.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: Text(
                    _roman[i],
                    style: GoogleFonts.cormorantGaramond(
                        fontSize: 13, color: _C.muted),
                  ),
                ),
                Container(
                  width: 28,
                  height: 3,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: books[i].color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: books[i].title,
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 17,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w500,
                            color: _C.ink,
                          ),
                        ),
                        TextSpan(
                          text: ' — ${books[i].author}',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: _C.muted,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        divider,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Tombol aksi
// ---------------------------------------------------------------------------
class _ActionRow extends StatelessWidget {
  const _ActionRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                // TODO: share ke Instagram Story
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _C.ink,
                foregroundColor: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ShaderMask(
                    shaderCallback: (r) => const LinearGradient(
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                      colors: [
                        Color(0xFFFEDA75),
                        Color(0xFFFA7E1E),
                        Color(0xFFD62976),
                        Color(0xFF962FBF),
                        Color(0xFF4F5BD5),
                      ],
                    ).createShader(r),
                    child: const Icon(Icons.camera_alt_outlined,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'BAGIKAN KE INSTAGRAM STORY',
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: () {
            // TODO: simpan kartu sebagai gambar
          },
          customBorder: const CircleBorder(),
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE6EEF2),
              border: Border.all(color: const Color(0xFF9DB4C0)),
            ),
            child: const Icon(Icons.file_download_outlined, color: _C.ink),
          ),
        ),
      ],
    );
  }
}