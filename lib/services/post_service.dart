import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'auth_services.dart';

class PostService {
  // Mengambil alamat server otomatis dari AuthService agar tidak perlu ganti IP di banyak tempat
  static String get _baseUrl => AuthService.baseUrl;

  // Mengambil header standar berisi token login (Sanctum)
  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Kamu belum login. Silakan login terlebih dahulu.');
    }
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// ngambil daftar postingan (Feed) dari Laravel
  static Future<List<Map<String, dynamic>>> getPosts() async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .get(Uri.parse('$_baseUrl/posts'), headers: headers)
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        final List list = data['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      throw Exception(data['message'] ?? 'Gagal memuat unggahan.');
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server ($_baseUrl).');
    } on TimeoutException {
      throw Exception('Koneksi ke server waktu habis (timeout).');
    }
  }

  /// nambahin postingan baru ke Laravel
  /// membuat unggahan baru (opsional disertai buku terkait dari sumber resmi)
  static Future<String> createPost({
    required String caption,
    String postStatus = 'public',
    int? libraryBookId,
    int? idBuku,
    String? bookSource,
    String? bookTitle,
    String? bookAuthor,
    String? bookCoverUrl,
    String? bookYear,
    String? bookPage,
    String? bookGenre,
    int? bookTotalPages,
    String? bookIsbn,
  }) async {
    try {
      final headers = await _getHeaders();
      final body = <String, dynamic>{
        'caption': caption,
        'post_status': postStatus,
      };
      if (libraryBookId != null) body['library_book_id'] = libraryBookId;
      if (idBuku != null) body['id_buku'] = idBuku;
      if (bookSource != null && bookSource.trim().isNotEmpty) {
        body['book_source'] = bookSource.trim();
      }
      if (bookTitle != null && bookTitle.trim().isNotEmpty) {
        body['book_title'] = bookTitle.trim();
      }
      if (bookAuthor != null && bookAuthor.trim().isNotEmpty) {
        body['book_author'] = bookAuthor.trim();
      }
      if (bookCoverUrl != null && bookCoverUrl.trim().isNotEmpty) {
        body['book_cover_url'] = bookCoverUrl.trim();
      }
      if (bookYear != null && bookYear.trim().isNotEmpty) {
        body['book_year'] = bookYear.trim();
      }
      if (bookPage != null && bookPage.trim().isNotEmpty) {
        body['book_page'] = bookPage.trim();
      }
      if (bookGenre != null && bookGenre.trim().isNotEmpty) {
        body['book_genre'] = bookGenre.trim();
      }
      if (bookTotalPages != null && bookTotalPages > 0) {
        body['book_total_pages'] = bookTotalPages;
      }
      if (bookIsbn != null && bookIsbn.trim().isNotEmpty) {
        body['book_isbn'] = bookIsbn.trim();
      }

      final response = await http
          .post(
            Uri.parse('$_baseUrl/posts'),
            headers: {...headers, 'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          data['success'] == true) {
        return data['message']?.toString() ?? 'Unggahan berhasil dibagikan!';
      }

      throw Exception(
        data['message']?.toString() ?? 'Gagal membagikan unggahan.',
      );
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// ngubah postingan diri sendiri
  /// mengubah unggahan milik sendiri (termasuk mengganti atau melepas buku terkait)
  static Future<String> updatePost({
    required int idPost,
    required String caption,
    String postStatus = 'public',
    bool clearBook = false,
    int? libraryBookId,
    int? idBuku,
    String? bookSource,
    String? bookTitle,
    String? bookAuthor,
    String? bookCoverUrl,
    String? bookYear,
    String? bookPage,
    String? bookGenre,
    int? bookTotalPages,
    String? bookIsbn,
  }) async {
    try {
      final headers = await _getHeaders();
      final body = <String, dynamic>{
        'caption': caption,
        'post_status': postStatus,
      };

      final hasNewBook = (bookSource != null && bookSource.trim().isNotEmpty) ||
          libraryBookId != null ||
          idBuku != null ||
          (bookTitle != null && bookTitle.trim().isNotEmpty);

      if (clearBook) {
        body['clear_book'] = true;
      } else if (hasNewBook) {
        if (libraryBookId != null) body['library_book_id'] = libraryBookId;
        if (idBuku != null) body['id_buku'] = idBuku;
        if (bookSource != null && bookSource.trim().isNotEmpty) {
          body['book_source'] = bookSource.trim();
        }
        if (bookTitle != null && bookTitle.trim().isNotEmpty) {
          body['book_title'] = bookTitle.trim();
        }
        if (bookAuthor != null && bookAuthor.trim().isNotEmpty) {
          body['book_author'] = bookAuthor.trim();
        }
        if (bookCoverUrl != null && bookCoverUrl.trim().isNotEmpty) {
          body['book_cover_url'] = bookCoverUrl.trim();
        }
        if (bookYear != null && bookYear.trim().isNotEmpty) {
          body['book_year'] = bookYear.trim();
        }
        if (bookPage != null && bookPage.trim().isNotEmpty) {
          body['book_page'] = bookPage.trim();
        }
        if (bookGenre != null && bookGenre.trim().isNotEmpty) {
          body['book_genre'] = bookGenre.trim();
        }
        if (bookTotalPages != null && bookTotalPages > 0) {
          body['book_total_pages'] = bookTotalPages;
        }
        if (bookIsbn != null && bookIsbn.trim().isNotEmpty) {
          body['book_isbn'] = bookIsbn.trim();
        }
      }

      final response = await http
          .put(
            Uri.parse('$_baseUrl/posts/$idPost'),
            headers: {...headers, 'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if (response.statusCode == 200 && data['success'] == true) {
        return data['message']?.toString() ?? 'Unggahan berhasil diperbarui!';
      }

      throw Exception(
        data['message']?.toString() ?? 'Gagal memperbarui unggahan.',
      );
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// hapus postingan diri sendiri
  static Future<String> deletePost(int idPost) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .delete(Uri.parse('$_baseUrl/posts/$idPost'), headers: headers)
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data['message']?.toString() ?? 'Unggahan berhasil dihapus.';
      }
      throw Exception(data['message'] ?? 'Gagal menghapus unggahan.');
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server ($_baseUrl).');
    } on TimeoutException {
      throw Exception('Koneksi ke server waktu habis (timeout).');
    }
  }
  
  /// mengambil daftar komentar dari sebuah postingan
  static Future<List<Map<String, dynamic>>> getComments(int idPost) async {   
    try {
      final headers = await _getHeaders();
      final response = await http
          .get(Uri.parse('$_baseUrl/posts/$idPost/comments'), headers: headers)
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        final List list = data['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      throw Exception(data['message'] ?? 'Gagal memuat komentar.');
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server ($_baseUrl).');
    } on TimeoutException {
      throw Exception('Koneksi ke server waktu habis (timeout).');
    }
  }

  /// mengirim komentar baru ke sebuah postingan
  static Future<String> addComment({
    required int idPost,
    required String comment,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .post(
            Uri.parse('$_baseUrl/posts/$idPost/comments'),
            headers: headers,
            body: jsonEncode({'comment': comment}),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 && data['success'] == true) {
        return data['message']?.toString() ?? 'Komentar berhasil dikirim!';
      }
      throw Exception(data['message'] ?? 'Gagal mengirim komentar.');
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server ($_baseUrl).');
    } on TimeoutException {
      throw Exception('Koneksi ke server waktu habis (timeout).');
    }
  }

  /// mengirim balasan pada sebuah komentar
  static Future<String> replyComment({
    required int idKomentar,
    required String reply,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .post(
            Uri.parse('$_baseUrl/comments/$idKomentar/reply'),
            headers: headers,
            body: jsonEncode({'reply': reply}),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data['message']?.toString() ?? 'Balasan berhasil dikirim!';
      }
      throw Exception(data['message'] ?? 'Gagal mengirim balasan.');
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server ($_baseUrl).');
    } on TimeoutException {
      throw Exception('Koneksi ke server waktu habis (timeout).');
    }
  }

  /// menghapus komentar milik sendiri
  static Future<String> deleteComment(int idKomentar) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .delete(Uri.parse('$_baseUrl/comments/$idKomentar'), headers: headers)
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data['message']?.toString() ?? 'Komentar berhasil dihapus.';
      }
      throw Exception(data['message'] ?? 'Gagal menghapus komentar.');
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server ($_baseUrl).');
    } on TimeoutException {
      throw Exception('Koneksi ke server waktu habis (timeout).');
    }
  }

  /// menyukai atau membatalkan suka pada komentar utama / balasan
  static Future<Map<String, dynamic>> toggleCommentLike({
    required int idKomentar,
    int replyIndex = -1,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .post(
            Uri.parse('$_baseUrl/comments/$idKomentar/like'),
            headers: headers,
            body: jsonEncode({'reply_index': replyIndex}),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'liked': data['liked'] == true,
          'likes_count': (data['likes_count'] as num?)?.toInt() ?? 0,
        };
      }
      throw Exception(data['message'] ?? 'Gagal memperbarui suka komentar.');
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server ($_baseUrl).');
    } on TimeoutException {
      throw Exception('Koneksi ke server waktu habis (timeout).');
    }
  }

  
  /// menyukai atau membatalkan suka pada postingan utama
  static Future<Map<String, dynamic>> togglePostLike(int idPost) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .post(Uri.parse('$_baseUrl/posts/$idPost/like'), headers: headers)
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'liked': data['liked'] == true,
          'likes_count': (data['likes_count'] as num?)?.toInt() ?? 0,
        };
      }
      throw Exception(data['message'] ?? 'Gagal memperbarui suka unggahan.');
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server ($_baseUrl).');
    } on TimeoutException {
      throw Exception('Koneksi ke server waktu habis (timeout).');
    }
  }

  /// menghapus satu balasan komentar milik sendiri
  static Future<String> deleteReply({
    required int idKomentar,
    required int replyIndex,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .delete(
            Uri.parse('$_baseUrl/comments/$idKomentar/reply/$replyIndex'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data['message']?.toString() ?? 'Balasan komentar berhasil dihapus.';
      }
      throw Exception(data['message'] ?? 'Gagal menghapus balasan komentar.');
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server ($_baseUrl).');
    } on TimeoutException {
      throw Exception('Koneksi ke server waktu habis (timeout).');
    }
  }

  /// melaporkan postingan milik pengguna lain ke backend
  static Future<Map<String, dynamic>> reportPost({
    required int idPost,
    required String reason,
    String? detail,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .post(
            Uri.parse('$_baseUrl/posts/$idPost/report'),
            headers: headers,
            body: jsonEncode({
              'reason': reason,
              if (detail != null && detail.trim().isNotEmpty)
                'detail': detail.trim(),
            }),
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if (response.statusCode == 201 && data['success'] == true) {
        final payload = (data['data'] is Map)
            ? Map<String, dynamic>.from(data['data'] as Map)
            : <String, dynamic>{};
        return {
          'message': data['message']?.toString() ??
              'Postingan berhasil dilaporkan. Terima kasih telah menjaga komunitas TaleMark.',
          'status_laporan': payload['status_laporan']?.toString() ?? 'baru',
        };
      }

      if (response.statusCode == 409) {
        throw Exception(
          data['message']?.toString() ?? 'Kamu sudah melaporkan postingan ini.',
        );
      }

      if (response.statusCode == 404) {
        throw Exception(
          data['message']?.toString() ??
              'Postingan ini sudah tidak ada atau telah dihapus.',
        );
      }

if (response.statusCode == 429) {
  throw Exception('Terlalu banyak percobaan. Coba lagi sebentar lagi.');
}

      throw Exception(data['message']?.toString() ?? 'Gagal mengirim laporan.');
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// mengambil daftar unggahan Feed beserta penanda apakah Feed kosong karena blokir
  static Future<Map<String, dynamic>> getFeed() async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .get(Uri.parse('$_baseUrl/posts'), headers: headers)
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        final List list = data['data'] ?? [];
        final posts =
            list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        return {
          'posts': posts,
          'hidden_by_block': data['hidden_by_block'] == true,
        };
      }
      throw Exception(data['message'] ?? 'Gagal memuat unggahan.');
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server ($_baseUrl).');
    } on TimeoutException {
      throw Exception('Koneksi ke server waktu habis (timeout).');
    }
  }

  /// mengambil daftar akun yang sedang diblokir oleh pengguna login
  static Future<List<Map<String, dynamic>>> getBlockedUsers() async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .get(Uri.parse('$_baseUrl/blocked-users'), headers: headers)
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        final List list = data['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      throw Exception(data['message'] ?? 'Gagal memuat daftar akun diblokir.');
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// memblokir pengguna lain
  static Future<String> blockUser(int idUser) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .post(
            Uri.parse('$_baseUrl/users/$idUser/block'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          data['success'] == true) {
        return data['message']?.toString() ?? 'Pengguna berhasil diblokir.';
      }

      if (response.statusCode == 404) {
        throw Exception(
          data['message']?.toString() ?? 'Pengguna tidak ditemukan.',
        );
      }

      if (response.statusCode == 422) {
        throw Exception(
          data['message']?.toString() ??
              'Kamu tidak dapat memblokir akunmu sendiri.',
        );
      }

      if (response.statusCode == 429) {
        throw Exception('Terlalu banyak percobaan. Coba lagi sebentar lagi.');
      }

      throw Exception(data['message']?.toString() ?? 'Gagal memblokir pengguna.');
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// membuka blokir pengguna
  static Future<String> unblockUser(int idUser) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .delete(
            Uri.parse('$_baseUrl/users/$idUser/block'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if (response.statusCode == 200 && data['success'] == true) {
        return data['message']?.toString() ?? 'Blokir berhasil dibuka.';
      }

      if (response.statusCode == 429) {
        throw Exception('Terlalu banyak percobaan. Coba lagi sebentar lagi.');
      }

      throw Exception(data['message']?.toString() ?? 'Gagal membuka blokir.');
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }
  /// mengambil profil pengguna, statistik, daftar postingan, dan ulasan buku
  static Future<Map<String, dynamic>> getUserProfile(
    int idUser,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .get(
            Uri.parse('$_baseUrl/users/$idUser/profile'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if (response.statusCode == 200 && data['success'] == true) {
        final payload = (data['data'] is Map)
            ? Map<String, dynamic>.from(data['data'] as Map)
            : <String, dynamic>{};

        final profile = (payload['profile'] is Map)
            ? Map<String, dynamic>.from(payload['profile'] as Map)
            : <String, dynamic>{};

        final List rawPosts =
            (payload['posts'] is List) ? payload['posts'] as List : [];
        final posts = rawPosts
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

        final List rawReviews =
            (payload['reviews'] is List) ? payload['reviews'] as List : [];
        final reviews = rawReviews
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

        return {
          'status': 'ok',
          'profile': profile,
          'posts': posts,
          'reviews': reviews,
        };
      }

      if (response.statusCode == 404) {
        return {
          'status': 'not_available',
          'message': data['message']?.toString() ??
              'Konten atau pengguna tidak tersedia.',
        };
      }

      if (response.statusCode == 429) {
        throw Exception('Terlalu banyak percobaan. Coba lagi sebentar lagi.');
      }

      throw Exception(
        data['message']?.toString() ?? 'Gagal memuat profil pengguna.',
      );
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// mengikuti pengguna lain (idempoten)
  static Future<Map<String, dynamic>> followUser(
    int idUser,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .post(
            Uri.parse('$_baseUrl/users/$idUser/follow'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          data['success'] == true) {
        return {
          'status': 'ok',
          'is_following': data['is_following'] == true,
          'followers_count': (data['followers_count'] as num?)?.toInt() ?? 0,
          'message': data['message']?.toString() ?? 'Berhasil mengikuti pengguna.',
        };
      }

      if (response.statusCode == 404) {
        return {
          'status': 'not_available',
          'message': data['message']?.toString() ??
              'Konten atau pengguna tidak tersedia.',
        };
      }

      if (response.statusCode == 422) {
        throw Exception(
          data['message']?.toString() ??
              'Kamu tidak dapat mengikuti akunmu sendiri.',
        );
      }

      if (response.statusCode == 429) {
        throw Exception('Terlalu banyak percobaan. Coba lagi sebentar lagi.');
      }

      throw Exception(
        data['message']?.toString() ?? 'Gagal mengikuti pengguna.',
      );
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// berhenti mengikuti pengguna (idempoten)
  static Future<Map<String, dynamic>> unfollowUser(
    int idUser,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .delete(
            Uri.parse('$_baseUrl/users/$idUser/follow'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'status': 'ok',
          'is_following': data['is_following'] == true,
          'followers_count': (data['followers_count'] as num?)?.toInt() ?? 0,
          'message': data['message']?.toString() ?? 'Berhenti mengikuti pengguna.',
        };
      }

      if (response.statusCode == 404) {
        return {
          'status': 'not_available',
          'message': data['message']?.toString() ??
              'Konten atau pengguna tidak tersedia.',
        };
      }

      if (response.statusCode == 422) {
        throw Exception(
          data['message']?.toString() ??
              'Kamu tidak dapat berhenti mengikuti akunmu sendiri.',
        );
      }

      if (response.statusCode == 429) {
        throw Exception('Terlalu banyak percobaan. Coba lagi sebentar lagi.');
      }

      throw Exception(
        data['message']?.toString() ?? 'Gagal berhenti mengikuti pengguna.',
      );
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// mencari akun pengguna aktif berdasarkan nama atau username
  static Future<List<Map<String, dynamic>>>
  searchUsers(String query) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse(
        '$_baseUrl/users/search',
      ).replace(queryParameters: {'q': query.trim()});

      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if (response.statusCode == 200 && data['success'] == true) {
        final List list = data['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }

      if (response.statusCode == 422) {
        throw Exception(
          data['message']?.toString() ??
              'Kata kunci pencarian minimal 2 karakter.',
        );
      }

      if (response.statusCode == 429) {
        throw Exception('Terlalu banyak percobaan. Coba lagi sebentar lagi.');
      }

      throw Exception(
        data['message']?.toString() ?? 'Gagal mencari pengguna.',
      );
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// mencari postingan di caption, kutipan, judul buku, atau penulis buku
  static Future<List<Map<String, dynamic>>>
  searchPosts(String query) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse(
        '$_baseUrl/posts/search',
      ).replace(queryParameters: {'q': query.trim()});

      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if (response.statusCode == 200 && data['success'] == true) {
        final List list = data['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }

      if (response.statusCode == 422) {
        throw Exception(
          data['message']?.toString() ??
              'Kata kunci pencarian minimal 2 karakter.',
        );
      }

      if (response.statusCode == 429) {
        throw Exception('Terlalu banyak percobaan. Coba lagi sebentar lagi.');
      }

      throw Exception(
        data['message']?.toString() ?? 'Gagal mencari postingan.',
      );
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// mengambil daftar pengikut atau mengikuti secara bertahap (pagination)
  static Future<Map<String, dynamic>> getFollowList({
    required int idUser,
    required String type,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_baseUrl/users/$idUser/$type').replace(
        queryParameters: {
          'page': '$page',
          'per_page': '$perPage',
        },
      );

      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if (response.statusCode == 200 && data['success'] == true) {
        final List rawList =
            (data['data'] is List) ? data['data'] as List : [];
        final users = rawList
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

        final meta = (data['meta'] is Map)
            ? Map<String, dynamic>.from(data['meta'] as Map)
            : <String, dynamic>{};

        return {
          'status': 'ok',
          'users': users,
          'meta': meta,
        };
      }

      if (response.statusCode == 404) {
        return {
          'status': 'not_available',
          'message': data['message']?.toString() ??
              'Konten atau pengguna tidak tersedia.',
        };
      }

      if (response.statusCode == 429) {
        throw Exception('Terlalu banyak percobaan. Coba lagi sebentar lagi.');
      }

      throw Exception(
        data['message']?.toString() ?? 'Gagal memuat daftar pengguna.',
      );
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// toggle simpan / batal simpan kutipan ke database
  static Future<Map<String, dynamic>> togglePostSave(
    int idPost,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .post(
            Uri.parse('$_baseUrl/posts/$idPost/save'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'saved': data['saved'] == true,
          'message': data['message']?.toString() ??
              (data['saved'] == true
                  ? 'Kutipan berhasil disimpan.'
                  : 'Kutipan dihapus dari tersimpan.'),
        };
      }

      if (response.statusCode == 404) {
        throw Exception(
          data['message']?.toString() ??
              'Konten atau pengguna tidak tersedia.',
        );
      }

      if (response.statusCode == 429) {
        throw Exception('Terlalu banyak percobaan. Coba lagi sebentar lagi.');
      }

      throw Exception(
        data['message']?.toString() ?? 'Gagal memperbarui status simpan.',
      );
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// mengambil daftar kutipan yang disimpan oleh pengguna login
  static Future<List<Map<String, dynamic>>>
  getSavedPosts() async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .get(
            Uri.parse('$_baseUrl/saved-posts'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if (response.statusCode == 200 && data['success'] == true) {
        final List list = data['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }

      if (response.statusCode == 429) {
        throw Exception('Terlalu banyak percobaan. Coba lagi sebentar lagi.');
      }

      throw Exception(
        data['message']?.toString() ?? 'Gagal memuat daftar kutipan tersimpan.',
      );
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// mengambil daftar buku Library milik pengguna login untuk pemilih Buku Terkait
  static Future<List<Map<String, dynamic>>>
  getMyLibraryBooks() async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .get(
            Uri.parse('$_baseUrl/posts/my-books'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if (response.statusCode == 200 && data['success'] == true) {
        final List list = data['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }

      throw Exception(
        data['message']?.toString() ?? 'Gagal memuat daftar buku Library.',
      );
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }

  /// mengambil daftar buku resmi dari tabel buku yang sudah disetujui Admin
  static Future<List<Map<String, dynamic>>>
  getCatalogBooks({String? search}) async {
    try {
      final headers = await _getHeaders();
      final baseUri = Uri.parse('$_baseUrl/posts/catalog-books');
      final q = search?.trim() ?? '';
      final uri = q.isEmpty
          ? baseUri
          : baseUri.replace(queryParameters: {'search': q});

      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw Exception('Respons server tidak valid (${response.statusCode}).');
      }

      if (response.statusCode == 200 && data['success'] == true) {
        final List list = data['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }

      throw Exception(
        data['message']?.toString() ?? 'Gagal memuat katalog buku resmi.',
      );
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet atau tidak dapat terhubung ke server.',
      );
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server waktu habis. Periksa jaringanmu lalu coba lagi.',
      );
    }
  }
}