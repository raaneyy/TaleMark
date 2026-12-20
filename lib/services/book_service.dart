import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'auth_services.dart';

typedef JsonMap = Map<String, dynamic>;

class OpenLibraryMetadata {
  final int? totalPages;
  final double? rating;

  const OpenLibraryMetadata({this.totalPages, this.rating});
}

class BookService {
  /// Searches the backend's Open Library proxy using the complete query.
  static Future<JsonMap> searchBooks(String query) =>
      _searchBooks(parameter: 'q', value: query);

  /// Looks up a scanned ISBN through the same backend Open Library proxy.
  static Future<JsonMap> searchBookByIsbn(String isbn) =>
      _searchBooks(parameter: 'isbn', value: isbn);

  static Future<JsonMap> _searchBooks({
    required String parameter,
    required String value,
  }) async {
    try {
      final uri = Uri.parse('${AuthService.baseUrl}/books/search')
          .replace(queryParameters: {parameter: value.trim()});
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));
      final body = jsonDecode(response.body) as JsonMap;

      if (response.statusCode == 200 && body['success'] == true) {
        final rawList = (body['data'] as List<dynamic>?) ?? [];
        final pagination = body['pagination'];
        final books = rawList.map((raw) {
          final book = JsonMap.from(raw as Map);
          final authors = book['authors'] ?? book['author_name'];
          final isbns = book['isbn'];

          return <String, dynamic>{
            'book_name': book['title'] ?? book['book_name'] ?? 'Tanpa Judul',
            'author': authors is List
                ? authors.join(', ')
                : (authors ?? 'Penulis Tidak Diketahui').toString(),
            'genre': book['genre'] ?? 'Buku',
            'tahun': book['first_publish_year'] ?? book['tahun'],
            'cover_url': book['cover_url'],
            'isbn': isbns is List && isbns.isNotEmpty ? isbns.first : isbns,
            'page': book['number_of_pages_median'] ??
                book['number_of_pages'] ??
                book['total_pages'] ??
                book['page'],
            'rating': book['rating'] ??
                book['ratings_average'] ??
                book['average_rating'] ??
                0,
          };
        }).toList();

        return {
          'success': true,
          'total': pagination is Map
              ? pagination['total'] ?? body['total'] ?? books.length
              : body['total'] ?? books.length,
          'data': books,
        };
      }

      return {
        'success': false,
        'status_code': response.statusCode,
        'message': body['message'] ?? 'Gagal mencari buku.',
        'data': <JsonMap>[],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat mencari buku: $e',
        'data': <JsonMap>[],
      };
    }
  }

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

  // Sesuaikan dengan route LibraryBookController di routes/api.php
static const libraryPath = '/library-books';

static Future<Map<String, String>?> _authHeaders() async {
  final token = await AuthService.getToken();
  if (token == null || token.isEmpty) return null;
  return {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };
}

static Future<JsonMap> getLibrary() async {
  try {
    final headers = await _authHeaders();
    if (headers == null) {
      return {'success': false, 'message': 'Silakan login terlebih dahulu.'};
    }
    final res = await http
        .get(Uri.parse('${AuthService.baseUrl}$libraryPath?per_page=100'),
            headers: headers)
        .timeout(const Duration(seconds: 10));
    final body = jsonDecode(res.body) as JsonMap;
    if (res.statusCode == 200 && body['success'] == true) return body;
    return {'success': false, 'message': body['message'] ?? 'Gagal memuat library.'};
  } catch (e) {
    return {'success': false, 'message': 'Tidak dapat terhubung ke server: $e'};
  }
}

static Future<bool> setLibraryFavorite(int id, bool value) async {
  try {
    final headers = await _authHeaders();
    if (headers == null) return false;
    final res = await http
        .patch(Uri.parse('${AuthService.baseUrl}$libraryPath/$id'),
            headers: headers, body: jsonEncode({'is_favorite': value}))
        .timeout(const Duration(seconds: 10));
    return res.statusCode == 200;
  } catch (_) {
    return false;
  }
}

static Future<JsonMap> deleteLibraryBook(int id) async {
  try {
    final headers = await _authHeaders();
    if (headers == null) {
      return {'success': false, 'message': 'Silakan login terlebih dahulu.'};
    }

    final response = await http
        .delete(
          Uri.parse('${AuthService.baseUrl}$libraryPath/$id'),
          headers: headers,
        )
        .timeout(const Duration(seconds: 10));
    final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    final body = decoded is Map ? JsonMap.from(decoded) : <String, dynamic>{};

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        body['success'] != false) {
      return {
        'success': true,
        'message': body['message'] ?? 'Buku berhasil dihapus dari library.',
      };
    }

    return {
      'success': false,
      'message':
          body['message']?.toString() ?? 'Gagal menghapus buku dari library.',
    };
  } catch (e) {
    return {
      'success': false,
      'message': 'Tidak dapat menghapus buku dari library: $e',
    };
  }
}

