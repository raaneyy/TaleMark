import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'auth_services.dart';

class LibraryBookRecord {
  final int id;
  final String? status;
  final int totalPages;
  final int currentPage;
  final double? rating;
  final List<Map<String, String>> quotes;

  const LibraryBookRecord({
    required this.id,
    required this.status,
    required this.totalPages,
    required this.currentPage,
    required this.rating,
    required this.quotes,
  });

  factory LibraryBookRecord.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final totalPages = json['total_pages'];
    final currentPage = json['current_page'];
    final rating = json['rating'];
    final rawQuotes = json['quotes'];
    if (id is! num || totalPages is! num || currentPage is! num) {
      throw const FormatException('Data buku dari server tidak valid.');
    }

    final quotes = <Map<String, String>>[];
    if (rawQuotes is List) {
      for (final quote in rawQuotes) {
        if (quote is Map<String, dynamic> &&
            quote['label'] is String &&
            quote['text'] is String) {
          quotes.add({
            'label': quote['label'] as String,
            'text': quote['text'] as String,
          });
        }
      }
    }

    return LibraryBookRecord(
      id: id.toInt(),
      status: json['status'] is String ? json['status'] as String : null,
      totalPages: totalPages.toInt(),
      currentPage: currentPage.toInt(),
      rating: rating is num ? rating.toDouble() : null,
      quotes: quotes,
    );
  }
}

class LibraryBookService {
  static Future<LibraryBookRecord?> findBook({
    required String title,
    required String author,
  }) async {
    final token = await _requireToken();
    var page = 1;
    var lastPage = 1;
    LibraryBookRecord? match;

    do {
      final response = await _send(
        'GET',
        Uri.parse('${AuthService.baseUrl}/library')
            .replace(queryParameters: {'page': '$page', 'per_page': '100'}),
        token: token,
      );
      final data = response['data'];
      final pagination = response['pagination'];
      if (data is! List || pagination is! Map<String, dynamic>) {
        throw const FormatException('Format data library tidak valid.');
      }

      for (final item in data) {
        if (item is Map<String, dynamic> &&
            _normalize(item['title']) == _normalize(title) &&
            _normalize(item['author']) == _normalize(author)) {
          final record = LibraryBookRecord.fromJson(item);
          if (match != null && match.id != record.id) {
            throw Exception(
              'Ada beberapa buku dengan judul dan penulis yang sama di library.',
            );
          }
          match = record;
        }
      }

      final lastPageValue = pagination['last_page'];
      if (lastPageValue is! num) {
        throw const FormatException('Info halaman library tidak valid.');
      }
      lastPage = lastPageValue.toInt();
      page++;
    } while (page <= lastPage);

    return match;
  }

  static Future<LibraryBookRecord> saveBook({
    required int? id,
    required Map<String, dynamic> data,
  }) async {
    final token = await _requireToken();
    final response = await _send(
      id == null ? 'POST' : 'PATCH',
      id == null
          ? Uri.parse('${AuthService.baseUrl}/library')
          : Uri.parse('${AuthService.baseUrl}/library/$id'),
      token: token,
      body: data,
    );
    final record = response['data'];
    if (record is! Map<String, dynamic>) {
      throw const FormatException('Format data buku tersimpan tidak valid.');
    }
    return LibraryBookRecord.fromJson(record);
  }

  static Future<String> _requireToken() async {
    final token = await AuthService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Sesi login berakhir. Silakan masuk kembali.');
    }
    return token;
  }

  static Future<Map<String, dynamic>> _send(
    String method,
    Uri uri, {
    required String token,
    Map<String, dynamic>? body,
  }) async {
    try {
      final headers = {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
        if (body != null) 'Content-Type': 'application/json',
      };
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);

      final streamed = await request.send().timeout(
        const Duration(seconds: 15),
      );
      final response = await http.Response.fromStream(streamed);
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format respon tidak valid dari server.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(_errorMessage(decoded, response.statusCode));
      }
      return decoded;
    } on SocketException {
      throw Exception(
        'Tidak dapat terhubung ke server (${AuthService.baseUrl}).',
      );
    } on http.ClientException {
      throw Exception('Gagal menghubungi server. Periksa koneksi jaringan.');
    } on TimeoutException {
      throw Exception('Koneksi ke server melewati batas waktu. Coba lagi.');
    } on FormatException catch (error) {
      throw Exception(error.message);
    }
  }

  static String _errorMessage(Map<String, dynamic> response, int statusCode) {
    final errors = response['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final firstError = errors.values.first;
      if (firstError is List && firstError.isNotEmpty) {
        return firstError.first.toString();
      }
      if (firstError is String) return firstError;
    }
    return response['message']?.toString() ??
        'Permintaan library gagal ($statusCode).';
  }

  static String _normalize(Object? value) =>
      value is String ? value.trim().toLowerCase() : '';
}
