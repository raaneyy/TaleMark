import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_services.dart';

typedef JsonMap = Map<String, dynamic>;

class BookService {
  /// F009: Mengambil daftar buku dari Laravel dengan filter genre, negara, tahun, dan pencarian
  static Future<JsonMap> getBooks({
    String? genre,
    String? country,
    String? year,
    String? search,
  }) async {
    try {
      final queryParams = <String, String>{};

      if (genre != null && genre.isNotEmpty && genre != 'All') {
        queryParams['genre'] = genre;
      }
      if (country != null && country.isNotEmpty && country != 'All') {
        queryParams['country'] = country;
      }
      if (year != null && year.isNotEmpty && year != 'All') {
        queryParams['year'] = year;
      }
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }

      final baseUri = Uri.parse('${AuthService.baseUrl}/books');
      final uri = queryParams.isEmpty
          ? baseUri
          : baseUri.replace(queryParameters: queryParams);

      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));

      final body = jsonDecode(response.body) as JsonMap;

      if (response.statusCode == 200 && body['success'] == true) {
        final rawList = (body['data'] as List<dynamic>?) ?? [];
        final books = rawList
            .map((item) => JsonMap.from(item as Map))
            .toList();

        return {
          'success': true,
          'total': body['total'] ?? books.length,
          'data': books,
        };
      }

      return {
        'success': false,
        'message': body['message'] ?? 'Gagal memuat daftar buku.',
        'data': <JsonMap>[],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server: $e',
        'data': <JsonMap>[],
      };
    }
  }

  /// Mengambil pilihan unik Genre, Negara, dan Tahun dari database untuk menu filter
  static Future<JsonMap> getFilterOptions() async {
    try {
      final uri = Uri.parse('${AuthService.baseUrl}/books/filters');

      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));

      final body = jsonDecode(response.body) as JsonMap;

      if (response.statusCode == 200 && body['success'] == true) {
        final genres = ((body['genres'] as List<dynamic>?) ?? [])
            .map((e) => e.toString())
            .toList();
        final countries = ((body['countries'] as List<dynamic>?) ?? [])
            .map((e) => e.toString())
            .toList();
        final years = ((body['years'] as List<dynamic>?) ?? [])
            .map((e) => e.toString())
            .toList();

        return {
          'success': true,
          'genres': genres,
          'countries': countries,
          'years': years,
        };
      }

      return {
        'success': false,
        'genres': <String>[],
        'countries': <String>[],
        'years': <String>[],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal memuat opsi filter: $e',
        'genres': <String>[],
        'countries': <String>[],
        'years': <String>[],
      };
    }
  }

  /// F010: Mengambil daftar buku favorit pengguna yang sedang login
  static Future<JsonMap> getFavorites() async {
    try {
      final token = await AuthService.getToken();
      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'unauthorized': true,
          'message': 'Silakan login terlebih dahulu untuk melihat buku favorit.',
          'favorite_ids': <int>[],
          'data': <JsonMap>[],
        };
      }

      final uri = Uri.parse('${AuthService.baseUrl}/favorites');
      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      final body = jsonDecode(response.body) as JsonMap;

      if (response.statusCode == 200 && body['success'] == true) {
        final rawList = (body['data'] as List<dynamic>?) ?? [];
        final books = rawList
            .map((item) => JsonMap.from(item as Map))
            .toList();

        final rawIds = (body['favorite_ids'] as List<dynamic>?) ?? [];
        final favoriteIds = rawIds
            .map((e) => int.tryParse(e.toString()) ?? 0)
            .where((id) => id > 0)
            .toList();

        return {
          'success': true,
          'favorite_ids': favoriteIds,
          'data': books,
        };
      }

      return {
        'success': false,
        'unauthorized': response.statusCode == 401,
        'message': body['message'] ?? 'Gagal memuat buku favorit.',
        'favorite_ids': <int>[],
        'data': <JsonMap>[],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server: $e',
        'favorite_ids': <int>[],
        'data': <JsonMap>[],
      };
    }
  }

  /// F010: Menambah atau menghapus status favorit buku di server
  static Future<JsonMap> toggleFavorite(int idBuku) async {
    try {
      final token = await AuthService.getToken();
      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'unauthorized': true,
          'message': 'Silakan login terlebih dahulu untuk menandai buku favorit.',
        };
      }

      final uri = Uri.parse('${AuthService.baseUrl}/favorites/toggle');
      final response = await http
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'id_buku': idBuku}),
          )
          .timeout(const Duration(seconds: 10));

      final body = jsonDecode(response.body) as JsonMap;

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          body['success'] == true) {
        return {
          'success': true,
          'is_favorite': body['is_favorite'] == true,
          'message': body['message'] ?? 'Status favorit diperbarui.',
        };
      }

      return {
        'success': false,
        'unauthorized': response.statusCode == 401,
        'message': body['message'] ?? 'Gagal memperbarui buku favorit.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server: $e',
      };
    }
  }
    /// F015: Mengambil daftar ulasan sebuah buku
  static Future<JsonMap> getReviews(int idBuku) async {
    try {
      final token = await AuthService.getToken();
      final headers = <String, String>{'Accept': 'application/json'};
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http
          .get(Uri.parse('${AuthService.baseUrl}/books/$idBuku/reviews'),
              headers: headers)
          .timeout(const Duration(seconds: 10));

      final body = jsonDecode(response.body) as JsonMap;

      if (response.statusCode == 200 && body['success'] == true) {
        final list = ((body['data'] as List<dynamic>?) ?? [])
            .map((e) => JsonMap.from(e as Map))
            .toList();
        return {
          'success': true,
          'average_rating': body['average_rating'] ?? 0,
          'my_review': body['my_review'],
          'data': list,
        };
      }
      return {'success': false, 'message': body['message'] ?? 'Gagal memuat ulasan.', 'data': <JsonMap>[]};
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server: $e', 'data': <JsonMap>[]};
    }
  }

  /// F015: Menyimpan ulasan (baru atau perbarui)
  static Future<JsonMap> saveReview({
    required int idBuku,
    required int rating,
    required String review,
  }) async {
    try {
      final token = await AuthService.getToken();
      if (token == null || token.isEmpty) {
        return {'success': false, 'unauthorized': true, 'message': 'Silakan login terlebih dahulu untuk memberi ulasan.'};
      }

      final response = await http
          .post(
            Uri.parse('${AuthService.baseUrl}/books/$idBuku/reviews'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'rating': rating, 'review': review}),
          )
          .timeout(const Duration(seconds: 10));

      final body = jsonDecode(response.body) as JsonMap;

      if ((response.statusCode == 200 || response.statusCode == 201) && body['success'] == true) {
        return {'success': true, 'message': body['message'] ?? 'Ulasan tersimpan.'};
      }
      return {'success': false, 'message': body['message'] ?? 'Gagal menyimpan ulasan.'};
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server: $e'};
    }
  }

  /// F015: Menghapus ulasan milik sendiri
  static Future<JsonMap> deleteReview(int idReview) async {
    try {
      final token = await AuthService.getToken();
      if (token == null || token.isEmpty) {
        return {'success': false, 'unauthorized': true, 'message': 'Silakan login terlebih dahulu.'};
      }

      final response = await http
          .delete(
            Uri.parse('${AuthService.baseUrl}/reviews/$idReview'),
            headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 10));

      final body = jsonDecode(response.body) as JsonMap;
      return {
        'success': response.statusCode == 200 && body['success'] == true,
        'message': body['message'] ?? 'Gagal menghapus ulasan.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server: $e'};
    }
  }
}