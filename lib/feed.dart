<<<<<<< HEAD
import 'package:material_ui/material_ui.dart';
import 'services/auth_services.dart';
import 'services/post_service.dart';
void main() => runApp(
  const MaterialApp(debugShowCheckedModeBanner: false, home: FeedPage()),
);
=======
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'l10n/app_strings.dart';
>>>>>>> front-end_calvin

void main() => runApp(
      AppSettingsScope(
        notifier: AppSettings.instance,
        child: AnimatedBuilder(
          animation: AppSettings.instance,
          builder: (_, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.current,
            home: const FeedPage(),
          ),
        ),
      ),
    );

AppPalette get _p => AppSettings.instance.palette;
Color get _bg => _p.bg;
Color get _card => _p.card;
Color get _ink => _p.ink;
Color get _muted => _p.muted;
Color get _chip => _p.chip;
Color get _accent => _p.isDark
    ? const Color(0xFFF5A623)
    : (_p.index == 1 ? const Color(0xFF9C5205) : const Color(0xFFB45F06));
Color get _accentBg => _p.isDark
    ? const Color(0xFF2E2212)
    : (_p.index == 1 ? const Color(0xFFF1E2C1) : const Color(0xFFFCEFD2));
Color get _danger => _p.danger;
const _serif = 'Georgia';

String get _quoteText => AppStrings.t(
      'Bukan seberapa lama umat manusia bisa bertahan hidup sebagai ukuran kebahagiaan, '
          'tapi seberapa besar kemampuan mereka memeluk erat-erat semua hal menyakitkan yang mereka alami.',
      'Happiness is not measured by how long humanity can survive, '
          'but by how deeply they are able to embrace every painful thing they have lived through.',
    );

String get _descText => AppStrings.t(
      'Novel Hujan mengisahkan Lail yang berjuang mengatasi trauma masa lalu dan kerinduan '
          'mendalam pada sahabatnya, Esok. Di tengah dunia masa depan, Lail hampir menghapus '
          'ingatannya demi menghilangkan rasa sakit itu. Namun, ia akhirnya menyadari bahwa '
          'kebahagiaan sejati diraih dengan menerima dan berdamai dengan setiap kepedihan.',
      'The novel Hujan follows Lail as she struggles with past trauma and a deep longing '
          'for her friend, Esok. In a future world, Lail nearly erases her memories '
          'to escape the pain—only to realize that true happiness comes from '
          'accepting and making peace with every sorrow.',
    );

