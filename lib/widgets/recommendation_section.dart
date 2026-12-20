import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/auth_services.dart';
import '../services/book_service.dart';

const _ink = Color(0xFF111111);
const _muted = Color(0xFF6B6B70);
const _serif = 'Newsreader';

class RecommendationSection extends StatefulWidget {
  const RecommendationSection({super.key});

  @override
  State<RecommendationSection> createState() => _RecommendationSectionState();
}

class _RecommendationSectionState extends State<RecommendationSection> {
  List<Map<String, dynamic>> _books = [];
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Silakan login dulu.');
    }
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await http
          .get(
            Uri.parse('${AuthService.baseUrl}/recommendations'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        throw Exception('Gagal memuat rekomendasi (${res.statusCode}).');
      }
      final data = jsonDecode(res.body)['data'] as List;
      final books = data
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (!mounted) return;
      setState(() {
        _books = books;
        _loading = false;
      });
      _enrichWithOpenLibrary(books);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _enrichWithOpenLibrary(List<Map<String, dynamic>> books) async {
    bool changed = false;
    await Future.wait(
      books.map((book) async {
        final currentRating =
            double.tryParse('${book['rating'] ?? book['average_rating'] ?? 0}') ??
                0.0;
        final currentPages = int.tryParse('${book['page'] ?? 0}') ?? 0;
        if (currentRating > 0 && currentPages > 0) return;

        final meta = await BookService.fetchOpenLibraryMetadata(
          title: book['book_name']?.toString(),
          author: book['author']?.toString(),
          isbn: book['isbn']?.toString(),
        );
        if (meta == null) return;

        if (currentRating <= 0 && meta.rating != null && meta.rating! > 0) {
          book['rating'] = meta.rating;
          changed = true;
        }
        if (currentPages <= 0 &&
            meta.totalPages != null &&
            meta.totalPages! > 0) {
          book['page'] = meta.totalPages;
          changed = true;
        }
      }),
    );

    if (changed && mounted) {
      setState(() {});
    }
  }

  Future<void> _addToLibrary(Map<String, dynamic> book) async {
    if (_saving) return;
    _saving = true;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final cover = book['cover'] as String?;
      final genre = (book['genre'] ?? '').toString();
      int? totalPages = int.tryParse('${book['page'] ?? ''}');
      double? rating =
          double.tryParse('${book['rating'] ?? book['average_rating'] ?? ''}');
      if (totalPages == null || totalPages <= 0 || rating == null || rating <= 0) {
        final meta = await BookService.fetchOpenLibraryMetadata(
          title: book['book_name']?.toString(),
          author: book['author']?.toString(),
          isbn: book['isbn']?.toString(),
        );
        if ((totalPages == null || totalPages <= 0) && meta?.totalPages != null) {
          totalPages = meta!.totalPages;
        }
        if ((rating == null || rating <= 0) && meta?.rating != null) {
          rating = meta!.rating;
        }
      }
      final publicationYear = int.tryParse('${book['tahun'] ?? ''}');
      final res = await http
          .post(
            Uri.parse('${AuthService.baseUrl}/library-books'),
            headers: await _headers(),
            body: jsonEncode({
              'title': book['book_name'],
              'author': book['author'] ?? 'Tidak diketahui',
              'status': 'Akan Dibaca (TBR)',
              if (totalPages != null && totalPages > 0) 'total_pages': totalPages,
              if (publicationYear != null) 'publication_year': publicationYear,
              if (rating != null && rating > 0) 'rating': rating,
              if (cover != null) 'cover_url': cover,
              if (genre.isNotEmpty) 'genres': [genre],
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 201) {
        throw Exception('Gagal menambahkan (${res.statusCode}).');
      }
      messenger.showSnackBar(
        SnackBar(content: Text('"${book['book_name']}" masuk ke Library.')),
      );
      if (mounted) await _load();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      _saving = false;
    }
  }

  void _showDetail(Map<String, dynamic> book) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${book['book_name']}'),
        content: Text(
          '${book['author'] ?? ''}\n\n'
          '${book['synopsis'] ?? 'Belum ada sinopsis.'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _cover(String? url, double width, double height) {
    final placeholder = Container(
      width: width,
      height: height,
      color: const Color(0xFFEDEDF0),
      child: const Icon(Icons.menu_book_outlined, color: _muted),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: url == null
          ? placeholder
          : Image.network(
              url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
            ),
    );
  }

  Widget _title(String text, double size) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontFamily: _serif,
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: _ink,
    ),
  );

  Widget _author(Map<String, dynamic> book) => Text(
    '${book['author'] ?? ''}',
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(color: _muted, fontSize: 12),
  );

  Widget _featured(Map<String, dynamic> book) {
    final genre = (book['genre'] ?? '').toString();
    final rating =
        double.tryParse('${book['rating'] ?? book['average_rating'] ?? 0}') ??
            0.0;
    final synopsis = (book['synopsis'] ?? '').toString().trim();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cover(book['cover'] as String?, 95, 140),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (genre.isNotEmpty)
                  Text(
                    genre,
                    style: const TextStyle(color: _muted, fontSize: 11),
                  ),
                _title('${book['book_name']}', 18),
                _author(book),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 15, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      rating > 0 ? rating.toStringAsFixed(1) : '0.0',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
                if (synopsis.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    synopsis,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      color: _muted,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _addToLibrary(book),
                        style: FilledButton.styleFrom(backgroundColor: _ink),
                        icon: const Icon(Icons.bookmark_add_outlined, size: 16),
                        label: const Text('+Library'),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _showDetail(book),
                      icon: const Icon(Icons.visibility_outlined, size: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(Map<String, dynamic> book) {
    final rating =
        double.tryParse('${book['rating'] ?? book['average_rating'] ?? 0}') ??
            0.0;
    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              _cover(book['cover'] as String?, 140, 170),
              Positioned(
                right: 6,
                top: 6,
                child: IconButton.filled(
                  onPressed: () => _addToLibrary(book),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _ink,
                  ),
                  icon: const Icon(Icons.add, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _title('${book['book_name']}', 14),
          _author(book),
          const SizedBox(height: 3),
          Row(
            children: [
              const Icon(Icons.star_rounded, size: 14, color: Colors.amber),
              const SizedBox(width: 3),
              Text(
                rating > 0 ? rating.toStringAsFixed(1) : '0.0',
                style: const TextStyle(fontSize: 11.5, color: _ink),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator(color: _ink)),
      );
    }
    if (_error != null) {
      return Column(
        children: [
          Text(_error!, textAlign: TextAlign.center),
          TextButton(onPressed: _load, child: const Text('Coba lagi')),
        ],
      );
    }
    if (_books.isEmpty) {
      return const Center(child: Text('Belum ada rekomendasi'));
    }

    final others = _books.skip(1).toList();
    return Column(
      children: [
        _featured(_books.first),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 22),
          SizedBox(
            height: 248,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: others.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => _card(others[i]),
            ),
          ),
        ],
      ],
    );
  }
}