<<<<<<< HEAD
import 'package:material_ui/material_ui.dart';
=======
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
>>>>>>> front-end_calvin

import 'app_theme.dart';
import 'l10n/app_strings.dart';
import 'login_screen.dart';
import 'services/account_service.dart';
import 'services/auth_services.dart';
import 'widgets/setting_screen.dart';

// ─────────────────────── Konstanta desain ───────────────────────
AppPalette get _p => AppSettings.instance.palette;
Color get _kBg => _p.bg;
Color get _kCard => _p.card;
Color get _kInk => _p.ink;
Color get _kMuted => _p.muted;
Color get _kBody => _p.body;
Color get _kTrack => _p.track;
Color get _kInset => _p.inset;
const _kSerif = 'Newsreader';
const _kSans = 'Inter';

void main() {
  runApp(
    AppSettingsScope(
      notifier: AppSettings.instance,
      child: AnimatedBuilder(
        animation: AppSettings.instance,
        builder: (_, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.current,
          home: const AccountScreen(),
        ),
      ),
    ),
  );
}

BoxDecoration _cardDecoration() => BoxDecoration(
<<<<<<< HEAD
  color: _kCard,
  borderRadius: BorderRadius.circular(16),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withAlpha(10),
      blurRadius: 12,
      offset: const Offset(0, 2),
    ),
  ],
);

// ─────────────────────── Data profil & feed (dummy) ───────────────────────
const _kName = 'Reader';
final _kHandle = '@${_kName.toLowerCase().replaceAll(' ', '')}';
const _kBio =
    'Collecting editions, marginalia, and quiet hours. 34 books read this year.';

enum _PostKind { finished, notes }

class _FeedPost {
  final _PostKind kind;
  final String time; // '2 hours ago'
  final String detail; // 'Milan, Italy' atau 'Page 112'
  final String bookTitle;
  final String author;
  final double rating; // dipakai untuk post "finished"
  final String? coverAsset;
  final String text; // ulasan atau kutipan
  final String? marginalia; // catatan tepi (post "notes")
  final int likes;
  final int comments;

  const _FeedPost({
    required this.kind,
    required this.time,
    required this.detail,
    required this.bookTitle,
    required this.author,
    required this.text,
    this.coverAsset,
    this.rating = 0,
    this.marginalia,
    this.likes = 0,
    this.comments = 0,
  });
}

const List<_FeedPost> _posts = [
  _FeedPost(
    kind: _PostKind.finished,
    time: '2 hours ago',
    detail: 'page 112',
    bookTitle: 'Bumi Manusia',
    author: 'Pramoedya Ananta Toer',
    coverAsset: 'assets/images/bumi_manusia.jpg',
    rating: 5.0,
    text: 'Buku yang sangat membuka mata tentang sejarah dan budaya Indonesia. Sangat direkomendasikan untuk dibaca.',
    likes: 42,
    comments: 9,
  ),
  _FeedPost(
    kind: _PostKind.notes,
    time: '5 hours ago',
    detail: 'Page 112',
    bookTitle: 'Sapiens: A Brief History of Humankind',
    author: 'Yuval Noah Harari',
    coverAsset: 'assets/images/sapiens.jpg',
    text: 'Manusia adalah makhluk yang luar biasa kompleks. Buku ini memberikan wawasan mendalam tentang evolusi dan sejarah umat manusia.',
    marginalia: 'Penting untuk memahami konteks sejarah agar tidak mengulang kesalahan yang sama.',
  ),
];
=======
      color: _kCard,
      borderRadius: BorderRadius.circular(16),
      border: _p.isDark ? Border.all(color: _p.border, width: 0.8) : null,
      boxShadow: _p.isDark
          ? null
          : [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
    );
>>>>>>> front-end_calvin

// ─────────────────────── Account Screen ───────────────────────
class AccountScreen extends StatefulWidget {
  final bool showBottomNav;
  final ValueChanged<int>? onNavTap;