static Future<JsonMap> updateLibraryReadingState({
  required int id,
  String? status,
  int? currentPage,
  int? totalPages,
  double? rating,
  String? description,
}) async {
  if (status == null &&
      currentPage == null &&
      totalPages == null &&
      rating == null &&
      description == null) {
    return {'success': false, 'message': 'Tidak ada perubahan untuk disimpan.'};
  }

  try {
    final headers = await _authHeaders();
    if (headers == null) {
      return {'success': false, 'message': 'Silakan login terlebih dahulu.'};
    }

    final payload = <String, dynamic>{
      'status': ?status,
      'current_page': ?currentPage,
      'total_pages': ?totalPages,
      'rating': ?rating,
      'description': ?description,
    };
    final response = await http
        .patch(
          Uri.parse('${AuthService.baseUrl}$libraryPath/$id'),
          headers: headers,
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 10));
    final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    final body = decoded is Map ? JsonMap.from(decoded) : <String, dynamic>{};

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        body['success'] != false) {
      return {
        'success': true,
        'message': body['message'] ?? 'Perubahan berhasil disimpan.',
        'data': body['data'],
      };
    }

    String message = body['message']?.toString() ?? 'Gagal menyimpan perubahan buku.';
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) {
        message = first.first.toString();
      }
    }

    return {
      'success': false,
      'message': message,
    };
  } catch (e) {
    return {
      'success': false,
      'message': 'Tidak dapat menyimpan perubahan buku: $e',
    };
  }
}

