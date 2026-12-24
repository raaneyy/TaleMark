import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'auth_services.dart';

class AccountProfile {
  final int id;
  final String name;
  final String username;
  final String handle;
  final String bio;
  final String? avatarUrl;
  final String initial;
  final bool isVerified;
  final int booksCount;
  final int followersCount;
  final int followingCount;
  final int postsCount;
  final int unreadNotificationsCount;

  const AccountProfile({
    required this.id,
    required this.name,
    required this.username,
    required this.handle,
    required this.bio,
    required this.initial,
    this.avatarUrl,
    this.isVerified = false,
    this.booksCount = 0,
    this.followersCount = 0,
    this.followingCount = 0,
    this.postsCount = 0,
    this.unreadNotificationsCount = 0,
  });

  factory AccountProfile.fromJson(Map<String, dynamic> json) {
    final stats = (json['stats'] as Map<String, dynamic>?) ?? {};
    final name = (json['name'] ?? 'Reader').toString();
    final username = (json['username'] ?? '').toString();
    final handle = (json['handle'] ?? (username.isNotEmpty ? '@$username' : '@reader')).toString();

    return AccountProfile(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: name,
      username: username,
      handle: handle,
      bio: (json['bio'] ?? '').toString(),
      avatarUrl: json['avatar_url']?.toString(),
      initial: (json['initial'] ?? (name.isNotEmpty ? name[0].toUpperCase() : 'U')).toString(),
      isVerified: json['is_verified'] == true,
      booksCount: (stats['books_count'] as num?)?.toInt() ?? 0,
      followersCount: (stats['followers_count'] as num?)?.toInt() ?? 0,
      followingCount: (stats['following_count'] as num?)?.toInt() ?? 0,
      postsCount: (stats['posts_count'] as num?)?.toInt() ?? 0,
      unreadNotificationsCount: (stats['unread_notifications_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class FeedPostItem {
  final int id;
  final String activityType;
  final String activityLabel;
  final int? pageNumber;
  final double rating;
  final String caption;
  final String? marginalia;
  final int likesCount;
  final int commentsCount;
  final int bookmarksCount;
  final int sharesCount;
  final bool isLiked;
  final bool isBookmarked;
  final String timeAgo;
  final String userName;
  final String userInitial;
  final String? userAvatarUrl;
  final String bookTitle;
  final String bookAuthor;
  final String? bookCoverUrl;

  const FeedPostItem({
    required this.id,
    required this.activityType,
    required this.activityLabel,
    required this.caption,
    required this.timeAgo,
    required this.userName,
    required this.userInitial,
    required this.bookTitle,
    required this.bookAuthor,
    this.pageNumber,
    this.rating = 0,
    this.marginalia,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.bookmarksCount = 0,
    this.sharesCount = 0,
    this.isLiked = false,
    this.isBookmarked = false,
    this.userAvatarUrl,
    this.bookCoverUrl,
  });

  factory FeedPostItem.fromJson(Map<String, dynamic> json) {
    final user = (json['user'] as Map<String, dynamic>?) ?? {};
    final book = (json['book'] as Map<String, dynamic>?) ?? {};
    final uName = (user['name'] ?? 'Pembaca').toString();

    return FeedPostItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      activityType: (json['activity_type'] ?? 'finished_book').toString(),
      activityLabel: (json['activity_label'] ?? 'finished a book').toString(),
      pageNumber: (json['page_number'] as num?)?.toInt(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      caption: (json['caption'] ?? '').toString(),
      marginalia: json['marginalia']?.toString(),
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      commentsCount: (json['comments_count'] as num?)?.toInt() ?? 0,
      bookmarksCount: (json['bookmarks_count'] as num?)?.toInt() ?? 0,
      sharesCount: (json['shares_count'] as num?)?.toInt() ?? 0,
      isLiked: json['is_liked'] == true,
      isBookmarked: json['is_bookmarked'] == true,
      timeAgo: (json['time_ago'] ?? 'baru saja').toString(),
      userName: uName,
      userInitial: (user['initial'] ?? (uName.isNotEmpty ? uName[0].toUpperCase() : 'U')).toString(),
      userAvatarUrl: user['avatar_url']?.toString(),
      bookTitle: (book['title'] ?? 'Buku TaleMark').toString(),
      bookAuthor: (book['author'] ?? 'Penulis').toString(),
      bookCoverUrl: book['cover_url']?.toString(),
    );
  }

  FeedPostItem copyWith({
    int? likesCount,
    int? commentsCount,
    int? sharesCount,
    bool? isLiked,
    bool? isBookmarked,
  }) {
    return FeedPostItem(
      id: id,
      activityType: activityType,
      activityLabel: activityLabel,
      pageNumber: pageNumber,
      rating: rating,
      caption: caption,
      marginalia: marginalia,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      bookmarksCount: bookmarksCount,
      sharesCount: sharesCount ?? this.sharesCount,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      timeAgo: timeAgo,
      userName: userName,
      userInitial: userInitial,
      userAvatarUrl: userAvatarUrl,
      bookTitle: bookTitle,
      bookAuthor: bookAuthor,
      bookCoverUrl: bookCoverUrl,
    );
  }
}

class FeedCommentItem {
  final int id;
  final String body;
  final String timeAgo;
  final String userName;
  final String userInitial;

  const FeedCommentItem({
    required this.id,
    required this.body,
    required this.timeAgo,
    required this.userName,
    required this.userInitial,
  });

  factory FeedCommentItem.fromJson(Map<String, dynamic> json) {
    final user = (json['user'] as Map<String, dynamic>?) ?? {};
    final name = (user['name'] ?? 'Pembaca').toString();

    return FeedCommentItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      body: (json['body'] ?? '').toString(),
      timeAgo: (json['time_ago'] ?? 'baru saja').toString(),
      userName: name,
      userInitial: (user['initial'] ?? (name.isNotEmpty ? name[0].toUpperCase() : 'U')).toString(),
    );
  }
}

class AccountNotificationItem {
  final int id;
  final String title;
  final String? body;
  final bool isRead;
  final String timeAgo;

  const AccountNotificationItem({
    required this.id,
    required this.title,
    required this.isRead,
    required this.timeAgo,
    this.body,
  });

  factory AccountNotificationItem.fromJson(Map<String, dynamic> json) {
    return AccountNotificationItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      body: json['body']?.toString(),
      isRead: json['is_read'] == true,
      timeAgo: (json['time_ago'] ?? '').toString(),
    );
  }
}

class FollowUserItem {
  final int id;
  final String name;
  final String? handle;
  final String initial;
  final bool isFollowing;

  const FollowUserItem({
    required this.id,
    required this.name,
    required this.initial,
    required this.isFollowing,
    this.handle,
  });

  factory FollowUserItem.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? 'Pembaca').toString();
    return FollowUserItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: name,
      handle: json['handle']?.toString(),
      initial: (json['initial'] ?? (name.isNotEmpty ? name[0].toUpperCase() : 'U')).toString(),
      isFollowing: json['is_following'] == true,
    );
  }
}