  const AccountScreen({super.key, this.showBottomNav = true, this.onNavTap});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  AccountProfile? _profile;
  List<FeedPostItem> _posts = const [];
  String? _fallbackName;
  bool _loading = true;
  String? _error;
  String _feedScope = 'following';

  @override
  void initState() {
    super.initState();
    _loadAccountData();
  }

  Future<void> _loadAccountData() async {
    final storedName = await AuthService.getUserName();
    if (mounted && _fallbackName == null) {
      setState(() => _fallbackName = storedName);
    }

    try {
      final results = await Future.wait([
        AccountService.getProfile(),
        AccountService.getAccountFeed(scope: _feedScope),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = results[0] as AccountProfile;
        _posts = results[1] as List<FeedPostItem>;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _switchFeedScope() async {
    final nextScope = _feedScope == 'following' ? 'mine' : 'following';
    setState(() => _feedScope = nextScope);
    try {
      final items = await AccountService.getAccountFeed(scope: nextScope);
      if (!mounted) return;
      setState(() => _posts = items);
    } catch (_) {}
  }

  Future<void> _openNotifications() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _NotificationsSheet(
        onUnreadChanged: (count) {
          if (_profile != null && mounted) {
            setState(() {
              _profile = AccountProfile(
                id: _profile!.id,
                name: _profile!.name,
                username: _profile!.username,
                handle: _profile!.handle,
                bio: _profile!.bio,
                avatarUrl: _profile!.avatarUrl,
                initial: _profile!.initial,
                isVerified: _profile!.isVerified,
                booksCount: _profile!.booksCount,
                followersCount: _profile!.followersCount,
                followingCount: _profile!.followingCount,
                postsCount: _profile!.postsCount,
                unreadNotificationsCount: count,
              );
            });
          }
        },
      ),
    );
  }

  Future<void> _openFollowSheet(bool showFollowers) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _FollowListSheet(showFollowers: showFollowers),
    );
    _loadAccountData();
  }