static Future<JsonMap> addBookToLibrary({
  required String title,
  required String author,
  String? isbn,
  String? publisher,
  int? publicationYear,
  int? totalPages,
  String? language,
  List<String>? genres,
  String status = 'Sedang Dibaca',
  double? rating,
  String? description,
  String? coverUrl,
  File? coverImage,
}) async {
  try {
    final token = await AuthService.getToken();
    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'unauthorized': true,
        'message': 'Silakan login terlebih dahulu untuk menambahkan buku.',
      };
    }

    final uri = Uri.parse('${AuthService.baseUrl}$libraryPath');
    late http.Response res;

    if (coverImage != null) {
      final req = http.MultipartRequest('POST', uri)
        ..headers['Accept'] = 'application/json'
        ..headers['Authorization'] = 'Bearer $token'
        ..fields['title'] = title
        ..fields['author'] = author
        ..fields['status'] = status;

      if (isbn != null && isbn.trim().isNotEmpty) {
        req.fields['isbn'] = isbn.trim();
      }
      if (publisher != null && publisher.trim().isNotEmpty) {
        req.fields['publisher'] = publisher.trim();
      }
      if (publicationYear != null) {
        req.fields['publication_year'] = '$publicationYear';
      }
      if (totalPages != null) {
        req.fields['total_pages'] = '$totalPages';
      }
      if (language != null && language.trim().isNotEmpty) {
        req.fields['language'] = language.trim();
      }
      if (genres != null && genres.isNotEmpty) {
        for (int i = 0; i < genres.length; i++) {
          req.fields['genres[$i]'] = genres[i];
        }
      }
      if (rating != null && rating > 0) {
        req.fields['rating'] = '$rating';
      }
      if (description != null && description.trim().isNotEmpty) {
        req.fields['description'] = description.trim();
      }
      req.files.add(
        await http.MultipartFile.fromPath('cover_image', coverImage.path),
      );

      final streamed = await req.send().timeout(const Duration(seconds: 20));
      res = await http.Response.fromStream(streamed);
    } else {
      final payload = <String, dynamic>{
        'title': title,
        'author': author,
        'status': status,
      };
      if (isbn != null && isbn.trim().isNotEmpty) {
        payload['isbn'] = isbn.trim();
      }
      if (publisher != null && publisher.trim().isNotEmpty) {
        payload['publisher'] = publisher.trim();
      }
      if (publicationYear != null) {
        payload['publication_year'] = publicationYear;
      }
      if (totalPages != null) {
        payload['total_pages'] = totalPages;
      }
      if (language != null && language.trim().isNotEmpty) {
        payload['language'] = language.trim();
      }
      if (genres != null && genres.isNotEmpty) {
        payload['genres'] = genres;
      }
      if (rating != null && rating > 0) {
        payload['rating'] = rating;
      }
      if (description != null && description.trim().isNotEmpty) {
        payload['description'] = description.trim();
      }
      if (coverUrl != null && coverUrl.trim().isNotEmpty) {
        payload['cover_url'] = coverUrl.trim();
      }

      res = await http
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 15));
    }

    final body = jsonDecode(res.body) as JsonMap;
    if ((res.statusCode == 200 || res.statusCode == 201) &&
        body['success'] == true) {
      return {
        'success': true,
        'message': body['message'] ?? 'Buku berhasil ditambahkan ke library.',
        'data': body['data'],
      };
    }

    String message = body['message']?.toString() ?? 'Gagal menambahkan buku.';
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) {
        message = first.first.toString();
      }
    }

    return {'success': false, 'message': message};
  } catch (e) {
    return {
      'success': false,
      'message': 'Tidak dapat terhubung ke server: $e',
    };
  }
}

  static final Map<String, OpenLibraryMetadata> _olCache = {};

  /// Mengambil metadata buku (total halaman & rating) dari Open Library API
  /// dengan cache di memori agar tidak memanggil endpoint berulang kali.
  static Future<OpenLibraryMetadata?> fetchOpenLibraryMetadata({
    String? title,
    String? author,
    String? isbn,
  }) async {
    final cleanIsbn = isbn?.replaceAll(RegExp(r'[\s-]'), '').trim() ?? '';
    final cleanTitle = title?.trim() ?? '';
    final cleanAuthor = author?.trim() ?? '';
    final cacheKey = cleanIsbn.isNotEmpty
        ? 'isbn:$cleanIsbn'
        : '${cleanTitle.toLowerCase()}|${cleanAuthor.toLowerCase()}';

    if (cacheKey == '|' || cacheKey.isEmpty) return null;
    if (_olCache.containsKey(cacheKey)) return _olCache[cacheKey];

    int? totalPages;
    double? rating;

    if (cleanIsbn.isNotEmpty) {
      try {
        final uri = Uri.parse(
          'https://openlibrary.org/api/books?bibkeys=ISBN:$cleanIsbn&format=json&jscmd=data',
        );
        final res = await http
            .get(uri, headers: {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 6));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          if (data is Map && data['ISBN:$cleanIsbn'] is Map) {
            final pages = int.tryParse(
              '${data['ISBN:$cleanIsbn']['number_of_pages'] ?? ''}',
            );
            if (pages != null && pages > 0) totalPages = pages;
          }
        }
      } catch (_) {}
    }

    if (cleanTitle.isNotEmpty && (totalPages == null || rating == null)) {
      final validAuthor = cleanAuthor.isNotEmpty &&
          cleanAuthor != '-' &&
          !cleanAuthor.toLowerCase().contains('tidak diketahui');

      try {
        final params = <String, String>{
          'title': cleanTitle,
          if (validAuthor) 'author': cleanAuthor,
          'limit': '5',
          'fields': 'title,author_name,number_of_pages_median,ratings_average',
        };
        final uri = Uri.https('openlibrary.org', '/search.json', params);
        final res = await http
            .get(uri, headers: {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 8));
        if (res.statusCode == 200) {
          final body = jsonDecode(res.body);
          final docs = body is Map ? body['docs'] : null;
          if (docs is List) {
            final targetTitle = cleanTitle.toLowerCase();
            int? firstValidPages;
            double? firstValidRating;

            for (final raw in docs) {
              if (raw is! Map) continue;
              final docTitle = '${raw['title'] ?? ''}'.trim().toLowerCase();
              final pages = int.tryParse(
                '${raw['number_of_pages_median'] ?? ''}',
              );
              final avgRating = double.tryParse(
                '${raw['ratings_average'] ?? ''}',
              );

              if (pages != null && pages > 0) {
                firstValidPages ??= pages;
                if (docTitle == targetTitle && totalPages == null) {
                  totalPages = pages;
                }
              }
              if (avgRating != null && avgRating > 0) {
                firstValidRating ??= avgRating;
                if (docTitle == targetTitle && rating == null) {
                  rating = avgRating;
                }
              }
              if (totalPages != null && rating != null) break;
            }

            totalPages ??= firstValidPages;
            rating ??= firstValidRating;
          }
        }
      } catch (_) {}
    }

    if (totalPages == null && rating == null) return null;

    final meta = OpenLibraryMetadata(totalPages: totalPages, rating: rating);
    _olCache[cacheKey] = meta;
    return meta;
  }

  /// Mengambil estimasi total halaman buku langsung dari Open Library API.
  static Future<int?> fetchTotalPagesFromOpenLibrary({
    String? title,
    String? author,
    String? isbn,
  }) async {
    final meta = await fetchOpenLibraryMetadata(
      title: title,
      author: author,
      isbn: isbn,
    );
    return meta?.totalPages;
  }

  static final Map<String, String> _olDescriptionCache = {};

  static String? _parseOlDescription(dynamic raw) {
    if (raw is String) {
      final text = raw.trim();
      return text.isNotEmpty ? text : null;
    }
    if (raw is Map && raw['value'] is String) {
      final text = (raw['value'] as String).trim();
      return text.isNotEmpty ? text : null;
    }
    return null;
  }

  /// Mengambil sinopsis/deskripsi buku dari Open Library Works API.
  static Future<String?> fetchDescriptionFromOpenLibrary({
    String? title,
    String? author,
    String? isbn,
  }) async {
    final cleanIsbn = isbn?.replaceAll(RegExp(r'[\s-]'), '').trim() ?? '';
    final cleanTitle = title?.trim() ?? '';
    final cleanAuthor = author?.trim() ?? '';
    final cacheKey = cleanIsbn.isNotEmpty
        ? 'isbn:$cleanIsbn'
        : '${cleanTitle.toLowerCase()}|${cleanAuthor.toLowerCase()}';

    if (cacheKey == '|' || cacheKey.isEmpty) return null;
    if (_olDescriptionCache.containsKey(cacheKey)) {
      return _olDescriptionCache[cacheKey];
    }

    final validAuthor = cleanAuthor.isNotEmpty &&
        cleanAuthor != '-' &&
        !cleanAuthor.toLowerCase().contains('tidak diketahui');

    final workKeys = <String>[];

    if (cleanIsbn.isNotEmpty) {
      try {
        final uri = Uri.parse(
          'https://openlibrary.org/isbn/$cleanIsbn.json',
        );
        final res = await http
            .get(uri, headers: {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 6));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          if (data is Map) {
            final directDesc = _parseOlDescription(data['description']);
            if (directDesc != null) {
              _olDescriptionCache[cacheKey] = directDesc;
              return directDesc;
            }
            final works = data['works'];
            if (works is List) {
              for (final w in works) {
                if (w is Map && w['key'] is String) {
                  workKeys.add(w['key'] as String);
                }
              }
            }
          }
        }
      } catch (_) {}
    }

    if (workKeys.isEmpty && cleanTitle.isNotEmpty) {
      try {
        final params = <String, String>{
          'title': cleanTitle,
          if (validAuthor) 'author': cleanAuthor,
          'limit': '5',
          'fields': 'key,title',
        };
        final uri = Uri.https('openlibrary.org', '/search.json', params);
        final res = await http
            .get(uri, headers: {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 8));
        if (res.statusCode == 200) {
          final body = jsonDecode(res.body);
          final docs = body is Map ? body['docs'] : null;
          if (docs is List) {
            final targetTitle = cleanTitle.toLowerCase();
            final exactKeys = <String>[];
            final otherKeys = <String>[];
            for (final raw in docs) {
              if (raw is! Map || raw['key'] is! String) continue;
              final key = raw['key'] as String;
              final docTitle = '${raw['title'] ?? ''}'.trim().toLowerCase();
              if (docTitle == targetTitle) {
                exactKeys.add(key);
              } else {
                otherKeys.add(key);
              }
            }
            workKeys.addAll(exactKeys);
            workKeys.addAll(otherKeys);
          }
        }
      } catch (_) {}
    }

    for (final key in workKeys.take(3)) {
      if (!key.startsWith('/works/')) continue;
      try {
        final uri = Uri.parse('https://openlibrary.org$key.json');
        final res = await http
            .get(uri, headers: {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 6));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          if (data is Map) {
            final desc = _parseOlDescription(data['description']);
            if (desc != null) {
              _olDescriptionCache[cacheKey] = desc;
              return desc;
            }
          }
        }
      } catch (_) {}
    }

    return null;
  }

  /// Mengambil daftar buku trending (paling banyak dibaca pengguna)
  static Future<JsonMap> getTrendingBooks() async {
    try {
      final headers = await _authHeaders();
      if (headers == null) {
        return {'success': false, 'data': <JsonMap>[]};
      }
      final res = await http
          .get(
            Uri.parse('${AuthService.baseUrl}/books/trending'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));
      final body = jsonDecode(res.body) as JsonMap;
      if (res.statusCode == 200 && body['success'] == true) {
        return {
          'success': true,
          'data': (body['data'] as List<dynamic>? ?? [])
              .map((e) => JsonMap.from(e as Map))
              .toList(),
        };
      }
      return {'success': false, 'data': <JsonMap>[]};
    } catch (_) {
      return {'success': false, 'data': <JsonMap>[]};
    }
  }
}
