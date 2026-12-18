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
  static Future<String> createPost({
    required String caption,
    String postStatus = 'public',
    int? idKutipan,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .post(
            Uri.parse('$_baseUrl/posts'),
            headers: headers,
            body: jsonEncode({
              'caption': caption,
              'post_status': postStatus,
              if (idKutipan != null) 'id_kutipan': idKutipan,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 && data['success'] == true) {
        return data['message']?.toString() ?? 'Unggahan berhasil dibagikan!';
      }
      throw Exception(data['message'] ?? 'Gagal membuat unggahan.');
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server ($_baseUrl).');
    } on TimeoutException {
      throw Exception('Koneksi ke server waktu habis (timeout).');
    }
  }

  /// ngubah postingan diri sendiri
  static Future<String> updatePost({
    required int idPost,
    required String caption,
    required String postStatus,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .put(
            Uri.parse('$_baseUrl/posts/$idPost'),
            headers: headers,
            body: jsonEncode({
              'caption': caption,
              'post_status': postStatus,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data['message']?.toString() ?? 'Unggahan berhasil diperbarui!';
      }
      throw Exception(data['message'] ?? 'Gagal memperbarui unggahan.');
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server ($_baseUrl).');
    } on TimeoutException {
      throw Exception('Koneksi ke server waktu habis (timeout).');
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
}