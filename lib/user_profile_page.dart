part of 'feed.dart';

typedef _ProfileJson = Map<String, dynamic>;

// ═══════════════════════════════════════════════════════════════
//  2. PROFILE PAGE (Profil Pengguna & Profil Sendiri)
// ═══════════════════════════════════════════════════════════════

class ProfilePage extends StatefulWidget {
  final int idUser;

  const ProfilePage({super.key, required this.idUser});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  _ProfileJson? _profile;
  List<_ProfileJson> _posts = [];
  List<_ProfileJson> _reviews = [];
  bool _isLoading = true;
  bool _isNotAvailable = false;
  String? _errorMessage;
  int _selectedTab = 0;
  bool _isTogglingFollow = false;
  final Set<int> _togglingLikeIds = {};
  final Set<int> _togglingSaveIds = {};
  List<_ProfileJson> _savedPosts = [];
  bool _savedLoaded = false;
  bool _savedLoading = false;
  String? _savedError;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _isNotAvailable = false;
      _errorMessage = null;
    });

    try {
      final res = await PostService.getUserProfile(widget.idUser);
      if (!mounted) return;

      if (res['status'] == 'not_available') {
        setState(() {
          _isNotAvailable = true;
          _isLoading = false;
          _profile = null;
          _posts = [];
          _reviews = [];
        });
        return;
      }

      final rawProfile = res['profile'];
      final rawPosts = res['posts'];
      final rawReviews = res['reviews'];

      setState(() {
        _profile = rawProfile is Map
            ? _ProfileJson.from(rawProfile)
            : null;
        _posts = rawPosts is List
            ? rawPosts.map((e) => _ProfileJson.from(e as Map)).toList()
            : [];
        _reviews = rawReviews is List
            ? rawReviews.map((e) => _ProfileJson.from(e as Map)).toList()
            : [];
        _isLoading = false;
        final isSelfProfile = _profile?['is_self'] == true;
        if (!isSelfProfile && _selectedTab == 3) {
          _selectedTab = 0;
        }
        if (!isSelfProfile || _selectedTab != 3) {
          _savedLoaded = false;
        }
      });

      if (_profile?['is_self'] == true && _selectedTab == 3) {
        await _loadSavedPosts();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _copyHandle() async {
    final handle = _profile?['handle']?.toString();
    if (handle == null || handle.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: handle));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Handle disalin')));
  }

Future<void> _openFollowList(int initialTab) async {
    final profile = _profile;
    if (profile == null) return;

    final name = profile['name']?.toString() ?? 'Pengguna';
    final handle = profile['handle']?.toString() ?? '@reader';

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FollowListPage(
          idUser: widget.idUser,
          profileName: name,
          profileHandle: handle,
          initialTab: initialTab,
        ),
      ),
    );

    if (mounted) {
      await _loadProfile();
    }
  }

  void _onBooksStatTap(bool isSelf) {
    final message = isSelf
        ? 'Buka tab Library di bilah navigasi bawah untuk melihat daftar bukumu.'
        : 'Daftar buku bersifat pribadi dan hanya bisa dilihat pemiliknya.';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleFollow() async {
    final profile = _profile;
    if (profile == null || profile['is_self'] == true || _isTogglingFollow) {
      return;
    }

    final currentlyFollowing = profile['is_following'] == true;
    setState(() => _isTogglingFollow = true);

    try {
      final res = currentlyFollowing
          ? await PostService.unfollowUser(widget.idUser)
          : await PostService.followUser(widget.idUser);

      if (!mounted) return;

      if (res['status'] == 'not_available') {
        setState(() {
          _isTogglingFollow = false;
          _isNotAvailable = true;
          _profile = null;
          _posts = [];
          _reviews = [];
        });
        return;
      }

      setState(() {
        _isTogglingFollow = false;
        final current = _profile;
        if (current != null) {
          current['is_following'] = res['is_following'] == true;
          final currentStats = (current['stats'] is Map)
              ? _ProfileJson.from(current['stats'] as Map)
              : <String, dynamic>{};
          currentStats['followers_count'] =
              (res['followers_count'] as num?)?.toInt() ?? 0;
          current['stats'] = currentStats;
        }
      });

      final msg = res['message']?.toString();
      if (msg != null && msg.isNotEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isTogglingFollow = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    }
  }

  Future<void> _blockFromProfile() async {
    final profile = _profile;
    if (profile == null || profile['is_self'] == true) return;

    final name = profile['name']?.toString() ?? 'Pengguna';
    final handle = profile['handle']?.toString() ?? '@reader';

    final ok = await showBlockDialog(
      context,
      idUser: widget.idUser,
      author: name,
      handle: handle,
    );
    if (ok == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _editPost(_ProfileJson post) async {
    final updated = await showShareQuoteSheet(
      context,
      idPost: (post['id_post'] as num).toInt(),
      initialCaption: post['caption']?.toString() ?? '',
      initialStatus: post['post_status']?.toString() ?? 'public',
      initialUserName: post['author_name']?.toString(),
      initialUserHandle: post['author_handle']?.toString(),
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
      _loadProfile();
    }
  }

  Future<void> _deletePost(_ProfileJson post) async {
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
      final msg = await PostService.deletePost((post['id_post'] as num).toInt());
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
      _loadProfile();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    }
  }

  Future<void> _openComments(_ProfileJson post) async {
    final changed = await showCommentsSheet(
      context,
      idPost: (post['id_post'] as num).toInt(),
    );
    if (changed == true) {
      _loadProfile();
    }
  }

  Future<void> _togglePostLike(_ProfileJson post) async {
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

  Future<void> _loadSavedPosts() async {
    if (_profile?['is_self'] != true) return;
    setState(() {
      _savedLoading = true;
      _savedError = null;
    });

    try {
      final list = await PostService.getSavedPosts();
      if (!mounted) return;
      setState(() {
        _savedPosts = list;
        _savedLoaded = true;
        _savedLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _savedError = e.toString().replaceFirst('Exception: ', '');
        _savedLoading = false;
      });
    }
  }

  Future<void> _togglePostSave(_ProfileJson post) async {
    final idPost = (post['id_post'] as num).toInt();
    if (_togglingSaveIds.contains(idPost)) return;
    _togglingSaveIds.add(idPost);

    try {
      final res = await PostService.togglePostSave(idPost);
      if (!mounted) return;
      final saved = res['saved'] == true;
      setState(() {
        post['is_saved'] = saved;
        for (final item in _posts) {
          if ((item['id_post'] as num).toInt() == idPost) {
            item['is_saved'] = saved;
          }
        }
        if (!saved) {
          _savedPosts.removeWhere(
            (item) => (item['id_post'] as num).toInt() == idPost,
          );
        } else {
          _savedLoaded = false;
        }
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

  Future<void> _openProfileFromSaved(int targetId, String name) async {
    final blocked = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ProfilePage(idUser: targetId)),
    );
    if (!mounted) return;
    if (blocked == true) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$name diblokir')));
    }
    await _loadProfile();
  }

  String _formatCount(int n) {
    if (n >= 1000) {
      final k = n / 1000.0;
      return '${k.toStringAsFixed(k >= 10 ? 0 : 1)}k';
    }
    return '$n';
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    final isSelf = profile?['is_self'] == true;
    final handle = profile?['handle']?.toString() ?? '@reader';

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                  ),
                  const Spacer(),
                  if (profile != null)
                    IconButton(
                      onPressed: _copyHandle,
                      tooltip: 'Salin handle',
                      icon: const Icon(
                        Icons.share_outlined,
                        color: _muted,
                        size: 20,
                      ),
                    ),
                  if (profile != null && !isSelf)
                    PopupMenuButton<String>(
                      tooltip: 'Opsi profil',
                      position: PopupMenuPosition.under,
                      color: Colors.white,
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      icon: const Icon(Icons.more_vert, size: 20),
                      onSelected: (value) {
                        if (value == 'block') {
                          _blockFromProfile();
                        }
                      },
                      itemBuilder: (_) => [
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
                      ],
                    ),
                ],
              ),
            ),
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    // 1. Kondisi memuat
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: _ink));
    }

    // 2. Kondisi 404: Pengguna tidak tersedia (diblokir dua arah / tidak aktif / tidak ada)
    if (_isNotAvailable) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.person_off_outlined,
                  size: 38,
                  color: _muted,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Pengguna tidak tersedia',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: _serif,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Profil ini tidak ditemukan atau tidak dapat diakses.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _muted,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.maybePop(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 3. Kondisi gagal (jaringan / server) dengan tombol Coba Lagi
    if (_errorMessage != null || _profile == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _errorMessage ?? 'Gagal memuat profil pengguna.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _muted, fontSize: 14),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _loadProfile,
                  style: FilledButton.styleFrom(backgroundColor: _ink),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 4. Kondisi berhasil
    final profile = _profile!;
    final isSelf = profile['is_self'] == true;
    final isFollowing = profile['is_following'] == true;
    final name = profile['name']?.toString() ?? 'Pengguna';
    final handle = profile['handle']?.toString() ?? '@reader';
    final bio = profile['bio']?.toString().trim() ?? '';
    final joinedLabel = profile['joined_label']?.toString();
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    final _ProfileJson stats = (profile['stats'] is Map)
      ? _ProfileJson.from(profile['stats'] as Map)
      : <String, dynamic>{};
    final booksCount = (stats['books_count'] as num?)?.toInt() ?? 0;
    final postsCount = (stats['posts_count'] as num?)?.toInt() ?? 0;
    final followersCount = (stats['followers_count'] as num?)?.toInt() ?? 0;
    final followingCount = (stats['following_count'] as num?)?.toInt() ?? 0;

    return RefreshIndicator(
      onRefresh: _loadProfile,
      color: _ink,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // Avatar + tombol aksi (tanpa lencana verified; Ikuti & ikon buku nonaktif sementara di 4a)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Avatar(
                  size: 72,
                  initials: initial,
                  colors: const [Color(0xFF4E342E), Color(0xFFA1887F)],
                ),
                const Spacer(),
                if (!isSelf) ...[
                  FilledButton.icon(
                    onPressed: _isTogglingFollow ? null : _toggleFollow,
                    icon: _isTogglingFollow
                        ? SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: isFollowing ? _ink : Colors.white,
                            ),
                          )
                        : Icon(
                            isFollowing ? Icons.check : Icons.add,
                            size: 16,
                          ),
                    label: Text(isFollowing ? 'Mengikuti' : 'Ikuti'),
                    style: FilledButton.styleFrom(
                      backgroundColor: isFollowing ? _chip : _ink,
                      foregroundColor: isFollowing ? _ink : Colors.white,
                      disabledBackgroundColor: isFollowing
                          ? _chip
                          : _ink.withAlpha(150),
                      disabledForegroundColor: isFollowing
                          ? _ink
                          : Colors.white,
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
                    child: const IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: null,
                      icon: Icon(
                        Icons.auto_stories_outlined,
                        size: 18,
                        color: _muted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Identitas profil
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontFamily: _serif,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  handle,
                  style: const TextStyle(color: _muted, fontSize: 14),
                ),
                if (bio.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    bio,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ],
                if (joinedLabel != null && joinedLabel.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    joinedLabel,
                    style: const TextStyle(color: _muted, fontSize: 12.5),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          _StatsCard(
            books: _formatCount(booksCount),
            posts: _formatCount(postsCount),
            followers: _formatCount(followersCount),
            following: _formatCount(followingCount),
            onBooksTap: () => _onBooksStatTap(isSelf),
            onPostsTap: () => setState(() => _selectedTab = 0),
            onFollowersTap: () => _openFollowList(0),
            onFollowingTap: () => _openFollowList(1),
          ),
          const SizedBox(height: 12),
          _TabChips(
            compact: true,
            selectedIndex: _selectedTab,
            onSelected: (i) {
              setState(() => _selectedTab = i);
              if (i == 3 && isSelf && !_savedLoaded && !_savedLoading) {
                _loadSavedPosts();
              }
            },
            labels: isSelf
                ? const [
                    'Semua Feed',
                    'Catatan & Kutipan',
                    'Ulasan Buku',
                    'Tersimpan',
                  ]
                : const ['Semua Feed', 'Catatan & Kutipan', 'Ulasan Buku'],
          ),
          const SizedBox(height: 12),
          ..._buildTabContent(),
        ],
      ),
    );
  }

  List<Widget> _buildTabContent() {
    final isSelf = _profile?['is_self'] == true;

    // Tab 3: Tersimpan (khusus profil sendiri)
    if (_selectedTab == 3 && isSelf) {
      if (_savedLoading) {
        return const [
          Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator(color: _ink)),
          ),
        ];
      }

      if (_savedError != null) {
        return [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(
                    _savedError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _muted, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _loadSavedPosts,
                    style: FilledButton.styleFrom(backgroundColor: _ink),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          ),
        ];
      }

      if (_savedPosts.isEmpty) {
        return [
          _buildEmptyTabCard(
            icon: Icons.bookmark_border,
            title: 'Belum ada kutipan tersimpan',
            subtitle:
                'Ketuk "+ Simpan Kutipan" pada postingan di Feed untuk menyimpannya di sini.',
          ),
        ];
      }

      return [
        for (final post in _savedPosts) ...[
          _buildProfilePostCard(post, fromSavedTab: true),
          const SizedBox(height: 16),
        ],
      ];
    }

    // Tab 2: Ulasan Buku
    if (_selectedTab == 2) {
      if (_reviews.isEmpty) {
        return [
          _buildEmptyTabCard(
            icon: Icons.rate_review_outlined,
            title: 'Belum ada ulasan buku',
            subtitle: 'Ulasan buku yang ditulis pengguna ini akan tampil di sini.',
          ),
        ];
      }

      return [
        for (final review in _reviews) ...[
          _ProfileReviewCard(review: review),
          const SizedBox(height: 12),
        ],
      ];
    }

    // Tab 0 (Semua Feed) atau Tab 1 (Catatan & Kutipan)
    final filteredPosts = _selectedTab == 1
        ? _posts
            .where((p) => (p['isi_kutipan']?.toString().trim() ?? '').isNotEmpty)
            .toList()
        : _posts;

    if (filteredPosts.isEmpty) {
      return [
        _buildEmptyTabCard(
          icon: _selectedTab == 1
              ? Icons.format_quote
              : Icons.auto_stories_outlined,
          title: _selectedTab == 1
              ? 'Belum ada catatan & kutipan'
              : 'Belum ada unggahan',
          subtitle: _selectedTab == 1
              ? 'Kutipan buku yang dibagikan pengguna ini akan tampil di sini.'
              : 'Unggahan publik milik pengguna ini akan tampil di sini.',
        ),
      ];
    }

    return [
      for (final post in filteredPosts) ...[
        _buildProfilePostCard(post, fromSavedTab: false),
        const SizedBox(height: 16),
      ],
    ];
  }

  Widget _buildProfilePostCard(
    _ProfileJson post, {
    required bool fromSavedTab,
  }) {
    final postUserId = (post['id_user'] as num).toInt();
    final authorName = post['author_name']?.toString() ?? 'Pengguna';
    final canOpenAuthorProfile = fromSavedTab && postUserId != widget.idUser;

    return _QuotePostCard(
      idPost: (post['id_post'] as num).toInt(),
      idUser: postUserId,
      name: authorName,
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
        if (mounted) _loadProfile();
      },
      quote: post['isi_kutipan']?.toString(),
      commentsCount: (post['comments_count'] as num?)?.toInt() ?? 0,
      likesCount: (post['likes_count'] as num?)?.toInt() ?? 0,
      isLiked: post['is_liked'] == true,
      isSaved: post['is_saved'] == true,
      isReported: post['is_reported'] == true,
      reportStatus: post['report_status']?.toString(),
      linkToProfile: canOpenAuthorProfile,
      onProfileTap: canOpenAuthorProfile
          ? () => _openProfileFromSaved(postUserId, authorName)
          : null,
      avatarColors: const [Color(0xFF5B3A29), Color(0xFFB08968)],
      onBlock: fromSavedTab
          ? () {
              setState(() {
                _savedPosts.removeWhere(
                  (p) => (p['id_user'] as num?)?.toInt() == postUserId,
                );
              });
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text('$authorName diblokir')));
            }
          : () => Navigator.of(context).pop(true),
      onEdit: () => _editPost(post),
      onDelete: () => _deletePost(post),
      onCommentTap: () => _openComments(post),
      onLikeTap: () => _togglePostLike(post),
      onSaveTap: () => _togglePostSave(post),
      onShareTap: () => _sharePostToWhatsApp(
        context,
        name: authorName,
        handle: post['author_handle']?.toString() ?? '@reader',
        caption: post['caption']?.toString(),
        quote: post['isi_kutipan']?.toString(),
        bookName: post['book_name']?.toString(),
        bookAuthor: post['book_author']?.toString(),
        bookPage: post['book_page']?.toString(),
      ),
      onReported: (status) {
        setState(() {
          post['is_reported'] = true;
          post['report_status'] = status;
        });
      },
    );
  }

  Widget _buildEmptyTabCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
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
            Icon(icon, size: 30, color: _muted),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: _serif,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  final String books;
  final String posts;
  final String followers;
  final String following;
  final VoidCallback? onBooksTap;
  final VoidCallback? onPostsTap;
  final VoidCallback? onFollowersTap;
  final VoidCallback? onFollowingTap;

  const _StatsCard({
    required this.books,
    required this.posts,
    required this.followers,
    required this.following,
    this.onBooksTap,
    this.onPostsTap,
    this.onFollowersTap,
    this.onFollowingTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget stat(String n, String l, VoidCallback? onTap) => Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                Text(
                  n,
                  style: const TextStyle(
                    fontFamily: _serif,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(l, style: const TextStyle(color: _muted, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: _chip,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            stat(books, 'Buku', onBooksTap),
            stat(posts, 'Postingan', onPostsTap),
            stat(followers, 'Pengikut', onFollowersTap),
            stat(following, 'Mengikuti', onFollowingTap),
          ],
        ),
      ),
    );
  }
}

class _ProfileReviewCard extends StatelessWidget {
  final _ProfileJson review;

  const _ProfileReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final bookName = review['book_name']?.toString() ?? 'Buku';
    final bookAuthor = review['book_author']?.toString() ?? '';
    final rating = (review['rating'] as num?)?.toInt() ?? 0;
    final text = review['review']?.toString().trim() ?? '';
    final timeAgo = review['time_ago']?.toString() ?? '';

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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bookName,
                        style: const TextStyle(
                          fontFamily: _serif,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (bookAuthor.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          bookAuthor,
                          style: const TextStyle(color: _muted, fontSize: 13.5),
                        ),
                      ],
                    ],
                  ),
                ),
                if (timeAgo.isNotEmpty)
                  Text(
                    timeAgo.toUpperCase(),
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (int i = 1; i <= 5; i++)
                  Icon(
                    i <= rating ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 18,
                    color: _ink,
                  ),
                const SizedBox(width: 6),
                Text(
                  '$rating.0',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
              ],
            ),
            if (text.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                text,
                style: const TextStyle(fontSize: 14, height: 1.6),
              ),
            ],
          ],
        ),
      ),
    );
  }
}