  Future<void> _openEditProfile() async {
    if (_profile == null) return;
    final updated = await showModalBottomSheet<AccountProfile>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EditProfileSheet(profile: _profile!),
    );
    if (updated != null && mounted) {
      setState(() => _profile = updated);
    }
  }

  void _openSettings() {
    final displayName = _profile?.name ?? _fallbackName ?? 'Agustina';
    final displayHandle = _profile?.handle ?? '@agussmahtuah';
    final initial = _profile?.initial ?? (displayName.isNotEmpty ? displayName[0].toUpperCase() : 'A');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          userName: displayName,
          userHandle: displayHandle,
          userInitial: initial,
          avatarUrl: _profile?.avatarUrl,
          onEditProfile: () {
            Navigator.pop(context);
            _openEditProfile();
          },
          onChangePassword: AccountService.changePassword,
          onLogout: () async {
            await AuthService.logout();
            if (!mounted) return;
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Scaffold(
      backgroundColor: _kBg,
      bottomNavigationBar: widget.showBottomNav
          ? _BottomNav(currentIndex: 4, onTap: widget.onNavTap)
          : null,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: _kInk,
          onRefresh: _loadAccountData,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              _ProfileCard(
                profile: _profile,
                fallbackName: _fallbackName,
                onNotificationsTap: _openNotifications,
                onSettingsTap: _openSettings,
                onFollowersTap: () => _openFollowSheet(true),
                onFollowingTap: () => _openFollowSheet(false),
              ),
              const SizedBox(height: 24),
              _FeedTab(
                label: _feedScope == 'mine'
                    ? AppStrings.t('Unggahan Saya', 'My Posts')
                    : AppStrings.t('Linimasa Saya', 'My Feed'),
                onTap: _switchFeedScope,
              ),
              const SizedBox(height: 20),
              if (_loading && _posts.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator(color: _kInk)),
                )
              else if (_error != null && _posts.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: _cardDecoration(),
                  child: Column(
                    children: [
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: _kSans, fontSize: 13, color: _kBody),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _loadAccountData,
                        child: Text(
                          AppStrings.t('Coba Lagi', 'Try Again'),
                          style: TextStyle(color: _kInk),
                        ),
                      ),
                    ],
                  ),
                )
              else if (_posts.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: _cardDecoration(),
                  child: Center(
                    child: Text(
                      AppStrings.t(
                        'Belum ada postingan di linimasa.',
                        'No posts in your feed yet.',
                      ),
                      style: TextStyle(fontFamily: _kSans, fontSize: 14, color: _kMuted),
                    ),
                  ),
                )
              else
                for (int i = 0; i < _posts.length; i++) ...[
                  _FeedCard(
                    post: _posts[i],
                    onUpdated: (updated) {
                      setState(() => _posts[i] = updated);
                    },
                  ),
                  const SizedBox(height: 20),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────── Profile Card ───────────────────────
class _ProfileCard extends StatelessWidget {
  final AccountProfile? profile;
  final String? fallbackName;
  final VoidCallback onNotificationsTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onFollowersTap;
  final VoidCallback onFollowingTap;

  const _ProfileCard({
    required this.profile,
    required this.fallbackName,
    required this.onNotificationsTap,
    required this.onSettingsTap,
    required this.onFollowersTap,
    required this.onFollowingTap,
  });

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final displayName = profile?.name ??
        (fallbackName?.isNotEmpty == true
            ? fallbackName!
            : AppStrings.t('Pembaca', 'Reader'));
    final displayHandle = profile?.handle ?? '@reader';
    final displayBio = (profile?.bio.isNotEmpty == true)
        ? profile!.bio
        : AppStrings.t(
            'Mengoleksi edisi buku, catatan pinggir, dan waktu membaca yang tenang.',
            'Collecting editions, marginalia, and quiet hours.',
          );
    final initial = profile?.initial ?? (displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U');
    final unread = profile?.unreadNotificationsCount ?? 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Avatar(
                size: 56,
                showBadge: profile?.isVerified ?? true,
                initial: initial,
                avatarUrl: profile?.avatarUrl,
              ),
              const SizedBox(width: 16),
              Expanded(
<<<<<<< HEAD
                child: FutureBuilder<String?>(
                  future: AuthService.getUserName(),
                  builder: (context, snapshot) {
                    final displayName = (snapshot.data != null && snapshot.data!.isNotEmpty)
                        ? snapshot.data!
                        : _kName;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: const TextStyle(
                            fontFamily: _kSerif,
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: _kInk,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _kHandle,
                          style: const TextStyle(
                            fontFamily: _kSans,
                            fontSize: 12.5,
                            color: _kMuted,
                          ),
                        ),
                      ],
                    );
                  },
=======
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: TextStyle(
                        fontFamily: _kSerif,
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: _kInk,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayHandle,
                      style: TextStyle(
                        fontFamily: _kSans,
                        fontSize: 12.5,
                        color: _kMuted,
                      ),
                    ),
                  ],
>>>>>>> front-end_calvin
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    onPressed: onNotificationsTap,
                    icon: Icon(
                      Icons.notifications_none_rounded,
                      size: 22,
                      color: _kBody,
                    ),
                  ),
                  if (unread > 0)
                    Positioned(
                      top: 10,
                      right: 11,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _kInk,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              IconButton(
                onPressed: onSettingsTap,
                icon: Icon(
                  Icons.tune_rounded,
                  size: 22,
                  color: _kBody,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            displayBio,
            style: TextStyle(
              fontFamily: _kSans,
              fontSize: 14,
              height: 1.6,
              color: _kBody,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: _kInset,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Stat(
                    value: '${profile?.booksCount ?? 0}',
                    label: AppStrings.t('BUKU', 'BOOKS'),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onFollowersTap,
                    child: _Stat(
                      value: '${profile?.followersCount ?? 0}',
                      label: AppStrings.t('PENGIKUT', 'FOLLOWERS'),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onFollowingTap,
                    child: _Stat(
                      value: '${profile?.followingCount ?? 0}',
                      label: AppStrings.t('MENGIKUTI', 'FOLLOWING'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: _kSerif,
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: _kInk,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontFamily: _kSans,
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.0,
            color: _kBody,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────── Avatar ───────────────────────
class _Avatar extends StatelessWidget {
  final double size;
  final bool showBadge;
  final String initial;
  final String? avatarUrl;

  const _Avatar({
    required this.size,
    this.showBadge = false,
    this.initial = 'U',
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final fallback = Container(
      color: _kTrack,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontFamily: _kSerif,
          fontSize: size * 0.45,
          fontWeight: FontWeight.w500,
          color: _kBody,
        ),
      ),
    );

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipOval(
              child: avatarUrl != null && avatarUrl!.isNotEmpty
                  ? Image.network(avatarUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback)
                  : fallback,
            ),
          ),
          if (showBadge)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: _p.surfaceStrong,
                  shape: BoxShape.circle,
                  border: Border.all(color: _kCard, width: 2),
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 12,
                  color: _p.onPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────── Tab "My Feed" ───────────────────────
class _FeedTab extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _FeedTab({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: _kTrack.withAlpha(180),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _kCard,
            borderRadius: BorderRadius.circular(10),
            boxShadow: _p.isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withAlpha(12),
                      blurRadius: 6,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.dynamic_feed_outlined, size: 18, color: _kBody),
              const SizedBox(width: 22),
              Text(
                label,
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: _kInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────── Feed Card ───────────────────────
class _FeedCard extends StatefulWidget {
  final FeedPostItem post;
  final ValueChanged<FeedPostItem> onUpdated;

  const _FeedCard({required this.post, required this.onUpdated});

  @override
  State<_FeedCard> createState() => _FeedCardState();
}

class _FeedCardState extends State<_FeedCard> {
  FeedPostItem get post => widget.post;

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleLike() async {
    final prevLiked = post.isLiked;
    final prevCount = post.likesCount;
    widget.onUpdated(post.copyWith(
      isLiked: !prevLiked,
      likesCount: prevLiked ? (prevCount - 1).clamp(0, 999999) : prevCount + 1,
    ));

    try {
      final data = await AccountService.toggleLike(post.id);
      if (!mounted) return;
      widget.onUpdated(post.copyWith(
        isLiked: data['is_liked'] == true,
        likesCount: (data['likes_count'] as num?)?.toInt() ?? prevCount,
      ));
    } catch (e) {
      if (!mounted) return;
      widget.onUpdated(post.copyWith(isLiked: prevLiked, likesCount: prevCount));
      _snack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _toggleBookmark() async {
    final prevSaved = post.isBookmarked;
    widget.onUpdated(post.copyWith(isBookmarked: !prevSaved));

    try {
      final data = await AccountService.toggleBookmark(post.id);
      if (!mounted) return;
      widget.onUpdated(post.copyWith(isBookmarked: data['is_bookmarked'] == true));
    } catch (e) {
      if (!mounted) return;
      widget.onUpdated(post.copyWith(isBookmarked: prevSaved));
      _snack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _openComments() async {
    final count = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CommentsSheet(postId: post.id),
    );
    if (count != null && mounted) {
      widget.onUpdated(post.copyWith(commentsCount: count));
    }
  }

  Future<void> _share() async {
    try {
      final data = await AccountService.sharePost(post.id);
      final text = (data['share_text'] ?? post.caption).toString();
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted) return;
      widget.onUpdated(post.copyWith(
        sharesCount: (data['shares_count'] as num?)?.toInt() ?? post.sharesCount + 1,
      ));
      _snack(
        AppStrings.t(
          'Teks kutipan/postingan disalin ke papan klip',
          'Quote/post text copied to clipboard',
        ),
      );
    } catch (e) {
      if (mounted) _snack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final isNotes = post.activityType == 'shared_notes';
    final detailText = post.pageNumber != null
        ? AppStrings.t(
            '${post.timeAgo} · hal. ${post.pageNumber}',
            '${post.timeAgo} · page ${post.pageNumber}',
          )
        : post.timeAgo;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Avatar(
                size: 40,
                initial: post.userInitial,
                avatarUrl: post.userAvatarUrl,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        style: TextStyle(
                          fontFamily: _kSans,
                          fontSize: 14,
                          color: _kInk,
                        ),
                        children: [
                          TextSpan(
                            text: post.userName,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: ' ${post.activityLabel}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detailText,
                      style: TextStyle(
                        fontFamily: _kSans,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: _kBody,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isNotes) ..._buildNotes() else ..._buildFinished(),
        ],
      ),
    );
  }

  List<Widget> _buildFinished() {
    return [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _kInset,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _MiniCover(cover: post.bookCoverUrl),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 88,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.bookTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: _kSerif,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: _kInk,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      post.bookAuthor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: _kSans,
                        fontSize: 12.5,
                        color: _kMuted,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        for (int i = 0; i < 5; i++)
                          Icon(
                            i < post.rating.floor()
                                ? Icons.star_rounded
                                : (i < post.rating
                                      ? Icons.star_half_rounded
                                      : Icons.star_border_rounded),
                            size: 16,
                            color: _kInk,
                          ),
                        const SizedBox(width: 10),
                        Text(
                          post.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontFamily: _kSans,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _kBody,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Text(
        '\u201C${post.caption}\u201D',
        style: TextStyle(
          fontFamily: _kSans,
          fontSize: 14,
          height: 1.6,
          color: _kBody,
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          _ActionButton(
            icon: post.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            label: '${post.likesCount}',
            onTap: _toggleLike,
          ),
          const SizedBox(width: 22),
          _ActionButton(
            icon: Icons.chat_bubble_outline_rounded,
            label: '${post.commentsCount}',
            onTap: _openComments,
          ),
          const SizedBox(width: 22),
          _ActionButton(
            icon: post.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            onTap: _toggleBookmark,
          ),
          const Spacer(),
          _ActionButton(
            icon: Icons.share_outlined,
            onTap: _share,
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildNotes() {
    return [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 18, 16, 20),
        decoration: BoxDecoration(
          color: _kInset,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MiniCover(cover: post.bookCoverUrl, width: 44, height: 66),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.bookTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: _kSans,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _kInk,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        post.bookAuthor,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: _kSans,
                          fontSize: 10.5,
                          color: _kBody,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _toggleBookmark,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      post.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      size: 20,
                      color: _kInk,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '\u201C${post.caption}\u201D',
              style: TextStyle(
                fontFamily: _kSerif,
                fontSize: 22,
                height: 1.4,
                color: _kInk,
              ),
            ),
            if (post.marginalia != null && post.marginalia!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                AppStrings.t(
                  'Catatan Pinggir: \u201C${post.marginalia}\u201D',
                  'Marginalia Note: \u201C${post.marginalia}\u201D',
                ),
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                  color: _kBody,
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }
}

// ─────────────────────── Sheets Interaktif ───────────────────────
class _NotificationsSheet extends StatefulWidget {
  final ValueChanged<int> onUnreadChanged;

  const _NotificationsSheet({required this.onUnreadChanged});

  @override
  State<_NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<_NotificationsSheet> {
  List<AccountNotificationItem> _items = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final (items, unread) = await AccountService.getNotifications();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
      widget.onUnreadChanged(unread);
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markAllRead() async {
    await AccountService.markAllNotificationsRead();
    widget.onUnreadChanged(0);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.t('Notifikasi', 'Notifications'),
                    style: TextStyle(fontFamily: _kSerif, fontSize: 24, fontWeight: FontWeight.w500, color: _kInk),
                  ),
                ),
                TextButton(
                  onPressed: _markAllRead,
                  child: Text(
                    AppStrings.t('Tandai semua dibaca', 'Mark all read'),
                    style: TextStyle(color: _kBody),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_loading)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator(color: _kInk)),
              )
            else if (_items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    AppStrings.t('Belum ada notifikasi.', 'No notifications yet.'),
                    style: TextStyle(color: _kMuted),
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => Divider(height: 1, color: _p.divider),
                  itemBuilder: (_, i) {
                    final n = _items[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        n.title,
                        style: TextStyle(
                          fontFamily: _kSans,
                          fontSize: 14,
                          fontWeight: n.isRead ? FontWeight.w400 : FontWeight.w600,
                          color: _kInk,
                        ),
                      ),
                      subtitle: Text(
                        n.body != null && n.body!.isNotEmpty ? '${n.body} · ${n.timeAgo}' : n.timeAgo,
                        style: TextStyle(fontSize: 12, color: _kMuted),
                      ),
                      trailing: n.isRead
                          ? null
                          : Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(color: _kInk, shape: BoxShape.circle),
                            ),
                      onTap: () async {
                        if (!n.isRead) {
                          final unread = await AccountService.markNotificationRead(n.id);
                          widget.onUnreadChanged(unread);
                          _load();
                        }
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CommentsSheet extends StatefulWidget {
  final int postId;

  const _CommentsSheet({required this.postId});

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _controller = TextEditingController();
  List<FeedCommentItem> _comments = const [];
  bool _loading = true;
  bool _sending = false;
  int? _latestCount;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await AccountService.getComments(widget.postId);
      if (!mounted) return;
      setState(() {
        _comments = list;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final count = await AccountService.addComment(widget.postId, text);
      _controller.clear();
      _latestCount = count;
      await _load();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return PopScope(
      onPopInvokedWithResult: (_, _) {},
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.t('Komentar', 'Comments'),
                    style: TextStyle(fontFamily: _kSerif, fontSize: 22, color: _kInk),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context, _latestCount),
                  icon: Icon(Icons.close_rounded, color: _kInk),
                ),
              ],
            ),
            if (_loading)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator(color: _kInk)),
              )
            else if (_comments.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    AppStrings.t('Belum ada komentar.', 'No comments yet.'),
                    style: TextStyle(color: _kMuted),
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _comments.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final c = _comments[i];
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Avatar(size: 32, initial: c.userInitial),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${c.userName} · ${c.timeAgo}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _kInk)),
                              const SizedBox(height: 2),
                              Text(c.body, style: TextStyle(fontSize: 13.5, color: _kBody)),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: TextStyle(color: _kInk),
                    decoration: InputDecoration(
                      hintText: AppStrings.t('Tulis komentar...', 'Write a comment...'),
                      hintStyle: TextStyle(color: _kMuted),
                      filled: true,
                      fillColor: _kInset,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _sending ? null : _send,
                  icon: Icon(Icons.send_rounded, color: _kInk),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FollowListSheet extends StatefulWidget {
  final bool showFollowers;

  const _FollowListSheet({required this.showFollowers});

  @override
  State<_FollowListSheet> createState() => _FollowListSheetState();
}

class _FollowListSheetState extends State<_FollowListSheet> {
  List<FollowUserItem> _users = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = widget.showFollowers
          ? await AccountService.getFollowers()
          : await AccountService.getFollowing();
      if (!mounted) return;
      setState(() {
        _users = list;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.showFollowers
                  ? AppStrings.t('Pengikut', 'Followers')
                  : AppStrings.t('Mengikuti', 'Following'),
              style: TextStyle(fontFamily: _kSerif, fontSize: 24, color: _kInk),
            ),
            const SizedBox(height: 12),
            if (_loading)
              Padding(padding: const EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: _kInk)))
            else if (_users.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    AppStrings.t('Daftar masih kosong.', 'The list is empty.'),
                    style: TextStyle(color: _kMuted),
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 340),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _users.length,
                  itemBuilder: (_, i) {
                    final u = _users[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: _Avatar(size: 40, initial: u.initial),
                      title: Text(u.name, style: TextStyle(fontWeight: FontWeight.w600, color: _kInk)),
                      subtitle: u.handle != null ? Text(u.handle!, style: TextStyle(color: _kMuted, fontSize: 12)) : null,
                      trailing: TextButton(
                        onPressed: () async {
                          await AccountService.toggleFollow(u.id);
                          _load();
                        },
                        child: Text(
                          u.isFollowing
                              ? AppStrings.t('Mengikuti', 'Following')
                              : AppStrings.t('Ikuti', 'Follow'),
                          style: TextStyle(color: _kInk),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  final AccountProfile profile;

  const _EditProfileSheet({required this.profile});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameC;
  late final TextEditingController _usernameC;
  late final TextEditingController _bioC;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameC = TextEditingController(text: widget.profile.name);
    _usernameC = TextEditingController(text: widget.profile.username);
    _bioC = TextEditingController(text: widget.profile.bio);
  }

  @override
  void dispose() {
    _nameC.dispose();
    _usernameC.dispose();
    _bioC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await AccountService.updateProfile(
        name: _nameC.text.trim(),
        username: _usernameC.text.trim(),
        bio: _bioC.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context, updated);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(22, 16, 22, 24 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.t('Edit Profil', 'Edit Profile'),
            style: TextStyle(fontFamily: _kSerif, fontSize: 24, color: _kInk),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameC,
            style: TextStyle(color: _kInk),
            decoration: InputDecoration(
              labelText: AppStrings.t('Nama', 'Name'),
              labelStyle: TextStyle(color: _kMuted),
              filled: true,
              fillColor: _kInset,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _usernameC,
            style: TextStyle(color: _kInk),
            decoration: InputDecoration(
              labelText: AppStrings.t('Username (tanpa @)', 'Username (without @)'),
              labelStyle: TextStyle(color: _kMuted),
              filled: true,
              fillColor: _kInset,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bioC,
            maxLines: 3,
            style: TextStyle(color: _kInk),
            decoration: InputDecoration(
              labelText: AppStrings.t('Bio', 'Bio'),
              labelStyle: TextStyle(color: _kMuted),
              filled: true,
              fillColor: _kInset,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: TextStyle(color: _p.danger, fontSize: 13)),
          ],
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: _p.surfaceStrong,
              foregroundColor: _p.onPrimary,
              minimumSize: const Size.fromHeight(50),
            ),
            child: _saving
                ? CircularProgressIndicator(color: _p.onPrimary)
                : Text(AppStrings.t('Simpan Perubahan', 'Save Changes')),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────── Komponen kecil ───────────────────────
class _MiniCover extends StatelessWidget {
  final String? cover;
  final double width;
  final double height;

  const _MiniCover({this.cover, this.width = 58, this.height = 88});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final placeholder = Container(color: _kCard);
    Widget imageWidget;

    if (cover == null || cover!.isEmpty) {
      imageWidget = placeholder;
    } else if (cover!.startsWith('http')) {
      imageWidget = Image.network(cover!, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder);
    } else {
      imageWidget = Image.asset(cover!, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder);
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: imageWidget,
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String? label;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.onTap, this.label});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: _kBody),
            if (label != null) ...[
              const SizedBox(width: 8),
              Text(
                label!,
                style: TextStyle(
                  fontFamily: _kSans,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _kBody,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────── Bottom Navigation ───────────────────────
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const _BottomNav({required this.currentIndex, this.onTap});

  @override
  Widget build(BuildContext context) {
    AppSettings.of(context);
    final items = [
      (Icons.home_outlined, Icons.home_rounded, AppStrings.navHome),
      (Icons.local_library_outlined, Icons.local_library_rounded, AppStrings.navLibrary),
      (Icons.explore_outlined, Icons.explore_rounded, AppStrings.navFeed),
      (Icons.bar_chart_rounded, Icons.bar_chart_rounded, AppStrings.navStats),
      (Icons.account_circle_outlined, Icons.account_circle_rounded, AppStrings.navAccount),
    ];

    return Container(
      decoration: BoxDecoration(
        color: _kBg,
        border: Border(
          top: BorderSide(color: _p.divider, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              for (int i = 0; i < items.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap?.call(i),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          i == currentIndex ? items[i].$2 : items[i].$1,
                          size: 22,
                          color: i == currentIndex ? _kInk : _kMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].$3,
                          style: TextStyle(
                            fontFamily: _kSans,
                            fontSize: 10,
                            fontWeight: i == currentIndex ? FontWeight.w700 : FontWeight.w500,
                            color: i == currentIndex ? _kInk : _kMuted,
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
}