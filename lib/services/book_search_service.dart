import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'auth_services.dart';

class BookSearchResult {
  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final String? coverUrl;

  const BookSearchResult({
    required this.title,
    required this.authors,
    this.firstPublishYear,
    this.coverUrl,
  });

  factory BookSearchResult.fromJson(Map<String, dynamic> json) {
    final title = json['title'];
    final authors = json['authors'];
    if (title is! String || authors is! List) {
      throw const FormatException('Data buku dari server tidak valid.');
    }

    final year = json['first_publish_year'];
    final coverUrl = json['cover_url'];
    return BookSearchResult(
      title: title,
      authors: authors.whereType<String>().toList(),
      firstPublishYear: year is num ? year.toInt() : null,
      coverUrl: coverUrl is String ? coverUrl : null,
    );
  }
}

class BookSearchPage {
  final List<BookSearchResult> books;
  final int page;
  final int perPage;
  final int total;

  const BookSearchPage({
    required this.books,
    required this.page,
    required this.perPage,
    required this.total,
  });

  bool get hasMore => page * perPage < total;
}

class BookSearchService {
  static Future<BookSearchPage> search(String query, {int page = 1}) async {
    final uri = Uri.parse(
      '${AuthService.baseUrl}/books/search',
    ).replace(queryParameters: {'q': query, 'page': '$page', 'per_page': '20'});

    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format respon tidak valid dari server.');
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          decoded['message']?.toString() ??
              'Pencarian buku gagal (${response.statusCode}).',
        );
      }

      final data = decoded['data'];
      final pagination = decoded['pagination'];
      if (data is! List || pagination is! Map<String, dynamic>) {
        throw const FormatException('Format hasil pencarian tidak valid.');
      }

      final books = data.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Data buku dari server tidak valid.');
        }
        return BookSearchResult.fromJson(item);
      }).toList();

      final currentPage = pagination['page'];
      final perPage = pagination['per_page'];
      final total = pagination['total'];
      if (currentPage is! num || perPage is! num || total is! num) {
        throw const FormatException('Info halaman pencarian tidak valid.');
      }

      return BookSearchPage(
        books: books,
        page: currentPage.toInt(),
        perPage: perPage.toInt(),
        total: total.toInt(),
      );
    } on SocketException {
      throw Exception(
        'Tidak dapat terhubung ke server (${AuthService.baseUrl}).',
      );
    } on http.ClientException {
      throw Exception('Gagal menghubungi server. Periksa koneksi jaringan.');
    } on TimeoutException {
      throw Exception('Pencarian buku melewati batas waktu. Coba lagi.');
    } on FormatException catch (error) {
      throw Exception(error.message);
    }
  }
}