class AccountService {
  static String get _baseUrl => AuthService.baseUrl;

  static Future<Map<String, String>> _headers({bool jsonBody = false}) async {
    final token = await AuthService.getToken();
    return {
      'Accept': 'application/json',
      if (jsonBody) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> _decode(http.Response response) {
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final errors = decoded['errors'];
    String message = decoded['message']?.toString() ?? 'Terjadi kesalahan (${response.statusCode})';
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) {
        message = first.first.toString();
      }
    }
    throw Exception(message);
  }

  static Future<AccountProfile> getProfile() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/account/profile'), headers: await _headers())
          .timeout(const Duration(seconds: 15));
      final body = _decode(res);
      return AccountProfile.fromJson(body['data'] as Map<String, dynamic>);
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server ($_baseUrl).');
    } on TimeoutException {
      throw Exception('Koneksi ke server timeout.');
    }
  }

  static Future<AccountProfile> updateProfile({
    required String name,
    required String username,
    required String bio,
  }) async {
    final res = await http
        .put(
          Uri.parse('$_baseUrl/account/profile'),
          headers: await _headers(jsonBody: true),
          body: jsonEncode({
            'name': name,
            'username': username,
            'bio': bio,
          }),
        )
        .timeout(const Duration(seconds: 15));
    final body = _decode(res);
    return AccountProfile.fromJson(body['data'] as Map<String, dynamic>);
  }

  static Future<String?> changePassword(String currentPassword, String newPassword) async {
    try {
      final res = await http
          .put(
            Uri.parse('$_baseUrl/account/password'),
            headers: await _headers(jsonBody: true),
            body: jsonEncode({
              'current_password': currentPassword,
              'password': newPassword,
              'password_confirmation': newPassword,
            }),
          )
          .timeout(const Duration(seconds: 15));
      _decode(res);
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  static Future<List<FeedPostItem>> getAccountFeed({String scope = 'following'}) async {
    final res = await http
        .get(
          Uri.parse('$_baseUrl/account/feed?scope=$scope'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 15));
    final body = _decode(res);
    final list = (body['data'] as List<dynamic>?) ?? [];
    return list.map((e) => FeedPostItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<Map<String, dynamic>> toggleLike(int postId) async {
    final res = await http
        .post(Uri.parse('$_baseUrl/posts/$postId/like'), headers: await _headers())
        .timeout(const Duration(seconds: 10));
    final body = _decode(res);
    return body['data'] as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> toggleBookmark(int postId) async {
    final res = await http
        .post(Uri.parse('$_baseUrl/posts/$postId/bookmark'), headers: await _headers())
        .timeout(const Duration(seconds: 10));
    final body = _decode(res);
    return body['data'] as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> sharePost(int postId) async {
    final res = await http
        .post(Uri.parse('$_baseUrl/posts/$postId/share'), headers: await _headers())
        .timeout(const Duration(seconds: 10));
    final body = _decode(res);
    return body['data'] as Map<String, dynamic>;
  }

  static Future<List<FeedCommentItem>> getComments(int postId) async {
    final res = await http
        .get(Uri.parse('$_baseUrl/posts/$postId/comments'), headers: await _headers())
        .timeout(const Duration(seconds: 10));
    final body = _decode(res);
    final list = (body['data'] as List<dynamic>?) ?? [];
    return list.map((e) => FeedCommentItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<int> addComment(int postId, String text) async {
    final res = await http
        .post(
          Uri.parse('$_baseUrl/posts/$postId/comments'),
          headers: await _headers(jsonBody: true),
          body: jsonEncode({'body': text}),
        )
        .timeout(const Duration(seconds: 10));
    final body = _decode(res);
    final meta = (body['meta'] as Map<String, dynamic>?) ?? {};
    return (meta['comments_count'] as num?)?.toInt() ?? 0;
  }

  static Future<(List<AccountNotificationItem>, int)> getNotifications() async {
    final res = await http
        .get(Uri.parse('$_baseUrl/account/notifications'), headers: await _headers())
        .timeout(const Duration(seconds: 10));
    final body = _decode(res);
    final list = (body['data'] as List<dynamic>?) ?? [];
    final meta = (body['meta'] as Map<String, dynamic>?) ?? {};
    final unread = (meta['unread_count'] as num?)?.toInt() ?? 0;
    return (
      list.map((e) => AccountNotificationItem.fromJson(e as Map<String, dynamic>)).toList(),
      unread,
    );
  }

  static Future<int> markNotificationRead(int id) async {
    final res = await http
        .put(Uri.parse('$_baseUrl/account/notifications/$id/read'), headers: await _headers())
        .timeout(const Duration(seconds: 10));
    final body = _decode(res);
    final meta = (body['meta'] as Map<String, dynamic>?) ?? {};
    return (meta['unread_count'] as num?)?.toInt() ?? 0;
  }

  static Future<void> markAllNotificationsRead() async {
    final res = await http
        .put(Uri.parse('$_baseUrl/account/notifications/read-all'), headers: await _headers())
        .timeout(const Duration(seconds: 10));
    _decode(res);
  }

  static Future<List<FollowUserItem>> getFollowers() async {
    final res = await http
        .get(Uri.parse('$_baseUrl/account/followers'), headers: await _headers())
        .timeout(const Duration(seconds: 10));
    final body = _decode(res);
    final list = (body['data'] as List<dynamic>?) ?? [];
    return list.map((e) => FollowUserItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<List<FollowUserItem>> getFollowing() async {
    final res = await http
        .get(Uri.parse('$_baseUrl/account/following'), headers: await _headers())
        .timeout(const Duration(seconds: 10));
    final body = _decode(res);
    final list = (body['data'] as List<dynamic>?) ?? [];
    return list.map((e) => FollowUserItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<bool> toggleFollow(int userId) async {
    final res = await http
        .post(Uri.parse('$_baseUrl/users/$userId/follow'), headers: await _headers())
        .timeout(const Duration(seconds: 10));
    final body = _decode(res);
    final data = (body['data'] as Map<String, dynamic>?) ?? {};
    return data['is_following'] == true;
  }
}