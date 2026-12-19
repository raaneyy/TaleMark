import 'package:material_ui/material_ui.dart';
import 'services/auth_services.dart';
import 'services/post_service.dart';
import 'blocked_users_page.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'book_detail_screen.dart' show BookDetailScreen;
import 'library_screen.dart' show BookModel;
import 'services/book_service.dart' show BookService;
part 'user_profile_page.dart';
part 'feed_search_page.dart';
part 'follow_list_page.dart';
part 'book_picker_sheet.dart';
part 'quote_rich_text.dart';
void main() => runApp(
  const MaterialApp(debugShowCheckedModeBanner: false, home: FeedPage()),
);

const _bg = Color(0xFFF9F8F5);
const _card = Colors.white;
const _ink = Color(0xFF111111);
const _muted = Color(0xFF6B6B70);
const _chip = Color(0xFFF1F0EE);
const _accent = Color(0xFFB45F06);
const _accentBg = Color(0xFFFCEFD2);
const _danger = Color(0xFFC62828);
const _serif = 'Georgia';

const _quoteText =
    'Bukan seberapa lama umat manusia bisa bertahan hidup sebagai ukuran kebahagiaan, '
    'tapi seberapa besar kemampuan mereka memeluk erat-erat semua hal menyakitkan yang mereka alami.';

const _descText =
    'Novel Hujan mengisahkan Lail yang berjuang mengatasi trauma masa lalu dan kerinduan '
    'mendalam pada sahabatnya, Esok. Di tengah dunia masa depan, Lail hampir menghapus '
    'ingatannya demi menghilangkan rasa sakit itu. Namun, ia akhirnya menyadari bahwa '
    'kebahagiaan sejati diraih dengan menerima dan berdamai dengan setiap kepedihan.';

// Daftar alasan laporan (item terakhir harus "Lainnya")
const _reportReasons = [
  'Spam atau promosi berlebihan',
  'Pelecehan atau perundungan',
  'Ujaran kebencian',
  'Informasi palsu atau menyesatkan',
  'Pelanggaran hak cipta',
  'Spoiler tanpa peringatan',
  'Lainnya',
];

// ═══════════════════════════════════════════════════════════════
//  1. FEED PAGE
// ═══════════════════════════════════════════════════════════════

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  /// Penanda bahwa Feed kosong karena semua unggahan publik milik akun yang diblokir
  bool _hiddenByBlock = false;

  /// Data unggahan asli dari backend Laravel
  List<Map<String, dynamic>> _posts = [];
  bool _isLoading = true;
  String? _errorMessage;
  final Set<int> _togglingLikeIds = {};
  final Set<int> _togglingSaveIds = {};
  String? _myUserName;
  String? _myUserHandle;

  @override
  void initState() {
    super.initState();
    _loadMyIdentity();
    _loadPosts();
  }

  Future<void> _loadMyIdentity() async {
    final name = await AuthService.getUserName();
    if (mounted && name != null && name.isNotEmpty) {
      setState(() => _myUserName = name);
    }
  }

  // Mengambil daftar unggahan terbaru dari server beserta status hidden_by_block
  Future<void> _loadPosts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await PostService.getFeed();
      if (!mounted) return;
      setState(() {
        _posts = List<Map<String, dynamic>>.from(result['posts'] as List);
        _hiddenByBlock = result['hidden_by_block'] == true;
        for (final p in _posts) {
          if (p['is_owner'] == true) {
            final n = p['author_name']?.toString();
            final h = p['author_handle']?.toString();
            if (n != null && n.isNotEmpty) _myUserName = n;
            if (h != null && h.isNotEmpty) _myUserHandle = h;
            break;
          }
        }
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }
  // Membuka form edit postingan diri sendiri
  Future<void> _editPost(Map<String, dynamic> post) async {
    final updated = await showShareQuoteSheet(
      context,
      idPost: (post['id_post'] as num).toInt(),
      initialCaption: post['caption']?.toString() ?? '',
      initialStatus: post['post_status']?.toString() ?? 'public',
      initialUserName: post['author_name']?.toString() ?? _myUserName,
      initialUserHandle: post['author_handle']?.toString() ?? _myUserHandle,
      initialLibraryBookId: (post['library_book_id'] as num?)?.toInt(),
      initialBookTitle: post['book_name']?.toString(),
      initialBookAuthor: post['book_author']?.toString(),
      initialBookCoverUrl: post['book_cover_url']?.toString(),
      initialBookYear: post['book_year']?.toString(),
      initialBookPage: post['book_page']?.toString(),
      initialIdBuku: (post['id_buku'] as num?)?.toInt(),
      initialBookSource: post['book_source']?.toString(),
      initialBookGenre: post['book_genre']?.toString(),
      initialBookTotalPages: (post['book_total_pages'] as num?)?.toInt(),
      initialBookIsbn: post['book_isbn']?.toString(),
    );
    if (updated == true) {
      _loadPosts();
    }
  }

  // Menampilkan dialog konfirmasi lalu menghapus postingan diri sendiri
  Future<void> _deletePost(Map<String, dynamic> post) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Unggahan?'),
        content: const Text(
          'Unggahan yang dihapus tidak dapat dikembalikan lagi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: _danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final msg = await PostService.deletePost(post['id_post'] as int);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
      _loadPosts();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    }
  }