// Daftar alasan laporan (item terakhir harus "Lainnya")
List<String> get _reportReasons => [
      AppStrings.t('Spam atau promosi berlebihan', 'Spam or excessive promotion'),
      AppStrings.t('Pelecehan atau perundungan', 'Harassment or bullying'),
      AppStrings.t('Ujaran kebencian', 'Hate speech'),
      AppStrings.t(
        'Informasi palsu atau menyesatkan',
        'False or misleading information',
      ),
      AppStrings.t('Pelanggaran hak cipta', 'Copyright infringement'),
      AppStrings.t('Spoiler tanpa peringatan', 'Unmarked spoilers'),
      AppStrings.t('Lainnya', 'Other'),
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
  /// Handle akun yang diblokir (postingannya disembunyikan dari feed).
  final Set<String> _blocked = {};

  /// Data unggahan asli dari backend Laravel
  List<Map<String, dynamic>> _posts = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  // Mengambil daftar unggahan terbaru dari server
  Future<void> _loadPosts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await PostService.getPosts();
      if (!mounted) return;
      setState(() {
        _posts = data;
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
      idPost: post['id_post'] as int,
      initialCaption: post['caption']?.toString() ?? '',
      initialStatus: post['post_status']?.toString() ?? 'public',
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

  void _blockUser(String handle, String name) {
    if (!mounted) return;
    setState(() => _blocked.add(handle));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppStrings.t('$name diblokir', '$name blocked')),
          action: SnackBarAction(
            label: AppStrings.t('Urungkan', 'Undo'),
            onPressed: () {
              if (mounted) setState(() => _blocked.remove(handle));
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    final visiblePosts = _posts
        .where((p) => !_blocked.contains(p['author_handle']))
        .toList();
=======
    AppSettings.of(context);
    final julianBlocked = _blocked.contains('@julianm');
>>>>>>> front-end_calvin

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
<<<<<<< HEAD
        child: RefreshIndicator(
          onRefresh: _loadPosts,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              const _FeedHeader(),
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
=======
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const _FeedHeader(),
            const SizedBox(height: 6),
            _TabChips(
              labels: [
                AppStrings.t('Aktivitas', 'Activity'),
                AppStrings.t('Catatan Pinggir', 'Marginalia'),
                AppStrings.t('Klub', 'Clubs'),
              ],
              trailing: PopupMenuButton<String>(
                onSelected: (_) {},
                color: _card,
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'terbaru',
                    child: Text(AppStrings.t('Terbaru', 'Latest')),
                  ),
                  PopupMenuItem(
                    value: 'populer',
                    child: Text(AppStrings.t('Populer', 'Popular')),
                  ),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppStrings.t('TERBARU', 'LATEST'),
                        style: TextStyle(
                          color: _muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
>>>>>>> front-end_calvin
                        ),
                        Icon(Icons.keyboard_arrow_down, color: _muted),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
<<<<<<< HEAD
              _Composer(onPostCreated: _loadPosts),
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
              else if (visiblePosts.isEmpty)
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
                for (final post in visiblePosts) ...[
                  _QuotePostCard(
                    name: post['author_name']?.toString() ?? 'Pengguna',
                    handle: post['author_handle']?.toString() ?? '@reader',
                    time: post['created_at']?.toString() ?? '',
                    caption: post['caption']?.toString() ?? '',
                    postStatus: post['post_status']?.toString() ?? 'public',
                    isOwner: post['is_owner'] == true,
                    showBookBox: post['book_name'] != null,
                    bookName: post['book_name']?.toString(),
                    bookAuthor: post['book_author']?.toString(),
                    quote: post['isi_kutipan']?.toString(),
                    avatarColors: const [Color(0xFF5B3A29), Color(0xFFB08968)],
                    onBlock: () => _blockUser(
                      post['author_handle']?.toString() ?? '@reader',
                      post['author_name']?.toString() ?? 'Pengguna',
                    ),
                    onEdit: () => _editPost(post),
                    onDelete: () => _deletePost(post),
                  ),
                  const SizedBox(height: 16),
                ],
=======
              _QuotePostCard(
                name: 'Julian Mahesa',
                handle: '@julianm',
                time: AppStrings.t('2 JAM LALU', '2 HOURS AGO'),
                showReadingLabel: true,
                avatarColors: const [Color(0xFF5B3A29), Color(0xFFB08968)],
                onBlock: () => _blockUser('@julianm', 'Julian Mahesa'),
              ),
>>>>>>> front-end_calvin
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedHeader extends StatelessWidget {
  const _FeedHeader();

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
    AppSettings.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
      child: Row(
        children: [
          Expanded(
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
                        color: _ink,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        AppStrings.t('· LINIMASA', '· FEED'),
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
          _icon(Icons.search, () => _showFeedSearch(context)),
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
                  decoration: BoxDecoration(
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
  static void _showFeedSearch(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _card,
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
            Text(
              AppStrings.t('Cari di Linimasa', 'Search in Feed'),
              style: TextStyle(
                fontFamily: _serif,
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: _ink,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              autofocus: true,
              style: TextStyle(color: _ink),
              decoration: InputDecoration(
                hintText: AppStrings.t(
                  'Cari postingan, kutipan, atau penulis…',
                  'Search posts, quotes, or authors…',
                ),
                hintStyle: TextStyle(color: _muted, fontSize: 14),
                prefixIcon: Icon(Icons.search, color: _muted),
                filled: true,
                fillColor: _chip,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (query) {
                Navigator.pop(ctx);
                if (query.trim().isNotEmpty) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          AppStrings.t(
                            'Pencarian "$query" — fitur segera hadir',
                            'Search "$query" — feature coming soon',
                          ),
                        ),
                      ),
                    );
                }
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ── Notifikasi Feed ──
  static void _showFeedNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _card,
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
              Text(
                AppStrings.t('Notifikasi', 'Notifications'),
                style: TextStyle(
                  fontFamily: _serif,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 16),
              _notifTile(
                Icons.favorite,
                AppStrings.t(
                  'Nadia menyukai kutipanmu',
                  'Nadia liked your quote',
                ),
                AppStrings.t('18 menit lalu', '18 minutes ago'),
              ),
              _notifTile(
                Icons.person_add,
                AppStrings.t(
                  'Marcus mulai mengikutimu',
                  'Marcus started following you',
                ),
                AppStrings.t('1 jam lalu', '1 hour ago'),
              ),
              _notifTile(
                Icons.mode_comment_outlined,
                AppStrings.t(
                  'Julian mengomentari postinganmu',
                  'Julian commented on your post',
                ),
                AppStrings.t('2 jam lalu', '2 hours ago'),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    AppStrings.t('Tutup', 'Close'),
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
            decoration: BoxDecoration(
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
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _ink,
                  ),
                ),
                Text(time, style: TextStyle(fontSize: 12, color: _muted)),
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
      backgroundColor: _card,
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
              Text(
                AppStrings.t('Filter Linimasa', 'Filter Feed'),
                style: TextStyle(
                  fontFamily: _serif,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.auto_stories_outlined, color: _ink),
                title: Text(
                  AppStrings.t('Kutipan', 'Quotes'),
                  style: TextStyle(color: _ink),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          AppStrings.t(
                            'Filter: Kutipan — segera hadir',
                            'Filter: Quotes — coming soon',
                          ),
                        ),
                      ),
                    );
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.rate_review_outlined, color: _ink),
                title: Text(
                  AppStrings.t('Ulasan Buku', 'Book Reviews'),
                  style: TextStyle(color: _ink),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          AppStrings.t(
                            'Filter: Ulasan Buku — segera hadir',
                            'Filter: Book Reviews — coming soon',
                          ),
                        ),
                      ),
                    );
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.forum_outlined, color: _ink),
                title: Text(
                  AppStrings.t('Diskusi', 'Discussions'),
                  style: TextStyle(color: _ink),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          AppStrings.t(
                            'Filter: Diskusi — segera hadir',
                            'Filter: Discussions — coming soon',
                          ),
                        ),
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
  const _Composer({this.onPostCreated});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: _p.isDark ? Border.all(color: _p.border, width: 0.8) : null,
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
                  final created = await showShareQuoteSheet(context);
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
                  child: Text(
                    AppStrings.t(
                      'Bagikan kutipan atau refleksi bacaan hari ini…',
                      'Share a quote or reading reflection today…',
                    ),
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

// ═══════════════════════════════════════════════════════════════
//  2. PROFILE PAGE
// ═══════════════════════════════════════════════════════════════

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _following = false;

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            // top bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(Icons.arrow_back_ios_new, size: 18, color: _ink),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.share_outlined,
                      color: _muted,
                      size: 20,
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.more_vert, size: 20, color: _ink),
                  ),
                ],
              ),
            ),
            // avatar + follow
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const _Avatar(
                        size: 72,
                        colors: [Color(0xFF4E342E), Color(0xFFA1887F)],
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: _p.surfaceStrong,
                            shape: BoxShape.circle,
                            border: Border.all(color: _bg, width: 2),
                          ),
                          child: Icon(
                            Icons.verified,
                            color: _p.onPrimary,
                            size: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () => setState(() => _following = !_following),
                    icon: Icon(_following ? Icons.check : Icons.add, size: 16),
                    label: Text(
                      _following
                          ? AppStrings.t('Mengikuti', 'Following')
                          : AppStrings.t('Ikuti', 'Follow'),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: _following ? _chip : _p.surfaceStrong,
                      foregroundColor: _following ? _ink : _p.onPrimary,
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _chip,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {},
                      icon: Icon(
                        Icons.auto_stories_outlined,
                        size: 18,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Julian Mahesa',
                    style: TextStyle(
                      fontFamily: _serif,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '@julianm',
                    style: TextStyle(color: _muted, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.t(
                      'Menjelajahi fiksi spekulatif, arsitektur imajinasi, dan filsafat eksistensial. '
                          'Menulis catatan pinggir di malam hari.',
                      'Exploring speculative fiction, architectures of imagination, and existential philosophy. '
                          'Writing marginalia late at night.',
                    ),
                    style: TextStyle(fontSize: 14, height: 1.5, color: _p.body),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const _StatsCard(),
            const SizedBox(height: 12),
            _TabChips(
              compact: true,
              labels: [
                AppStrings.t('Semua Postingan', 'All Posts'),
                AppStrings.t('Catatan & Kutipan', 'Notes & Quotes'),
                AppStrings.t('Ulasan Buku', 'Book Reviews'),
              ],
            ),
            const SizedBox(height: 10),
            _QuotePostCard(
              name: 'Julian Mahesa',
              handle: '@julianm',
              time: AppStrings.t('2 JAM LALU', '2 HOURS AGO'),
              bigQuote: true,
              linkToProfile: false, // sudah di halaman profil
              avatarColors: const [Color(0xFF7CB342), Color(0xFF81D4FA)],
              // Setelah diblokir, kembali ke feed; feed yang menyembunyikan akunnya
              onBlock: () => Navigator.of(context).maybePop(true),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard();

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    Widget stat(String n, String l) => Expanded(
      child: Column(
        children: [
          Text(
            n,
            style: TextStyle(
              fontFamily: _serif,
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: _ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(l, style: TextStyle(color: _muted, fontSize: 12)),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: _chip,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            stat('42', AppStrings.t('Buku', 'Books')),
            stat('185', AppStrings.t('Kutipan', 'Quotes')),
            stat('1.2k', AppStrings.t('Pengikut', 'Followers')),
            stat('320', AppStrings.t('Mengikuti', 'Following')),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  3. SHARED: kartu kutipan, tab chips, aksi, avatar, dll.
// ═══════════════════════════════════════════════════════════════

class _QuotePostCard extends StatelessWidget {
  final String name, handle, time;
  final String? caption;
  final String? postStatus;
  final bool isOwner;
  final bool showBookBox;
  final String? bookName;
  final String? bookAuthor;
  final String? quote;
  final bool showReadingLabel;
  final bool bigQuote;
  final bool linkToProfile;
  final List<Color> avatarColors;
  final VoidCallback? onBlock;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _QuotePostCard({
    required this.name,
    required this.handle,
    required this.time,
    required this.avatarColors,
    this.caption,
    this.postStatus,
    this.isOwner = false,
    this.showBookBox = true,
    this.bookName,
    this.bookAuthor,
    this.quote,
    this.showReadingLabel = false,
    this.bigQuote = false,
    this.linkToProfile = true,
    this.onBlock,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    final hasQuote = quote != null && quote!.trim().isNotEmpty;
    final hasCaption = caption != null && caption!.trim().isNotEmpty;
    final mainText = hasQuote ? quote! : (hasCaption ? caption! : _quoteText);

=======
    AppSettings.of(context);
>>>>>>> front-end_calvin
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: _p.isDark ? Border.all(color: _p.border, width: 0.8) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: linkToProfile
                        ? () async {
                            final blocked = await Navigator.of(context)
                                .push<bool>(
                                  MaterialPageRoute(
                                    builder: (_) => const ProfilePage(),
                                  ),
                                );
                            if (blocked == true) onBlock?.call();
                          }
                        : null,
                    child: Row(
                      children: [
                        _Avatar(size: bigQuote ? 40 : 48, colors: avatarColors),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: bigQuote ? _serif : null,
                                        fontWeight: bigQuote
                                            ? FontWeight.w600
                                            : FontWeight.w700,
                                        fontSize: bigQuote ? 17 : 16,
                                        color: _ink,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      '•  $handle',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: _muted,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
<<<<<<< HEAD
                              Row(
                                children: [
                                  Text(
                                    time,
                                    style: const TextStyle(
                                      color: _muted,
                                      fontSize: 12,
                                      letterSpacing: 0.8,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (postStatus == 'privat') ...[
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
=======
                              Text(
                                time,
                                style: TextStyle(
                                  color: _muted,
                                  fontSize: 13,
                                  letterSpacing: 1.2,
                                  fontWeight: FontWeight.w600,
                                ),
>>>>>>> front-end_calvin
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _PostMenuButton(
                  author: name,
                  handle: handle,
                  isOwner: isOwner,
                  onBlock: onBlock,
                  onEdit: onEdit,
                  onDelete: onDelete,
                ),
              ],
            ),
            if (showBookBox && bookName != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _chip,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bookName!,
                      style: const TextStyle(
                        fontFamily: _serif,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (bookAuthor != null && bookAuthor!.isNotEmpty)
                      Text(
                        bookAuthor!,
                        style: const TextStyle(color: _muted, fontSize: 14),
                      ),
                  ],
                ),
              ),
            ] else if (showBookBox) ...[
              const SizedBox(height: 12),
              _BookBox(showLabel: showReadingLabel, bigTitle: bigQuote),
            ],
            const SizedBox(height: 10),
            if (!bigQuote) Icon(Icons.format_quote, color: _muted, size: 22),
            Padding(
              padding: EdgeInsets.symmetric(vertical: bigQuote ? 10 : 4),
              child: Text(
                bigQuote ? '“$mainText”' : mainText,
                style: TextStyle(
                  fontFamily: _serif,
                  fontStyle: FontStyle.italic,
                  fontSize: bigQuote ? 22 : 17,
                  height: bigQuote ? 1.5 : 1.8,
                  color: _ink,
                ),
              ),
            ),
<<<<<<< HEAD
            if (hasQuote && hasCaption) ...[
              const SizedBox(height: 8),
              Text(caption!, style: const TextStyle(fontSize: 14, height: 1.7)),
            ],
=======
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: bigQuote ? 14 : 28),
              decoration: BoxDecoration(
                color: _chip,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                AppStrings.t('AKHIR', 'ENDING'),
                style: TextStyle(
                  color: _muted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _descText,
              style: TextStyle(fontSize: 14, height: 2.0, color: _p.body),
            ),
>>>>>>> front-end_calvin
            const SizedBox(height: 12),
            const _PostActions(likes: 0, comments: 0),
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
    AppSettings.of(context);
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
                  Text(
                    AppStrings.t('MEMBACA', 'READING'),
                    style: TextStyle(
                      color: _muted,
                      fontSize: 13,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Text(
                  'Hujan',
                  style: TextStyle(
                    fontFamily: _serif,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
                Text(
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
                        color: _p.track,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        AppStrings.t('Selesai Membaca', 'Finished Reading'),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: _ink,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('5.0', style: TextStyle(fontSize: 16, color: _ink)),
                        Icon(Icons.star, size: 18, color: _ink),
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

  const _PostActions({required this.likes, this.comments})
    : commentLabel = null,
      showShare = true;

  @override
  State<_PostActions> createState() => _PostActionsState();
}

class _PostActionsState extends State<_PostActions> {
  bool _liked = false;
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final likes = widget.likes + (_liked ? 1 : 0);
    return Row(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _liked = !_liked),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                Icon(
                  _liked ? Icons.favorite : Icons.favorite_border,
                  color: _liked ? _danger : _ink,
                  size: 26,
                ),
                const SizedBox(width: 6),
                Text(
                  '$likes',
                  style: TextStyle(fontSize: 16, color: _muted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Row(
          children: [
            Icon(Icons.mode_comment_outlined, size: 24, color: _ink),
            const SizedBox(width: 6),
            Text(
              widget.commentLabel ?? '${widget.comments ?? 0}',
              style: TextStyle(fontSize: 16, color: _muted),
            ),
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => _saved = !_saved),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _chip,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _saved ? Icons.bookmark : Icons.bookmark_border,
                        size: 20,
                        color: _ink,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _saved
                            ? AppStrings.t('Tersimpan', 'Saved')
                            : AppStrings.t('+ Simpan Kutipan', '+ Save Quote'),
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: _ink,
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
          const SizedBox(width: 10),
          Icon(Icons.share_outlined, color: _muted),
        ],
      ],
    );
  }
}

class _TabChips extends StatefulWidget {
  final List<String> labels;
  final Widget? trailing;
  final bool compact;
  const _TabChips({required this.labels, this.trailing, this.compact = false});

  @override
  State<_TabChips> createState() => _TabChipsState();
}

class _TabChipsState extends State<_TabChips> {
  int _sel = 0;

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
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
                selected: _sel == i,
                showCheckmark: false,
                onSelected: (_) => setState(() => _sel = i),
                selectedColor: _p.surfaceStrong,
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
                  color: _sel == i ? _p.onPrimary : _muted,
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

// ═══════════════════════════════════════════════════════════════
//  4. MENU TITIK TIGA + POPUP LAPORKAN
// ═══════════════════════════════════════════════════════════════

/// Tombol titik tiga di kanan atas postingan.
/// Saat ditekan muncul menu "Laporkan"; memilihnya membuka popup alasan.
class _PostMenuButton extends StatelessWidget {
  final String author;
  final String handle;
  final bool isOwner;
  final VoidCallback? onBlock;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _PostMenuButton({
    required this.author,
    required this.handle,
    this.isOwner = false,
    this.onBlock,
    this.onEdit,
    this.onDelete,
  });

  Future<void> _onSelected(BuildContext context, String value) async {
    if (value == 'edit') {
      onEdit?.call();
    } else if (value == 'delete') {
      onDelete?.call();
    } else if (value == 'report') {
      await showReportDialog(context, author: author);
    } else if (value == 'block') {
      final ok = await showBlockDialog(context, author: author, handle: handle);
      if (ok == true) onBlock?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return PopupMenuButton<String>(
      tooltip: AppStrings.t('Opsi postingan', 'Post options'),
      position: PopupMenuPosition.under,
      padding: EdgeInsets.zero,
      splashRadius: 20,
      color: _card,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      icon: Icon(Icons.more_horiz, color: _muted, size: 24),
      onSelected: (value) => _onSelected(context, value),
<<<<<<< HEAD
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
          const PopupMenuItem<String>(
            value: 'report',
            child: Row(
              children: [
                Icon(Icons.flag_outlined, size: 20, color: _danger),
                SizedBox(width: 10),
                Text(
                  'Laporkan postingan',
=======
      itemBuilder: (_) => [
        PopupMenuItem<String>(
          value: 'report',
          child: Row(
            children: [
              Icon(Icons.flag_outlined, size: 20, color: _danger),
              const SizedBox(width: 10),
              Text(
                AppStrings.t('Laporkan postingan', 'Report post'),
                style: TextStyle(
                  color: _danger,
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
              Icon(Icons.block, size: 20, color: _danger),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  AppStrings.t('Blokir $handle', 'Block $handle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
>>>>>>> front-end_calvin
                  style: TextStyle(
                    color: _danger,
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

/// Dialog konfirmasi blokir akun. Mengembalikan true jika pengguna menekan "Blokir".
Future<bool?> showBlockDialog(
  BuildContext context, {
  required String author,
  required String handle,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: _card,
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
                  decoration: BoxDecoration(
                    color: _p.isDark
                        ? _danger.withAlpha(32)
                        : const Color(0xFFFDECEA),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.block, color: _danger, size: 26),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.t('Blokir $author?', 'Block $author?'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: _serif,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.t(
                  'Postingan $handle tidak akan muncul lagi di linimasamu, dan akun ini '
                      'tidak bisa melihat profil maupun berinteraksi dengan kutipanmu.',
                  'Posts from $handle will no longer appear in your feed, and this account '
                      'won\'t be able to view your profile or interact with your quotes.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _muted,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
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
                      child: Text(AppStrings.t('Batal', 'Cancel')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: _danger,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: Text(AppStrings.t('Blokir', 'Block')),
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

/// Ditampilkan di feed saat semua akun yang ada sudah diblokir.
class _BlockedNotice extends StatelessWidget {
  final VoidCallback onReset;
  const _BlockedNotice({required this.onReset});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Icon(Icons.block, size: 30, color: _muted),
            const SizedBox(height: 10),
            Text(
              AppStrings.t('Semua postingan tersembunyi', 'All posts hidden'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: _serif,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              AppStrings.t(
                'Akun yang kamu blokir tidak ditampilkan di linimasa.',
                'Blocked accounts are not shown in your feed.',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 14),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onReset,
              style: TextButton.styleFrom(foregroundColor: _ink),
              child: Text(
                AppStrings.t('Buka blokir semua', 'Unblock all'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportData {
  final String reason;
  final String detail;
  const _ReportData(this.reason, this.detail);
}

Future<void> showReportDialog(
  BuildContext context, {
  required String author,
}) async {
  final data = await showDialog<_ReportData>(
    context: context,
    builder: (_) => _ReportDialog(author: author),
  );
  if (data == null || !context.mounted) return;

  // TODO: kirim data.reason dan data.detail ke backend
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          AppStrings.t(
            'Laporan terkirim. Terima kasih telah menjaga komunitas TaleMark.',
            'Report sent. Thank you for helping keep the TaleMark community safe.',
          ),
        ),
      ),
    );
}

class _ReportDialog extends StatefulWidget {
  final String author;
  const _ReportDialog({required this.author});

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  int? _selected;
  final _detailCtrl = TextEditingController();

  bool get _isOther => _selected == _reportReasons.length - 1;

  @override
  void dispose() {
    _detailCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final i = _selected;
    if (i == null) return;
    Navigator.pop(
      context,
      _ReportData(_reportReasons[i], _detailCtrl.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final reasons = _reportReasons;
    return Dialog(
      backgroundColor: _card,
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
                  Icon(Icons.flag_outlined, color: _danger, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppStrings.t('Laporkan Postingan', 'Report Post'),
                      style: TextStyle(
                        fontFamily: _serif,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: _ink,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, size: 22, color: _muted),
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
                AppStrings.t(
                  'Pilih alasan kamu melaporkan postingan dari ${widget.author}.',
                  'Select a reason for reporting ${widget.author}\'s post.',
                ),
                style: TextStyle(
                  color: _muted,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < reasons.length; i++)
                _ReasonTile(
                  label: reasons[i],
                  selected: _selected == i,
                  onTap: () => setState(() => _selected = i),
                ),
              if (_isOther) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: _detailCtrl,
                  maxLines: 3,
                  maxLength: 200,
                  style: TextStyle(fontSize: 15, color: _ink),
                  decoration: InputDecoration(
                    hintText: AppStrings.t(
                      'Ceritakan singkat alasanmu (opsional)',
                      'Briefly describe your reason (optional)',
                    ),
                    hintStyle: TextStyle(color: _muted, fontSize: 14),
                    filled: true,
                    fillColor: _chip,
                    contentPadding: const EdgeInsets.all(14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: _ink, width: 1.2),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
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
                      child: Text(AppStrings.t('Batal', 'Cancel')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: _selected == null ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: _p.surfaceStrong,
                        foregroundColor: _p.onPrimary,
                        disabledBackgroundColor: _p.track,
                        disabledForegroundColor: _muted,
                        minimumSize: const Size(0, 46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: Text(
                        AppStrings.t('Kirim Laporan', 'Submit Report'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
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

// ═══════════════════════════════════════════════════════════════
//  5. BOTTOM SHEET: BAGIKAN KUTIPAN (ukuran diperkecil)
// ═══════════════════════════════════════════════════════════════

Future<bool?> showShareQuoteSheet(
  BuildContext context, {
  int? idPost,
  String? initialCaption,
  String? initialStatus,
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
    ),
  );
}

class _Tag {
  final String label;
  final bool mood;
  const _Tag(this.label, {this.mood = false});
}

class ShareQuoteSheet extends StatefulWidget {
  final int? idPost;
  final String? initialCaption;
  final String? initialStatus;

  const ShareQuoteSheet({
    super.key,
    this.idPost,
    this.initialCaption,
    this.initialStatus,
  });

  @override
  State<ShareQuoteSheet> createState() => _ShareQuoteSheetState();
}

class _ShareQuoteSheetState extends State<ShareQuoteSheet> {
  late final TextEditingController _ctrl;
  late bool _public;
  bool _bold = false, _italic = true, _underline = false;
  bool _isSubmitting = false;
  String _userName = 'Pengguna';

  final List<_Tag> _tags = [
    _Tag(AppStrings.t('#KotaDanKeinginan', '#CityAndLonging')),
    _Tag(AppStrings.t('Suasana: Kopi & Hujan', 'Mood: Coffee & Rain'), mood: true),
  ];

  bool get _isEdit => widget.idPost != null;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialCaption ?? '');
    _public = (widget.initialStatus ?? 'public') == 'public';
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final name = await AuthService.getUserName();
    if (mounted && name != null && name.isNotEmpty) {
      setState(() => _userName = name);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submitPost() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) {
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
      final message = _isEdit
          ? await PostService.updatePost(
              idPost: widget.idPost!,
              caption: text,
              postStatus: status,
            )
          : await PostService.createPost(
              caption: text,
              postStatus: status,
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

  Future<void> _addMood() async {
    final c = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _card,
        title: Text(
          AppStrings.t('Tambah Mood', 'Add Mood'),
          style: TextStyle(color: _ink),
        ),
        content: TextField(
          controller: c,
          autofocus: true,
          style: TextStyle(color: _ink),
          decoration: InputDecoration(
            hintText: AppStrings.t('mis. Senja', 'e.g. Dusk'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.t('Batal', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: Text(AppStrings.t('Tambah', 'Add')),
          ),
        ],
      ),
    );
    c.dispose();
    if (result != null && result.isNotEmpty) {
      setState(
        () => _tags.add(
          _Tag(
            AppStrings.t('Suasana: $result', 'Mood: $result'),
            mood: true,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final initialChar = _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U';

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
                color: _p.switchOff,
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
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, size: 22, color: _ink),
                  ),
                ),
                Text(
<<<<<<< HEAD
                  _isEdit ? 'Edit Unggahan' : 'Bagikan Kutipan',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
=======
                  AppStrings.t('Bagikan Kutipan', 'Share Quote'),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: _ink,
>>>>>>> front-end_calvin
                  ),
                ),
              ],
            ),
          ),
<<<<<<< HEAD
          const Divider(height: 1, color: Color(0xFFE6E5E2)),
=======
          Divider(height: 1, color: _p.divider),
          // body
>>>>>>> front-end_calvin
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
<<<<<<< HEAD
                            Text(
                              _userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
=======
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Julian Mahesa',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: _ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    '@julianm',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: _muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
>>>>>>> front-end_calvin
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
                                  color: _p.border,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _public ? Icons.public : Icons.lock_outline,
                                    size: 15,
                                    color: _ink,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _public
                                        ? AppStrings.t('Publik', 'Public')
                                        : AppStrings.t('Privat', 'Private'),
                                    style: TextStyle(fontSize: 13, color: _ink),
                                  ),
                                  Transform.scale(
                                    scale: 0.75,
                                    child: Switch(
                                      value: _public,
                                      onChanged: (v) =>
                                          setState(() => _public = v),
                                      activeThumbColor: _p.onPrimary,
                                      activeTrackColor: _p.surfaceStrong,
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: _chip,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _p.border),
                        ),
                        child: Row(
                          children: [
                            _FmtButton(
                              active: _bold,
                              onTap: () => setState(() => _bold = !_bold),
                              child: Text(
                                'B',
                                style: TextStyle(
                                  fontFamily: _serif,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: _ink,
                                ),
                              ),
                            ),
                            _FmtButton(
                              active: _italic,
                              onTap: () => setState(() => _italic = !_italic),
                              child: Text(
                                'I',
                                style: TextStyle(
                                  fontFamily: _serif,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: _ink,
                                ),
                              ),
                            ),
                            _FmtButton(
                              active: _underline,
                              onTap: () =>
                                  setState(() => _underline = !_underline),
                              child: Text(
                                'U',
                                style: TextStyle(
                                  fontFamily: _serif,
                                  decoration: TextDecoration.underline,
                                  fontSize: 16,
                                  color: _ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.format_quote, color: _muted, size: 24),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _ctrl,
                    maxLines: null,
                    minLines: 4,
                    cursorColor: _accent,
                    style: TextStyle(
                      fontFamily: _serif,
                      fontSize: 20,
                      height: 1.5,
                      color: _ink,
                      fontWeight: _bold ? FontWeight.w700 : FontWeight.w400,
                      fontStyle: _italic ? FontStyle.italic : FontStyle.normal,
                      decoration: _underline
                          ? TextDecoration.underline
                          : TextDecoration.none,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
<<<<<<< HEAD
                      hintText: 'Tulis kutipan atau refleksi bacaanmu…',
                    ),
                  ),
                  const SizedBox(height: 12),
=======
                      hintText: AppStrings.t(
                        'Tulis kutipan…',
                        'Write a quote…',
                      ),
                      hintStyle: TextStyle(color: _muted),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // related book
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _p.border),
                    ),
                    child: Row(
                      children: [
                        const _HujanCover(width: 42, height: 63),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  _Pill(
                                    label: AppStrings.t(
                                      'BUKU TERKAIT',
                                      'RELATED BOOK',
                                    ),
                                    bg: _accentBg,
                                    fg: _accent,
                                    bold: true,
                                    fontSize: 11,
                                  ),
                                  Text(
                                    AppStrings.t('Hal. 42', 'p. 42'),
                                    style: TextStyle(
                                      color: _muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Hujan',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _ink,
                                ),
                              ),
                              Text(
                                'Tere Liye  •  2016',
                                style: TextStyle(color: _muted, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: Icon(
                            Icons.edit_outlined,
                            color: _muted,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // tags
>>>>>>> front-end_calvin
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final t in _tags)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: t.mood ? _accentBg : _chip,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                t.mood ? '☕ ${t.label}' : '🏷️ ${t.label}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: t.mood ? _accent : _ink,
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () => setState(() => _tags.remove(t)),
                                child: Icon(
                                  Icons.close,
                                  size: 14,
                                  color: t.mood ? _accent : _muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      TextButton(
                        onPressed: _addMood,
                        style: TextButton.styleFrom(foregroundColor: _accent),
                        child: Text(
                          AppStrings.t('+ Tambah Mood', '+ Add Mood'),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: _p.divider)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
<<<<<<< HEAD
                onPressed: _isSubmitting ? null : _submitPost,
=======
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          AppStrings.t(
                            'Kutipan berhasil diposting!',
                            'Quote posted successfully!',
                          ),
                        ),
                      ),
                    );
                },
>>>>>>> front-end_calvin
                style: FilledButton.styleFrom(
                  backgroundColor: _p.surfaceStrong,
                  foregroundColor: _p.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
<<<<<<< HEAD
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
=======
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.t('Kirim Kutipan', 'Post Quote'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
>>>>>>> front-end_calvin
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FmtButton extends StatelessWidget {
  final Widget child;
  final bool active;
  final VoidCallback onTap;
  const _FmtButton({
    required this.child,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 40,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? _card : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: child,
      ),
    );
  }
}
