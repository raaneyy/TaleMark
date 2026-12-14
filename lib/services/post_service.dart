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
}