// Membuka lembar komentar untuk postingan yang dipilih
  Future<void> _openComments(Map<String, dynamic> post) async {
    final changed = await showCommentsSheet(
      context,
      idPost: (post['id_post'] as num).toInt(),
    );
    if (changed == true) {
      _loadPosts();
    }
  }

  // Menyukai atau membatalkan suka pada kartu postingan utama
  Future<void> _togglePostLike(Map<String, dynamic> post) async {
    final idPost = (post['id_post'] as num).toInt();
    if (_togglingLikeIds.contains(idPost)) return;
    _togglingLikeIds.add(idPost);

    try {
      final res = await PostService.togglePostLike(idPost);
      if (!mounted) return;
      setState(() {
        post['is_liked'] = res['liked'];
        post['likes_count'] = res['likes_count'];
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    } finally {
      _togglingLikeIds.remove(idPost);
    }
  }

// Menyimpan atau membatalkan simpanan kutipan pada kartu postingan
  Future<void> _togglePostSave(Map<String, dynamic> post) async {
    final idPost = (post['id_post'] as num).toInt();
    if (_togglingSaveIds.contains(idPost)) return;
    _togglingSaveIds.add(idPost);

    try {
      final res = await PostService.togglePostSave(idPost);
      if (!mounted) return;
      setState(() {
        post['is_saved'] = res['saved'] == true;
      });
      final msg = res['message']?.toString();
      if (msg != null && msg.isNotEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    } finally {
      _togglingSaveIds.remove(idPost);
    }
  }

  Future<void> _openBlockedUsers() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const BlockedUsersPage()),
    );
    if (changed == true && mounted) {
      _loadPosts();
    }
  }

  Future<void> _openUserProfile(int idUser, String name) async {
    final blocked = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProfilePage(idUser: idUser),
      ),
    );
    if (!mounted) return;
    if (blocked == true) {
      await _onUserBlocked(idUser, name);
    } else {
      // Muat ulang Feed agar perubahan suka, komentar, atau laporan di profil langsung sinkron
      await _loadPosts();
    }
  }

  // Dipanggil setelah API blokir di dalam showBlockDialog berhasil
  Future<void> _onUserBlocked(int idUser, String name) async {
    if (!mounted) return;
    setState(() {
      _posts.removeWhere((p) => (p['id_user'] as num?)?.toInt() == idUser);
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$name diblokir'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () async {
              try {
                await PostService.unblockUser(idUser);
                if (!mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(content: Text('Blokir $name dibatalkan')),
                  );
                _loadPosts();
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        e.toString().replaceFirst('Exception: ', ''),
                      ),
                    ),
                  );
              }
            },
          ),
        ),
      );

    // Muat ulang diam-diam agar penanda _hiddenByBlock sinkron dengan backend
    try {
      final result = await PostService.getFeed();
      if (!mounted) return;
      setState(() {
        _posts = List<Map<String, dynamic>>.from(result['posts'] as List);
        _hiddenByBlock = result['hidden_by_block'] == true;
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadPosts,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              _FeedHeader(onSearchClosed: _loadPosts),
              const SizedBox(height: 6),
              _TabChips(
                labels: const ['Aktivitas', 'Catatan Pinggir', 'Klub'],
                trailing: PopupMenuButton<String>(
                  onSelected: (_) {},
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'terbaru', child: Text('Terbaru')),
                    PopupMenuItem(value: 'populer', child: Text('Populer')),
                  ],
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'TERBARU',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Icon(Icons.keyboard_arrow_down, color: _muted),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _Composer(
                onPostCreated: _loadPosts,
                userName: _myUserName,
                userHandle: _myUserHandle,
              ),
              const SizedBox(height: 16),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator(color: _ink)),
                )
              else if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: _muted, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _loadPosts,
                          style: FilledButton.styleFrom(backgroundColor: _ink),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (_posts.isEmpty && _hiddenByBlock)
                _BlockedNotice(onManageBlocked: _openBlockedUsers)
              else if (_posts.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.auto_stories_outlined, size: 32, color: _muted),
                        SizedBox(height: 8),
                        Text(
                          'Belum ada unggahan di linimasa',
                          style: TextStyle(
                            fontFamily: _serif,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Jadilah yang pertama membagikan kutipan atau refleksi bacaan hari ini!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _muted, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                )
              else
                for (final post in _posts) ...[
                  _QuotePostCard(
                    idPost: (post['id_post'] as num).toInt(),
                    idUser: (post['id_user'] as num).toInt(),
                    onProfileTap: () => _openUserProfile(
                      (post['id_user'] as num).toInt(),
                      post['author_name']?.toString() ?? 'Pengguna',
                    ),
                    name: post['author_name']?.toString() ?? 'Pengguna',
                    handle: post['author_handle']?.toString() ?? '@reader',
                    time: (post['time_ago'] ?? post['created_at'] ?? '')
                        .toString()
                        .toUpperCase(),
                    caption: post['caption']?.toString() ?? '',
                    postStatus: post['post_status']?.toString() ?? 'public',
                    isOwner: post['is_owner'] == true,
                    showBookBox: post['book_name'] != null,
                    bookName: post['book_name']?.toString(),
                    bookAuthor: post['book_author']?.toString(),
                    bookCoverUrl: post['book_cover_url']?.toString(),
                    bookYear: post['book_year']?.toString(),
                    bookPage: post['book_page']?.toString(),
                    onBookTap: () async {
                      await _openRelatedBookDetail(context, post);
                      if (mounted) _loadPosts();
                    },
                    quote: post['isi_kutipan']?.toString(),
                    commentsCount: (post['comments_count'] as num?)?.toInt() ?? 0,
                    avatarColors: const [Color(0xFF5B3A29), Color(0xFFB08968)],
                    onBlock: () => _onUserBlocked(
                    (post['id_user'] as num).toInt(),
                    post['author_name']?.toString() ?? 'Pengguna',
                    ),
                    onEdit: () => _editPost(post),
                    onDelete: () => _deletePost(post),
                    onCommentTap: () => _openComments(post),
                    likesCount: (post['likes_count'] as num?)?.toInt() ?? 0,
                    isLiked: post['is_liked'] == true,
                    onLikeTap: () => _togglePostLike(post),
                    isSaved: post['is_saved'] == true,
                    onSaveTap: () => _togglePostSave(post),
                    onShareTap: () => _sharePostToWhatsApp(
                      context,
                      name: post['author_name']?.toString() ?? 'Pengguna',
                      handle: post['author_handle']?.toString() ?? '@reader',
                      caption: post['caption']?.toString(),
                      quote: post['isi_kutipan']?.toString(),
                      bookName: post['book_name']?.toString(),
                      bookAuthor: post['book_author']?.toString(),
                      bookPage: post['book_page']?.toString(),
                    ),
                    isReported: post['is_reported'] == true,
                    reportStatus: post['report_status']?.toString(),
                    onReported: (status) {
                      setState(() {
                        post['is_reported'] = true;
                        post['report_status'] = status;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedHeader extends StatelessWidget {
  final VoidCallback? onSearchClosed;
  const _FeedHeader({this.onSearchClosed});

  Widget _icon(IconData icon, VoidCallback onTap, {String? tooltip}) =>
      IconButton(
        onPressed: onTap,
        tooltip: tooltip,
        icon: Icon(icon, color: _muted, size: 26),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
      child: Row(
        children: [
          const Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'TaleMark',
                      style: TextStyle(
                        fontFamily: _serif,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 8),
                    Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: Text(
                        '· FEED',
                        style: TextStyle(
                          color: _muted,
                          fontSize: 13,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _icon(Icons.search, () => _showFeedSearch(context, onSearchClosed)),
          Stack(
            children: [
              _icon(
                Icons.notifications_none,
                () => _showFeedNotifications(context),
              ),
              Positioned(
                right: 9,
                top: 8,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: _ink,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          _icon(Icons.tune, () => _showFeedFilter(context)),
        ],
      ),
    );
  }

  // ── Pencarian Feed ──
  static Future<void> _showFeedSearch(
    BuildContext context,
    VoidCallback? onSearchClosed,
  ) async {
    final submitted = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cari di Feed',
              style: TextStyle(
                fontFamily: _serif,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari pengguna, postingan, atau buku…',
                hintStyle: const TextStyle(color: _muted, fontSize: 14),
                helperText: 'Ketik minimal 2 karakter lalu tekan cari',
                helperStyle: const TextStyle(color: _muted, fontSize: 12),
                prefixIcon: const Icon(Icons.search, color: _muted),
                filled: true,
                fillColor: _chip,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (query) => Navigator.pop(ctx, query.trim()),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (submitted == null || !context.mounted) return;
    if (submitted.length < 2) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Masukkan minimal 2 karakter untuk mencari.'),
          ),
        );
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FeedSearchPage(initialQuery: submitted),
      ),
    );
    if (context.mounted) {
      onSearchClosed?.call();
    }
  }

  // ── Notifikasi Feed ──
  static void _showFeedNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notifikasi',
                style: TextStyle(
                  fontFamily: _serif,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              _notifTile(
                Icons.favorite,
                'Nadia menyukai kutipanmu',
                '18 menit lalu',
              ),
              _notifTile(
                Icons.person_add,
                'Marcus mulai mengikutimu',
                '1 jam lalu',
              ),
              _notifTile(
                Icons.mode_comment_outlined,
                'Julian mengomentari postinganmu',
                '2 jam lalu',
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(
                      color: _muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _notifTile(IconData icon, String text, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: _chip,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: _ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(time, style: const TextStyle(fontSize: 12, color: _muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Filter Feed ──
  static void _showFeedFilter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Feed',
                style: TextStyle(
                  fontFamily: _serif,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.auto_stories_outlined),
                title: const Text('Kutipan'),
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Filter: Kutipan — segera hadir'),
                      ),
                    );
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.rate_review_outlined),
                title: const Text('Ulasan Buku'),
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Filter: Ulasan Buku — segera hadir'),
                      ),
                    );
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.forum_outlined),
                title: const Text('Diskusi'),
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Filter: Diskusi — segera hadir'),
                      ),
                    );
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  final VoidCallback? onPostCreated;
  final String? userName;
  final String? userHandle;
  const _Composer({this.onPostCreated, this.userName, this.userHandle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const _Avatar(
              size: 52,
              colors: [Color(0xFF6D4C41), Color(0xFFD7B899)],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () async {
                  final created = await showShareQuoteSheet(
                    context,
                    initialUserName: userName,
                    initialUserHandle: userHandle,
                  );
                  if (created == true) {
                    onPostCreated?.call();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _chip,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Bagikan kutipan atau refleksi bacaan hari ini…',
                    style: TextStyle(color: _muted, fontSize: 17, height: 1.4),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//  3. SHARED: kartu kutipan, tab chips, aksi, avatar, dll.

// Membagikan teks kutipan langsung ke WhatsApp (fallback salin ke clipboard jika WA tidak terpasang)
Future<void> _sharePostToWhatsApp(
  BuildContext context, {
  required String name,
  required String handle,
  String? caption,
  String? quote,
  String? bookName,
  String? bookAuthor,
  String? bookPage,
}) async {
  final q = _formatQuoteForWhatsApp(quote?.trim() ?? '');
  final c = _formatQuoteForWhatsApp(caption?.trim() ?? '');
  final bName = bookName?.trim() ?? '';
  final bAuthor = bookAuthor?.trim() ?? '';
  final bPage = bookPage?.trim() ?? '';

  final parts = <String>[];
  String wrapQuote(String text) {
    final startsWithFormat = text.startsWith('*') || text.startsWith('_');
    return startsWithFormat ? '“ $text”' : '“$text”';
  }

  if (q.isNotEmpty) {
    parts.add(wrapQuote(q));
    if (c.isNotEmpty) parts.add(c);
  } else if (c.isNotEmpty) {
    parts.add(wrapQuote(c));
  }

  if (bName.isNotEmpty) {
    final bookLine = bAuthor.isNotEmpty ? '— $bName ($bAuthor)' : '— $bName';
    parts.add(bPage.isNotEmpty ? '$bookLine · Hal. $bPage' : bookLine);
  }
  parts.add('Dibagikan oleh $name ($handle) via TaleMark');

  final text = parts.join('\n\n');
  final encoded = Uri.encodeComponent(text);
  final waAppUri = Uri.parse('whatsapp://send?text=$encoded');
  final waWebUri = Uri.parse('https://wa.me/?text=$encoded');

  bool launched = false;
  try {
    launched = await launchUrl(waAppUri, mode: LaunchMode.externalApplication);
  } catch (_) {}

  if (!launched) {
    try {
      launched = await launchUrl(
        waWebUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
  }

  if (!launched) {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'WhatsApp tidak ditemukan. Kutipan disalin ke papan klip.',
          ),
        ),
      );
  }
}

// Mengubah status_laporan dari database menjadi label yang ramah bagi pelapor
String _reportStatusLabel(String? status) {
  switch (status) {
    case 'diproses':
      return 'Sedang ditinjau';
    case 'selesai':
      return 'Sudah ditindaklanjuti';
    case 'ditolak':
      return 'Tidak ditemukan pelanggaran';
    case 'baru':
    default:
      return 'Menunggu tinjauan';
  }
}

class _QuotePostCard extends StatefulWidget {
  final int? idPost;
  final int? idUser;
  final String name, handle, time;
  final String? caption;
  final String? postStatus;
  final bool isOwner;
  final bool showBookBox;
  final String? bookName;
  final String? bookAuthor;
  final String? quote;
  final String? bookCoverUrl;
  final String? bookYear;
  final String? bookPage;
  final VoidCallback? onBookTap;
  final bool showReadingLabel;
  final bool bigQuote;
  final bool linkToProfile;
  final VoidCallback? onProfileTap;
  final List<Color> avatarColors;
  final VoidCallback? onBlock;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final int commentsCount;
  final VoidCallback? onCommentTap;
  final int likesCount;
  final bool isLiked;
  final VoidCallback? onLikeTap;
  final bool isSaved;
  final VoidCallback? onSaveTap;
  final VoidCallback? onShareTap;
  final bool isReported;
  final String? reportStatus;
  final ValueChanged<String>? onReported;

  const _QuotePostCard({
    required this.name,
    required this.handle,
    required this.time,
    required this.avatarColors,
    this.idPost,
    this.idUser,
    this.caption,
    this.postStatus,
    this.isOwner = false,
    this.showBookBox = true,
    this.bookName,
    this.bookAuthor,
    this.quote,
    this.bookCoverUrl,
    this.bookYear,
    this.bookPage,
    this.onBookTap,
    this.showReadingLabel = false,
    this.bigQuote = false,
    this.linkToProfile = true,
    this.onProfileTap,
    this.onBlock,
    this.onEdit,
    this.onDelete,
    this.commentsCount = 0,
    this.onCommentTap,
    this.likesCount = 0,
    this.isLiked = false,
    this.onLikeTap,
    this.isSaved = false,
    this.onSaveTap,
    this.onShareTap,
    this.isReported = false,
    this.reportStatus,
    this.onReported,
  });

  @override
  State<_QuotePostCard> createState() => _QuotePostCardState();
}

class _QuotePostCardState extends State<_QuotePostCard> {
  // Status buka sementara: selalu mulai false saat baru dimuat / di-refresh
  bool _isRevealed = false;

  @override
  void didUpdateWidget(covariant _QuotePostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Jika postingan baru saja dilaporkan, langsung sembunyikan kartunya
    if (!oldWidget.isReported && widget.isReported) {
      _isRevealed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Jika sudah dilaporkan dan belum dibuka sementara, tampilkan kartu ringkas
    if (widget.isReported && !_isRevealed) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE6E5E2)),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: _chip,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.visibility_off_outlined,
                  size: 20,
                  color: _muted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Kamu melaporkan postingan ini',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5,
                          color: _ink,
                        ),
                      ),
                      TextSpan(
                        text: ' · ${_reportStatusLabel(widget.reportStatus)}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: _muted,
                        ),
                      ),
                    ],
                  ),
                  style: const TextStyle(height: 1.4),
                ),
              ),
              const SizedBox(width: 10),
              TextButton(
                onPressed: () => setState(() => _isRevealed = true),
                style: TextButton.styleFrom(
                  backgroundColor: _chip,
                  foregroundColor: _ink,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('Tampilkan'),
              ),
            ],
          ),
        ),
      );
    }

    final hasQuote = widget.quote != null && widget.quote!.trim().isNotEmpty;
    final hasCaption =
        widget.caption != null && widget.caption!.trim().isNotEmpty;
    final mainText =
        hasQuote ? widget.quote! : (hasCaption ? widget.caption! : _quoteText);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pita kecil saat postingan yang dilaporkan sedang dibuka sementara
            if (widget.isReported) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _chip,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.flag_outlined, size: 15, color: _muted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 4,
                        children: [
                          const Text(
                            'Sudah kamu laporkan ·',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: _muted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          InkWell(
                            onTap: () => setState(() => _isRevealed = false),
                            borderRadius: BorderRadius.circular(6),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 2,
                                vertical: 1,
                              ),
                              child: Text(
                                'Sembunyikan lagi',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: _ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: widget.linkToProfile ? widget.onProfileTap : null,
                    child: Row(
                      children: [
                        _Avatar(
                          size: widget.bigQuote ? 40 : 48,
                          colors: widget.avatarColors,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      widget.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily:
                                            widget.bigQuote ? _serif : null,
                                        fontWeight: widget.bigQuote
                                            ? FontWeight.w600
                                            : FontWeight.w700,
                                        fontSize: widget.bigQuote ? 17 : 16,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      '•  ${widget.handle}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: _muted,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Text(
                                    widget.time,
                                    style: const TextStyle(
                                      color: _muted,
                                      fontSize: 12,
                                      letterSpacing: 0.8,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (widget.postStatus == 'privat') ...[
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.lock_outline,
                                      size: 13,
                                      color: _muted,
                                    ),
                                    const SizedBox(width: 2),
                                    const Text(
                                      'Privat',
                                      style: TextStyle(
                                        color: _muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _PostMenuButton(
                  idPost: widget.idPost,
                  idUser: widget.idUser,
                  author: widget.name,
                  handle: widget.handle,
                  isOwner: widget.isOwner,
                  isReported: widget.isReported,
                  onBlock: widget.onBlock,
                  onEdit: widget.onEdit,
                  onDelete: widget.onDelete,
                  onReported: widget.onReported,
                ),
              ],
            ),
            if (widget.showBookBox && widget.bookName != null) ...[
              const SizedBox(height: 12),
              _RelatedBookCard(
                title: widget.bookName!,
                author: widget.bookAuthor,
                coverUrl: widget.bookCoverUrl,
                year: widget.bookYear,
                page: widget.bookPage,
                onTap: widget.onBookTap,
                backgroundColor: _chip,
                showBorder: false,
              ),
            ] else if (widget.showBookBox) ...[
              const SizedBox(height: 12),
              _BookBox(
                showLabel: widget.showReadingLabel,
                bigTitle: widget.bigQuote,
              ),
            ],
            const SizedBox(height: 10),
            if (!widget.bigQuote)
              const Icon(Icons.format_quote, color: _muted, size: 22),
            Padding(
              padding: EdgeInsets.symmetric(vertical: widget.bigQuote ? 10 : 4),
              child: _RichQuoteText(
                text: mainText,
                prefix: widget.bigQuote ? '“' : null,
                suffix: widget.bigQuote ? '”' : null,
                style: TextStyle(
                  fontFamily: _serif,
                  fontStyle: FontStyle.normal,
                  fontSize: widget.bigQuote ? 22 : 17,
                  height: widget.bigQuote ? 1.5 : 1.8,
                  color: _ink,
                ),
              ),
            ),
            if (hasQuote && hasCaption) ...[
              const SizedBox(height: 8),
              _RichQuoteText(
                text: widget.caption!,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.7,
                  color: _ink,
                ),
              ),
            ],
            const SizedBox(height: 12),
            _PostActions(
              likes: widget.likesCount,
              isLiked: widget.isLiked,
              comments: widget.commentsCount,
              isSaved: widget.isSaved,
              onLikeTap: widget.onLikeTap,
              onCommentTap: widget.onCommentTap,
              onSaveTap: widget.onSaveTap,
              onShareTap: widget.onShareTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _BookBox extends StatelessWidget {
  final bool showLabel;
  final bool bigTitle;
  const _BookBox({required this.showLabel, required this.bigTitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _chip,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _HujanCover(
            width: 56,
            height: 84,
            coverasset: 'assets/images/hujan.jpeg',
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showLabel)
                  const Text(
                    'MEMBACA',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 13,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                const Text(
                  'Hujan',
                  style: TextStyle(
                    fontFamily: _serif,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Text(
                  'Tere Liye',
                  style: TextStyle(color: _muted, fontSize: 16),
                ),
                const SizedBox(height: 6),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6E5E2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Selesai Membaca',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('5.0', style: TextStyle(fontSize: 16)),
                        Icon(Icons.star, size: 18),
                      ],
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
}

class _PostActions extends StatefulWidget {
  final int likes;
  final int? comments;
  final String? commentLabel;
  final bool showShare;
  final VoidCallback? onCommentTap;
  final bool isLiked;
  final VoidCallback? onLikeTap;
  final bool isSaved;
  final VoidCallback? onSaveTap;
  final VoidCallback? onShareTap;

  const _PostActions({
    required this.likes,
    this.comments,
    this.commentLabel,
    this.showShare = true,
    this.onCommentTap,
    this.isLiked = false,
    this.onLikeTap,
    this.isSaved = false,
    this.onSaveTap,
    this.onShareTap,
  });

  @override
  State<_PostActions> createState() => _PostActionsState();
}

class _PostActionsState extends State<_PostActions> {
  bool _liked = false;
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final isControlledLike = widget.onLikeTap != null;
    final liked = isControlledLike ? widget.isLiked : _liked;
    final likes = isControlledLike
        ? widget.likes
        : (widget.likes + (_liked ? 1 : 0));

    final isControlledSave = widget.onSaveTap != null;
    final saved = isControlledSave ? widget.isSaved : _saved;

    return Row(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: isControlledLike
              ? widget.onLikeTap
              : () => setState(() => _liked = !_liked),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                Icon(
                  liked ? Icons.favorite : Icons.favorite_border,
                  color: liked ? Colors.red : _ink,
                  size: 26,
                ),
                const SizedBox(width: 6),
                Text(
                  '$likes',
                  style: const TextStyle(fontSize: 16, color: _muted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: widget.onCommentTap,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                const Icon(Icons.mode_comment_outlined, size: 24),
                const SizedBox(width: 6),
                Text(
                  widget.commentLabel ?? '${widget.comments ?? 0}',
                  style: const TextStyle(fontSize: 16, color: _muted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: isControlledSave
                    ? widget.onSaveTap
                    : () => setState(() => _saved = !_saved),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: saved ? _ink : _chip,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        saved ? Icons.bookmark : Icons.bookmark_border,
                        size: 20,
                        color: saved ? Colors.white : _ink,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        saved ? 'Tersimpan' : '+ Simpan Kutipan',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: saved ? Colors.white : _ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.showShare) ...[
          const SizedBox(width: 6),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: widget.onShareTap,
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.share_outlined, color: _muted),
            ),
          ),
        ],
      ],
    );
  }
}

class _TabChips extends StatefulWidget {
  final List<String> labels;
  final Widget? trailing;
  final bool compact;
  final int? selectedIndex;
  final ValueChanged<int>? onSelected;

  const _TabChips({
    required this.labels,
    this.trailing,
    this.compact = false,
    this.selectedIndex,
    this.onSelected,
  });

  @override
  State<_TabChips> createState() => _TabChipsState();
}

class _TabChipsState extends State<_TabChips> {
  int _sel = 0;

  @override
  Widget build(BuildContext context) {
    final activeIndex = widget.selectedIndex ?? _sel;
    return SizedBox(
      height: widget.compact ? 40 : 50,
      child: Row(
        children: [
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: widget.labels.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(widget.labels[i]),
                selected: activeIndex == i,
                showCheckmark: false,
                onSelected: (_) {
                  if (widget.onSelected != null) {
                    widget.onSelected!(i);
                  } else {
                    setState(() => _sel = i);
                  }
                },
                selectedColor: _ink,
                backgroundColor: _chip,
                side: BorderSide.none,
                shape: const StadiumBorder(),
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compact ? 10 : 14,
                  vertical: widget.compact ? 4 : 10,
                ),
                labelStyle: TextStyle(
                  fontSize: widget.compact ? 13 : 16,
                  fontWeight: FontWeight.w500,
                  color: activeIndex == i ? Colors.white : _muted,
                ),
              ),
            ),
          ),
          if (widget.trailing != null) widget.trailing!,
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final double size;
  final List<Color> colors;
  final String? initials;
  final String? imageUrl; // isi bila pakai foto profil asli
  const _Avatar({required this.size, required this.colors, this.initials})
    : imageUrl = null;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        image: imageUrl == null
            ? null
            : DecorationImage(
                image: NetworkImage(imageUrl!),
                fit: BoxFit.cover,
              ),
      ),
      child: initials == null
          ? null
          : Text(
              initials!,
              style: TextStyle(
                color: Colors.white,
                fontFamily: _serif,
                fontStyle: FontStyle.italic,
                fontSize: size * 0.34,
              ),
            ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color bg, fg;
  final bool bold;
  final double fontSize;
  const _Pill({
    required this.label,
    required this.bg,
    required this.fg,
    this.bold = false,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _HujanCover extends StatelessWidget {
  final double width, height;
  final String? coverasset;

  const _HujanCover({
    required this.width,
    required this.height,
    this.coverasset,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(4),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
      image: coverasset == null
          ? null
          : DecorationImage(image: AssetImage(coverasset!), fit: BoxFit.cover),
      gradient: coverasset == null
          ? const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF4FB4D8), Color(0xFFBEE6F2)],
            )
          : null,
    );

    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: decoration,
      child: coverasset == null
          ? Text(
              'HUJAN',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: width * 0.2,
                letterSpacing: 0.5,
              ),
            )
          : null,
    );
  }
}

//  4. MENU TITIK TIGA + POPUP LAPORKAN
/// Tombol titik tiga di kanan atas postingan.
/// Saat ditekan muncul menu "Laporkan"; memilihnya membuka popup alasan.
class _PostMenuButton extends StatelessWidget {
  final int? idPost;
  final int? idUser;
  final String author;
  final String handle;
  final bool isOwner;
  final bool isReported;
  final VoidCallback? onBlock;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final ValueChanged<String>? onReported;

  const _PostMenuButton({
    required this.author,
    required this.handle,
    this.idPost,
    this.idUser,
    this.isOwner = false,
    this.isReported = false,
    this.onBlock,
    this.onEdit,
    this.onDelete,
    this.onReported,
  });

  Future<void> _onSelected(BuildContext context, String value) async {
    if (value == 'edit') {
      onEdit?.call();
    } else if (value == 'delete') {
      onDelete?.call();
    } else if (value == 'report') {
      if (isReported || idPost == null) return;
      final status = await showReportDialog(
        context,
        idPost: idPost!,
        author: author,
      );
      if (status != null) {
        onReported?.call(status);
      }
    } else if (value == 'block') {
      if (idUser == null) return;
      final ok = await showBlockDialog(
        context,
        idUser: idUser!,
        author: author,
        handle: handle,
      );
      if (ok == true) onBlock?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Opsi postingan',
      position: PopupMenuPosition.under,
      padding: EdgeInsets.zero,
      splashRadius: 20,
      color: Colors.white,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      icon: const Icon(Icons.more_horiz, color: _muted, size: 24),
      onSelected: (value) => _onSelected(context, value),
      itemBuilder: (_) {
        if (isOwner) {
          return const [
            PopupMenuItem<String>(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit_outlined, size: 20, color: _ink),
                  SizedBox(width: 10),
                  Text(
                    'Edit postingan',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuDivider(height: 1),
            PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline, size: 20, color: _danger),
                  SizedBox(width: 10),
                  Text(
                    'Hapus postingan',
                    style: TextStyle(
                      color: _danger,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ];
        }

        return [
          PopupMenuItem<String>(
            value: 'report',
            enabled: !isReported,
            child: Row(
              children: [
                Icon(
                  isReported ? Icons.flag : Icons.flag_outlined,
                  size: 20,
                  color: isReported ? _muted : _danger,
                ),
                const SizedBox(width: 10),
                Text(
                  isReported ? 'Sudah dilaporkan' : 'Laporkan postingan',
                  style: TextStyle(
                    color: isReported ? _muted : _danger,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const PopupMenuDivider(height: 1),
          PopupMenuItem<String>(
            value: 'block',
            child: Row(
              children: [
                const Icon(Icons.block, size: 20, color: _danger),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Blokir $handle',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _danger,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ];
      },
    );
  }
}

/// Dialog konfirmasi blokir akun. Panggilan API blokir dipusatkan di sini
/// dan mengembalikan true jika blokir berhasil tersimpan di backend.
Future<bool?> showBlockDialog(
  BuildContext context, {
  required int idUser,
  required String author,
  required String handle,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _BlockDialog(
      idUser: idUser,
      author: author,
      handle: handle,
    ),
  );
}

class _BlockDialog extends StatefulWidget {
  final int idUser;
  final String author;
  final String handle;

  const _BlockDialog({
    required this.idUser,
    required this.author,
    required this.handle,
  });

  @override
  State<_BlockDialog> createState() => _BlockDialogState();
}

class _BlockDialogState extends State<_BlockDialog> {
  bool _isSubmitting = false;
  String? _errorMessage;

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await PostService.blockUser(widget.idUser);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFDECEA),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.block, color: _danger, size: 26),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Blokir ${widget.author}?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: _serif,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Postingan ${widget.handle} tidak akan muncul lagi di feed-mu, dan akun ini '
                  'tidak bisa melihat profil maupun berinteraksi dengan kutipanmu.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDECEA),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _danger,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => Navigator.pop(context, false),
                        style: TextButton.styleFrom(
                          backgroundColor: _chip,
                          foregroundColor: _ink,
                          minimumSize: const Size(0, 46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _isSubmitting ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: _danger,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: _danger.withAlpha(150),
                          minimumSize: const Size(0, 46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Blokir'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ditampilkan di feed saat semua unggahan publik berasal dari akun yang diblokir.
class _BlockedNotice extends StatelessWidget {
  final VoidCallback onManageBlocked;
  const _BlockedNotice({required this.onManageBlocked});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            const Icon(Icons.block, size: 30, color: _muted),
            const SizedBox(height: 10),
            const Text(
              'Semua postingan tersembunyi',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: _serif,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Akun yang kamu blokir tidak ditampilkan di feed.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 14),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onManageBlocked,
              style: TextButton.styleFrom(
                backgroundColor: _chip,
                foregroundColor: _ink,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Kelola Akun Diblokir',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportResult {
  final String message;
  final String statusLaporan;
  const _ReportResult(this.message, this.statusLaporan);
}

Future<String?> showReportDialog(
  BuildContext context, {
  required int idPost,
  required String author,
}) async {
  final result = await showDialog<_ReportResult>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ReportDialog(idPost: idPost, author: author),
  );
  if (result == null || !context.mounted) return null;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(result.message)));

  return result.statusLaporan;
}

class _ReportDialog extends StatefulWidget {
  final int idPost;
  final String author;
  const _ReportDialog({required this.idPost, required this.author});

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  static const int _minOtherLength = 10;

  int? _selected;
  final _detailCtrl = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isOther => _selected == _reportReasons.length - 1;

  // Tombol Kirim Laporan hanya menyala jika alasan dipilih, tidak sedang loading,
  // dan khusus "Lainnya" teks minimal 10 karakter
  bool get _canSubmit {
    if (_isSubmitting || _selected == null) return false;
    if (_isOther) {
      return _detailCtrl.text.trim().length >= _minOtherLength;
    }
    return true;
  }

  @override
  void dispose() {
    _detailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final i = _selected;
    if (i == null || !_canSubmit) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final res = await PostService.reportPost(
        idPost: widget.idPost,
        reason: _reportReasons[i],
        detail: _isOther ? _detailCtrl.text.trim() : null,
      );
      if (!mounted) return;
      Navigator.pop(
        context,
        _ReportResult(
          res['message']?.toString() ??
              'Postingan berhasil dilaporkan. Terima kasih telah menjaga komunitas TaleMark.',
          res['status_laporan']?.toString() ?? 'baru',
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final trimmedLen = _detailCtrl.text.trim().length;
    final showMinHintWarning =
        _isOther && trimmedLen > 0 && trimmedLen < _minOtherLength;

    return PopScope(
      canPop: !_isSubmitting,
      child: Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.flag_outlined, color: _danger, size: 22),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Laporkan Postingan',
                        style: TextStyle(
                          fontFamily: _serif,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed:
                          _isSubmitting ? null : () => Navigator.pop(context),
                      icon: const Icon(Icons.close, size: 22, color: _muted),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilih alasan kamu melaporkan postingan dari ${widget.author}.',
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < _reportReasons.length; i++)
                  _ReasonTile(
                    label: _reportReasons[i],
                    selected: _selected == i,
                    onTap: _isSubmitting
                        ? () {}
                        : () => setState(() {
                              _selected = i;
                              _errorMessage = null;
                            }),
                  ),
                if (_isOther) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _detailCtrl,
                    enabled: !_isSubmitting,
                    maxLines: 3,
                    maxLength: 200,
                    onChanged: (_) => setState(() => _errorMessage = null),
                    style: const TextStyle(fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Tuliskan alasan pelaporanmu di sini...',
                      hintStyle: const TextStyle(color: _muted, fontSize: 14),
                      helperText: 'Berikan alasan minimal 10 karakter',
                      helperStyle: TextStyle(
                        color: showMinHintWarning ? _danger : _muted,
                        fontSize: 12.5,
                      ),
                      filled: true,
                      fillColor: _chip,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _ink, width: 1.2),
                      ),
                    ),
                  ),
                ],
                // Kotak pesan kegagalan (sudah dilaporkan / postingan hilang / tanpa koneksi)
                if (_errorMessage != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDECEA),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 18,
                          color: _danger,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: _danger,
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed:
                            _isSubmitting ? null : () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          backgroundColor: _chip,
                          foregroundColor: _ink,
                          minimumSize: const Size(0, 46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _canSubmit ? _submit : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: _ink,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xFFD0CFCB),
                          disabledForegroundColor: Colors.white,
                          minimumSize: const Size(0, 46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Kirim Laporan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReasonTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ReasonTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? _chip : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 22,
              color: selected ? _ink : _muted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: _ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//  5. BOTTOM SHEET: BAGIKAN KUTIPAN
Future<bool?> showShareQuoteSheet(
  BuildContext context, {
  int? idPost,
  String? initialCaption,
  String? initialStatus,
  String? initialUserName,
  String? initialUserHandle,
  int? initialLibraryBookId,
  String? initialBookTitle,
  String? initialBookAuthor,
  String? initialBookCoverUrl,
  String? initialBookYear,
  String? initialBookPage,
  int? initialIdBuku,
  String? initialBookSource,
  String? initialBookGenre,
  int? initialBookTotalPages,
  String? initialBookIsbn,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: _bg,
    showDragHandle: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => ShareQuoteSheet(
      idPost: idPost,
      initialCaption: initialCaption,
      initialStatus: initialStatus,
      initialUserName: initialUserName,
      initialUserHandle: initialUserHandle,
      initialLibraryBookId: initialLibraryBookId,
      initialBookTitle: initialBookTitle,
      initialBookAuthor: initialBookAuthor,
      initialBookCoverUrl: initialBookCoverUrl,
      initialBookYear: initialBookYear,
      initialBookPage: initialBookPage,
      initialIdBuku: initialIdBuku,
      initialBookSource: initialBookSource,
      initialBookGenre: initialBookGenre,
      initialBookTotalPages: initialBookTotalPages,
      initialBookIsbn: initialBookIsbn,
    ),
  );
}

class ShareQuoteSheet extends StatefulWidget {
  final int? idPost;
  final String? initialCaption;
  final String? initialStatus;
  final String? initialUserName;
  final String? initialUserHandle;
  final int? initialLibraryBookId;
  final String? initialBookTitle;
  final String? initialBookAuthor;
  final String? initialBookCoverUrl;
  final String? initialBookYear;
  final String? initialBookPage;
  final int? initialIdBuku;
  final String? initialBookSource;
  final String? initialBookGenre;
  final int? initialBookTotalPages;
  final String? initialBookIsbn;

  const ShareQuoteSheet({
    super.key,
    this.idPost,
    this.initialCaption,
    this.initialStatus,
    this.initialUserName,
    this.initialUserHandle,
    this.initialLibraryBookId,
    this.initialBookTitle,
    this.initialBookAuthor,
    this.initialBookCoverUrl,
    this.initialBookYear,
    this.initialBookPage,
    this.initialIdBuku,
    this.initialBookSource,
    this.initialBookGenre,
    this.initialBookTotalPages,
    this.initialBookIsbn,
  });

  @override
  State<ShareQuoteSheet> createState() => _ShareQuoteSheetState();
}

class _ShareQuoteSheetState extends State<ShareQuoteSheet> {
  late final _RichQuoteController _ctrl;
  bool _boldActive = false;
  bool _italicActive = false;
  bool _underlineActive = false;
  late bool _public;
  bool _isSubmitting = false;
  late String _userName;
  late String _userHandle;

  _ProfileJson? _selectedBook;
  bool _bookTouched = false;

  bool get _isEdit => widget.idPost != null;

  @override
  void initState() {
    super.initState();
    _ctrl = _RichQuoteController(text: widget.initialCaption ?? '');
    _ctrl.addListener(_syncFormatState);
    _public = (widget.initialStatus ?? 'public') == 'public';
    _userName = (widget.initialUserName?.trim() ?? '');
    _userHandle = (widget.initialUserHandle?.trim() ?? '');

    final initTitle = widget.initialBookTitle?.trim() ?? '';
    if (initTitle.isNotEmpty) {
      _selectedBook = {
        'library_book_id': widget.initialLibraryBookId,
        'book_title': initTitle,
        'book_author': widget.initialBookAuthor?.trim(),
        'book_cover_url': widget.initialBookCoverUrl?.trim(),
        'book_year': widget.initialBookYear?.trim(),
        'book_page': widget.initialBookPage?.trim(),
        'id_buku': widget.initialIdBuku,
        'book_source': widget.initialBookSource?.trim(),
        'book_genre': widget.initialBookGenre?.trim(),
        'book_total_pages': widget.initialBookTotalPages,
        'book_isbn': widget.initialBookIsbn?.trim(),
      };
    }

    if (_userName.isEmpty) {
      _loadUserName();
    }
  }

  Future<void> _loadUserName() async {
    final name = await AuthService.getUserName();
    if (mounted && name != null && name.isNotEmpty) {
      setState(() => _userName = name);
    }
  }

@override
  void dispose() {
    _ctrl.removeListener(_syncFormatState);
    _ctrl.dispose();
    super.dispose();
  }

  void _syncFormatState() {
    final flags = _ctrl.getActiveStyles();
    if (flags.bold != _boldActive ||
        flags.italic != _italicActive ||
        flags.underline != _underlineActive) {
      setState(() {
        _boldActive = flags.bold;
        _italicActive = flags.italic;
        _underlineActive = flags.underline;
      });
    }
  }

  void _applyFormat(String marker) {
    if (_isSubmitting) return;
    _ctrl.toggleFormat(marker);
    _syncFormatState();
  }

  Future<void> _openBookPicker() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showBookPickerSheet(
      context,
      initialBook: _selectedBook,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _selectedBook = picked;
      _bookTouched = true;
    });
  }

  void _removeSelectedBook() {
    setState(() {
      _selectedBook = null;
      _bookTouched = true;
    });
  }

  Future<void> _submitPost() async {
    final text = _ctrl.text.trim();
    if (_stripRichMarkers(text).trim().isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Tulis kutipan atau caption dulu ya.')),
        );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final status = _public ? 'public' : 'privat';
      final book = _selectedBook;
      final editBook = _bookTouched ? book : null;

      final message = _isEdit
          ? await PostService.updatePost(
              idPost: widget.idPost!,
              caption: text,
              postStatus: status,
              clearBook: _bookTouched && book == null,
              libraryBookId:
                  (editBook?['library_book_id'] as num?)?.toInt(),
              idBuku: (editBook?['id_buku'] as num?)?.toInt(),
              bookSource: editBook?['book_source']?.toString(),
              bookTitle: editBook?['book_title']?.toString(),
              bookAuthor: editBook?['book_author']?.toString(),
              bookCoverUrl: editBook?['book_cover_url']?.toString(),
              bookYear: editBook?['book_year']?.toString(),
              bookPage: editBook?['book_page']?.toString(),
              bookGenre: editBook?['book_genre']?.toString(),
              bookTotalPages:
                  (editBook?['book_total_pages'] as num?)?.toInt(),
              bookIsbn: editBook?['book_isbn']?.toString(),
            )
          : await PostService.createPost(
              caption: text,
              postStatus: status,
              libraryBookId: (book?['library_book_id'] as num?)?.toInt(),
              idBuku: (book?['id_buku'] as num?)?.toInt(),
              bookSource: book?['book_source']?.toString(),
              bookTitle: book?['book_title']?.toString(),
              bookAuthor: book?['book_author']?.toString(),
              bookCoverUrl: book?['book_cover_url']?.toString(),
              bookYear: book?['book_year']?.toString(),
              bookPage: book?['book_page']?.toString(),
              bookGenre: book?['book_genre']?.toString(),
              bookTotalPages: (book?['book_total_pages'] as num?)?.toInt(),
              bookIsbn: book?['book_isbn']?.toString(),
            );

      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final displayName = _userName.isNotEmpty ? _userName : 'Pembaca';
    final initialChar = displayName[0].toUpperCase();
    final book = _selectedBook;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD0CFCB),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    padding: const EdgeInsets.all(12),
                    onPressed:
                        _isSubmitting ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 22),
                  ),
                ),
                Text(
                  _isEdit ? 'Edit Unggahan' : 'Bagikan Kutipan',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE6E5E2)),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFE0A23B),
                        ),
                        child: _Avatar(
                          size: 46,
                          initials: initialChar,
                          colors: const [Color(0xFF2B2623), Color(0xFF2B2623)],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                if (_userHandle.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      _userHandle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: _muted,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.only(
                                left: 10,
                                right: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _chip,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFFE0DFDB),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _public ? Icons.public : Icons.lock_outline,
                                    size: 15,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _public ? 'Publik' : 'Privat',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  Transform.scale(
                                    scale: 0.75,
                                    child: Switch(
                                      value: _public,
                                      onChanged: _isSubmitting
                                          ? null
                                          : (v) => setState(() => _public = v),
                                      activeThumbColor: Colors.white,
                                      activeTrackColor: _ink,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: _chip,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE0DFDB)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _FmtButton(
                              active: _boldActive,
                              tooltip: 'Tebal',
                              onTap: _isSubmitting
                                  ? null
                                  : () => _applyFormat('**'),
                              child: const Text(
                                'B',
                                style: TextStyle(
                                  fontFamily: _serif,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            _FmtButton(
                              active: _italicActive,
                              tooltip: 'Miring',
                              onTap: _isSubmitting
                                  ? null
                                  : () => _applyFormat('*'),
                              child: const Text(
                                'I',
                                style: TextStyle(
                                  fontFamily: _serif,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            _FmtButton(
                              active: _underlineActive,
                              tooltip: 'Garis bawah',
                              onTap: _isSubmitting
                                  ? null
                                  : () => _applyFormat('__'),
                              child: const Text(
                                'U',
                                style: TextStyle(
                                  fontFamily: _serif,
                                  decoration: TextDecoration.underline,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.format_quote, color: _muted, size: 24),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _ctrl,
                    enabled: !_isSubmitting,
                    maxLines: null,
                    minLines: 4,
                    cursorColor: _accent,
                    style: const TextStyle(
                      fontFamily: _serif,
                      fontSize: 20,
                      height: 1.5,
                      fontStyle: FontStyle.normal,
                      color: _ink,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: 'Tulis kutipan atau refleksi bacaanmu…',
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (book != null)
                    _RelatedBookCard(
                      title: book['book_title']?.toString() ?? 'Buku',
                      author: book['book_author']?.toString(),
                      coverUrl: book['book_cover_url']?.toString(),
                      year: book['book_year']?.toString(),
                      page: book['book_page']?.toString(),
                      onEdit: _isSubmitting ? null : _openBookPicker,
                      onRemove: _isSubmitting ? null : _removeSelectedBook,
                    )
                  else
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _isSubmitting ? null : _openBookPicker,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFE6E5E2),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.menu_book_outlined,
                                size: 20,
                                color: _accent,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Tambah Buku Terkait (Opsional)',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: _ink,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.add_circle_outline,
                                size: 20,
                                color: _muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFE6E5E2))),
              ),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _isSubmitting ? null : _submitPost,
                  style: FilledButton.styleFrom(
                    backgroundColor: _ink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isEdit ? 'Simpan Perubahan' : 'Kirim Kutipan',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 20),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//komentar postingan
Future<bool?> showCommentsSheet(
  BuildContext context, {
  required int idPost,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _CommentsSheet(idPost: idPost),
  );
}

class _CommentsSheet extends StatefulWidget {
  final int idPost;
  const _CommentsSheet({required this.idPost});

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final TextEditingController _commentCtrl = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  List<Map<String, dynamic>> _comments = [];
  bool _isLoading = true;
  bool _isSending = false;
  bool _hasChanged = false;
  String? _errorMessage;
  String _currentUserName = 'Pengguna';

  int? _replyingToId;
  String? _replyingToName;

  // Menghitung total komentar utama ditambah seluruh balasannya
  int get _totalCommentsCount {
    int total = 0;
    for (final c in _comments) {
      total += 1; // 1 komentar utama
      if (c['replies'] is List) {
        total += (c['replies'] as List).length; // tambah jumlah balasannya
      }
    }
    return total;
  }

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadComments();
  }

  Future<void> _loadUserName() async {
    final name = await AuthService.getUserName();
    if (mounted && name != null && name.isNotEmpty) {
      setState(() => _currentUserName = name);
    }
  }

  Future<void> _loadComments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await PostService.getComments(widget.idPost);
      if (!mounted) return;
      setState(() {
        _comments = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _submit() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    try {
      final String msg;
      if (_replyingToId != null) {
        msg = await PostService.replyComment(
          idKomentar: _replyingToId!,
          reply: text,
        );
      } else {
        msg = await PostService.addComment(
          idPost: widget.idPost,
          comment: text,
        );
      }

      if (!mounted) return;
      _commentCtrl.clear();
      setState(() {
        _isSending = false;
        _replyingToId = null;
        _replyingToName = null;
        _hasChanged = true;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
      await _loadComments();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    }
  }

  Future<void> _deleteComment(int idKomentar) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Komentar?'),
        content: const Text('Komentar yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: _danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final msg = await PostService.deleteComment(idKomentar);
      if (!mounted) return;
      setState(() => _hasChanged = true);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
      await _loadComments();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    }
  }

// Menampilkan konfirmasi lalu menghapus satu balasan komentar milik sendiri
  Future<void> _deleteReply(int idKomentar, int replyIndex) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Balasan?'),
        content: const Text('Balasan yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: _danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final msg = await PostService.deleteReply(
        idKomentar: idKomentar,
        replyIndex: replyIndex,
      );
      if (!mounted) return;
      setState(() => _hasChanged = true);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
      await _loadComments();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    }
  }

  void _startReply(int idKomentar, String authorName) {
    setState(() {
      _replyingToId = idKomentar;
      _replyingToName = authorName;
    });
    _focusNode.requestFocus();
  }

  Future<void> _toggleLike({
  required int idKomentar,
  int replyIndex = -1,
}) async {
  try {
    final res = await PostService.toggleCommentLike(
      idKomentar: idKomentar,
      replyIndex: replyIndex,
    );
    if (!mounted) return;
    setState(() {
      for (final c in _comments) {
        if ((c['id_komentar'] as num).toInt() == idKomentar) {
          if (replyIndex == -1) {
            c['is_liked'] = res['liked'];
            c['likes_count'] = res['likes_count'];
          } else if (c['replies'] is List) {
            final list = c['replies'] as List;
            final pos = list.indexWhere(
            (item) =>
                item is Map &&
                (item['reply_index'] as num?)?.toInt() == replyIndex,
          );
          if (pos != -1) {
            final r = Map<String, dynamic>.from(list[pos] as Map);
            r['is_liked'] = res['liked'];
            r['likes_count'] = res['likes_count'];
            list[pos] = r;
          }
          }
          break;
        }
      }
    });
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
  }
}

Future<void> _openProfileFromComment(int idUser, String name) async {
    final blocked = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProfilePage(idUser: idUser),
      ),
    );
    if (!mounted) return;
    setState(() => _hasChanged = true);
    if (blocked == true) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$name diblokir')));
    }
    await _loadComments();
    // Jika postingan ikut tidak tersedia karena penulisnya diblokir, tutup lembar komentar
    if (blocked == true && _errorMessage != null && mounted) {
      Navigator.pop(context, true);
    }
  }

Widget _buildLikeButton({
  required int idKomentar,
  required int replyIndex,
  required bool liked,
  required int likesCount,
  double iconSize = 18,
  double fontSize = 13,
}) {
  return InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: () => _toggleLike(
      idKomentar: idKomentar,
      replyIndex: replyIndex,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            liked ? Icons.favorite : Icons.favorite_border,
            size: iconSize,
            color: liked ? Colors.red : _muted,
          ),
          const SizedBox(width: 5),
          Text(
            '$likesCount',
            style: TextStyle(color: _muted, fontSize: fontSize),
          ),
        ],
      ),
    ),
  );
}

  @override
  void dispose() {
    _commentCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final myInitial = _currentUserName.isNotEmpty
        ? _currentUserName[0].toUpperCase()
        : 'U';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, _hasChanged);
        }
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.74,
          child: Column(
            children: [
              // Garis pegangan atas (drag handle)
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 10),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _ink,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              // Judul: Komentar (jumlah)
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 14),
                child: Text(
                  'Komentar ($_totalCommentsCount)',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
              ),
              // Garis tipis dengan jarak tepi kiri & kanan (sesuai Figma)
              const Divider(
                height: 1,
                indent: 20,
                endIndent: 20,
                color: Color(0xFFEEECE8),
              ),
              // Daftar komentar
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: _ink))
                    : _errorMessage != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _errorMessage!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: _muted),
                                  ),
                                  const SizedBox(height: 12),
                                  FilledButton(
                                    onPressed: _loadComments,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _ink,
                                    ),
                                    child: const Text('Coba Lagi'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : _comments.isEmpty
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(24),
                                  child: Text(
                                    'Belum ada komentar.\nJadilah yang pertama menanggapi unggahan ini!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: _muted, height: 1.5),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                                itemCount: _comments.length,
                                separatorBuilder: (context, index) => const Divider(
                                  height: 30,
                                  thickness: 1,
                                  color: Color(0xFFEEECE8),
                                ),
                                itemBuilder: (_, i) => _buildCommentItem(_comments[i]),
                              ),
              ),
              // Penanda jika sedang membalas komentar seseorang
              if (_replyingToId != null)
                Container(
                  width: double.infinity,
                  color: _chip,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Membalas $_replyingToName',
                          style: const TextStyle(
                            fontSize: 13,
                            color: _muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => setState(() {
                          _replyingToId = null;
                          _replyingToName = null;
                        }),
                        child: const Icon(Icons.close, size: 18, color: _muted),
                      ),
                    ],
                  ),
                ),
              const Divider(
                height: 1,
                indent: 20,
                endIndent: 20,
                color: Color(0xFFEEECE8),
              ),
              // Kolom input komentar di bagian bawah
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                  child: Row(
                    children: [
                      _Avatar(
                        size: 38,
                        initials: myInitial,
                        colors: const [Color(0xFF5B3A29), Color(0xFFB08968)],
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.only(left: 16, right: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F2EF),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _commentCtrl,
                                  focusNode: _focusNode,
                                  textInputAction: TextInputAction.send,
                                  onSubmitted: (_) => _submit(),
                                  decoration: InputDecoration(
                                    hintText: _replyingToId != null
                                        ? 'Tulis balasan...'
                                        : 'Tulis komentar...',
                                    hintStyle: const TextStyle(
                                      color: _muted,
                                      fontSize: 14,
                                    ),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: _isSending ? null : _submit,
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: const BoxDecoration(
                                    color: _ink,
                                    shape: BoxShape.circle,
                                  ),
                                  child: _isSending
                                      ? const Padding(
                                          padding: EdgeInsets.all(8),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.arrow_upward,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommentItem(Map<String, dynamic> item) {
    final idKomentar = (item['id_komentar'] as num).toInt();
    final authorId = (item['id_user'] as num?)?.toInt();
    final authorName = item['author_name']?.toString() ?? 'Pengguna';
    final initial = authorName.isNotEmpty ? authorName[0].toUpperCase() : 'U';
    final timeAgo = item['time_ago']?.toString() ?? 'Baru saja';
    final commentText = item['comment']?.toString() ?? '';
    final isOwner = item['is_owner'] == true;
    final isPostAuthor = item['is_post_author'] == true;

    final List rawReplies =
        (item['replies'] is List) ? item['replies'] as List : [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: authorId != null
                  ? () => _openProfileFromComment(authorId, authorName)
                  : null,
              child: _Avatar(
                size: 38,
                initials: initial,
                colors: const [Color(0xFF4E342E), Color(0xFFA1887F)],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: authorId != null
                        ? () => _openProfileFromComment(authorId, authorName)
                        : null,
                    child: Text(
                      isPostAuthor ? '$authorName · Penulis' : authorName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: _ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    timeAgo,
                    style: const TextStyle(color: _muted, fontSize: 12.5),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    commentText,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      InkWell(
                        onTap: () => _startReply(idKomentar, authorName),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            'Balas',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      if (isOwner) ...[
                        const SizedBox(width: 16),
                        InkWell(
                          onTap: () => _deleteComment(idKomentar),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              'Hapus',
                              style: TextStyle(
                                color: _danger,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const Spacer(),
                      _buildLikeButton(
                        idKomentar: idKomentar,
                        replyIndex: -1,
                        liked: item['is_liked'] == true,
                        likesCount: (item['likes_count'] as num?)?.toInt() ?? 0,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        // Daftar balasan menjorok ke dalam dengan garis tipis di kiri (sesuai Figma)
        if (rawReplies.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 14),
            child: Container(
              padding: const EdgeInsets.only(left: 14),
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(color: Color(0xFFE5E4E0), width: 1.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int idx = 0; idx < rawReplies.length; idx++) ...[
                    _buildReplyItem(
                      idKomentar: idKomentar,
                      index: idx,
                      reply: Map<String, dynamic>.from(rawReplies[idx] as Map),
                    ),
                    if (idx < rawReplies.length - 1) const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildReplyItem({
    required int idKomentar,
    required int index,
    required Map<String, dynamic> reply,
  }) {
    final replyAuthor = reply['author_name']?.toString() ?? 'Balasan';
    final replyTime = reply['time_ago']?.toString() ?? 'Baru saja';
    final replyBody = reply['body']?.toString() ?? '';
    final initial = replyAuthor.isNotEmpty ? replyAuthor[0].toUpperCase() : 'B';
    final isOwner = reply['is_owner'] == true;
    final replyIdx = (reply['reply_index'] as num?)?.toInt() ?? index;
    final replyUserId = (reply['id_user'] as num?)?.toInt();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: replyUserId != null
              ? () => _openProfileFromComment(replyUserId, replyAuthor)
              : null,
          child: _Avatar(
            size: 32,
            initials: initial,
            colors: const [Color(0xFF6D4C41), Color(0xFFD7B899)],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: replyUserId != null
                    ? () => _openProfileFromComment(replyUserId, replyAuthor)
                    : null,
                child: Text(
                  replyAuthor,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: _ink,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                replyTime,
                style: const TextStyle(color: _muted, fontSize: 12),
              ),
              const SizedBox(height: 6),
              Text(
                replyBody,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: Color(0xFF222222),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  InkWell(
                    onTap: () => _startReply(idKomentar, replyAuthor),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'Balas',
                        style: TextStyle(
                          color: _muted,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  if (isOwner) ...[
                    const SizedBox(width: 16),
                    InkWell(
                      onTap: () => _deleteReply(idKomentar, replyIdx),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          'Hapus',
                          style: TextStyle(
                            color: _danger,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  _buildLikeButton(
                    idKomentar: idKomentar,
                    replyIndex: replyIdx,
                    liked: reply['is_liked'] == true,
                    likesCount: (reply['likes_count'] as num?)?.toInt() ?? 0,
                    iconSize: 17,
                    fontSize: 12.5,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}