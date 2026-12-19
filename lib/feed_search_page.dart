part of 'feed.dart';

// ═══════════════════════════════════════════════════════════════
//  6. KOMPONEN BARIS PENGGUNA BERSAMA (Dipakai Pencarian & Daftar Follow)
// ═══════════════════════════════════════════════════════════════

class _UserListTile extends StatelessWidget {
  final _ProfileJson user;
  final bool showFollowButton;
  final bool isTogglingFollow;
  final VoidCallback? onTap;
  final VoidCallback? onFollowTap;

  const _UserListTile({
    required this.user,
    this.showFollowButton = true,
    this.isTogglingFollow = false,
    this.onTap,
    this.onFollowTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = user['name']?.toString() ?? 'Pengguna';
    final handle = user['handle']?.toString() ?? '@reader';
    final bio = user['bio']?.toString().trim() ?? '';
    final isSelf = user['is_self'] == true;
    final isFollowing = user['is_following'] == true;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                _Avatar(
                  size: 46,
                  initials: initial,
                  colors: const [Color(0xFF4E342E), Color(0xFFA1887F)],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: _ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        handle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 13.5,
                        ),
                      ),
                      if (bio.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          bio,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (showFollowButton && !isSelf) ...[
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: isTogglingFollow ? null : onFollowTap,
                    style: FilledButton.styleFrom(
                      backgroundColor: isFollowing ? _chip : _ink,
                      foregroundColor: isFollowing ? _ink : Colors.white,
                      disabledBackgroundColor: isFollowing
                          ? _chip
                          : _ink.withAlpha(150),
                      disabledForegroundColor: isFollowing
                          ? _ink
                          : Colors.white,
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: isTogglingFollow
                        ? SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: isFollowing ? _ink : Colors.white,
                            ),
                          )
                        : Text(isFollowing ? 'Mengikuti' : 'Ikuti'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  7. HALAMAN HASIL PENCARIAN (Pengguna & Postingan)
// ═══════════════════════════════════════════════════════════════

class FeedSearchPage extends StatefulWidget {
  final String initialQuery;

  const FeedSearchPage({super.key, required this.initialQuery});

  @override
  State<FeedSearchPage> createState() => _FeedSearchPageState();
}

class _FeedSearchPageState extends State<FeedSearchPage> {
  late final TextEditingController _searchCtrl;
  String _activeQuery = '';
  int _selectedTab = 0;
  int _searchSeq = 0;

  List<_ProfileJson> _users = [];
  List<_ProfileJson> _posts = [];
  bool _isLoading = false;
  String? _validationMessage;
  String? _usersError;
  String? _postsError;

  final Set<int> _togglingFollowIds = {};
  final Set<int> _togglingLikeIds = {};
  final Set<int> _togglingSaveIds = {};

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initialQuery);
    _isLoading = widget.initialQuery.trim().length >= 2;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _performSearch(widget.initialQuery);
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String rawQuery) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final q = rawQuery.trim();
    final seq = ++_searchSeq;

    if (q.length < 2) {
      setState(() {
        _activeQuery = q;
        _isLoading = false;
        _validationMessage = 'Masukkan minimal 2 karakter untuk mencari.';
        _usersError = null;
        _postsError = null;
        _users = [];
        _posts = [];
      });
      return;
    }

    setState(() {
      _activeQuery = q;
      _isLoading = true;
      _validationMessage = null;
      _usersError = null;
      _postsError = null;
    });

    List<_ProfileJson> foundUsers = [];
    List<_ProfileJson> foundPosts = [];
    String? uErr;
    String? pErr;

    final usersTask = PostService.searchUsers(q)
        .then((res) {
          foundUsers = res;
        })
        .catchError((e) {
          uErr = e.toString().replaceFirst('Exception: ', '');
        });

    final postsTask = PostService.searchPosts(q)
        .then((res) {
          foundPosts = res;
        })
        .catchError((e) {
          pErr = e.toString().replaceFirst('Exception: ', '');
        });

    await Future.wait([usersTask, postsTask]);

    if (!mounted || seq != _searchSeq) return;
    setState(() {
      _users = foundUsers;
      _posts = foundPosts;
      _usersError = uErr;
      _postsError = pErr;
      _isLoading = false;
    });
  }

  Future<void> _openUserProfile(int idUser, String name) async {
    final blocked = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ProfilePage(idUser: idUser)),
    );
    if (!mounted) return;
    if (blocked == true) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$name diblokir')));
    }
    if (_activeQuery.length >= 2) {
      await _performSearch(_activeQuery);
    }
  }

  Future<void> _toggleFollowUser(_ProfileJson user) async {
    final idUser = (user['id_user'] as num).toInt();
    if (_togglingFollowIds.contains(idUser) || user['is_self'] == true) return;

    final currentlyFollowing = user['is_following'] == true;
    setState(() => _togglingFollowIds.add(idUser));

    try {
      final res = currentlyFollowing
          ? await PostService.unfollowUser(idUser)
          : await PostService.followUser(idUser);

      if (!mounted) return;

      if (res['status'] == 'not_available') {
        setState(() {
          _togglingFollowIds.remove(idUser);
          _users.removeWhere((u) => (u['id_user'] as num).toInt() == idUser);
        });
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                res['message']?.toString() ??
                    'Konten atau pengguna tidak tersedia.',
              ),
            ),
          );
        return;
      }

      setState(() {
        _togglingFollowIds.remove(idUser);
        user['is_following'] = res['is_following'] == true;
      });

      final msg = res['message']?.toString();
      if (msg != null && msg.isNotEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _togglingFollowIds.remove(idUser));
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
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
    if (updated == true && _activeQuery.length >= 2) {
      await _performSearch(_activeQuery);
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
      if (_activeQuery.length >= 2) {
        await _performSearch(_activeQuery);
      }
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
    if (changed == true && _activeQuery.length >= 2) {
      await _performSearch(_activeQuery);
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

Future<void> _togglePostSave(_ProfileJson post) async {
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

  Future<void> _onUserBlockedInSearch(int idUser, String name) async {
    if (!mounted) return;
    setState(() {
      _users.removeWhere((u) => (u['id_user'] as num?)?.toInt() == idUser);
      _posts.removeWhere((p) => (p['id_user'] as num?)?.toInt() == idUser);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$name diblokir')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // Bilah pencarian atas
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: _performSearch,
                      decoration: InputDecoration(
                        hintText: 'Cari pengguna atau postingan…',
                        hintStyle: const TextStyle(color: _muted, fontSize: 14),
                        prefixIcon: IconButton(
                          onPressed: () => _performSearch(_searchCtrl.text),
                          icon: const Icon(Icons.search, color: _muted),
                        ),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() {});
                                },
                                icon: const Icon(
                                  Icons.close,
                                  size: 18,
                                  color: _muted,
                                ),
                              )
                            : null,
                        filled: true,
                        fillColor: _chip,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            // Tab hasil pencarian: Pengguna & Postingan
            _TabChips(
              compact: true,
              selectedIndex: _selectedTab,
              onSelected: (i) => setState(() => _selectedTab = i),
              labels: [
                'Pengguna (${_users.length})',
                'Postingan (${_posts.length})',
              ],
            ),
            const SizedBox(height: 12),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_validationMessage != null) {
      return _buildInfoCard(
        icon: Icons.search,
        title: 'Kata kunci terlalu pendek',
        subtitle: _validationMessage!,
      );
    }

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: _ink));
    }

    if (_selectedTab == 0) {
      if (_usersError != null) {
        return _buildErrorCard(_usersError!);
      }
      if (_users.isEmpty) {
        return _buildInfoCard(
          icon: Icons.person_search_outlined,
          title: 'Pengguna tidak ditemukan',
          subtitle: 'Tidak ada akun yang cocok dengan "$_activeQuery".',
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: _users.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final user = _users[i];
          final idUser = (user['id_user'] as num).toInt();
          final name = user['name']?.toString() ?? 'Pengguna';
          return _UserListTile(
            user: user,
            showFollowButton: true,
            isTogglingFollow: _togglingFollowIds.contains(idUser),
            onTap: () => _openUserProfile(idUser, name),
            onFollowTap: () => _toggleFollowUser(user),
          );
        },
      );
    }

    // Tab 1: Postingan
    if (_postsError != null) {
      return _buildErrorCard(_postsError!);
    }
    if (_posts.isEmpty) {
      return _buildInfoCard(
        icon: Icons.article_outlined,
        title: 'Postingan tidak ditemukan',
        subtitle: 'Tidak ada postingan yang cocok dengan "$_activeQuery".',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: _posts.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (_, i) {
        final post = _posts[i];
        final idUser = (post['id_user'] as num).toInt();
        final authorName = post['author_name']?.toString() ?? 'Pengguna';
        return _QuotePostCard(
          idPost: (post['id_post'] as num).toInt(),
          idUser: idUser,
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
            if (mounted) _performSearch(_searchCtrl.text);
          },
          quote: post['isi_kutipan']?.toString(),
          commentsCount: (post['comments_count'] as num?)?.toInt() ?? 0,
          likesCount: (post['likes_count'] as num?)?.toInt() ?? 0,
          isLiked: post['is_liked'] == true,
          isReported: post['is_reported'] == true,
          reportStatus: post['report_status']?.toString(),
          linkToProfile: true,
          onProfileTap: () => _openUserProfile(idUser, authorName),
          avatarColors: const [Color(0xFF5B3A29), Color(0xFFB08968)],
          onBlock: () => _onUserBlockedInSearch(idUser, authorName),
          onEdit: () => _editPost(post),
          onDelete: () => _deletePost(post),
          onCommentTap: () => _openComments(post),
          onLikeTap: () => _togglePostLike(post),
          isSaved: post['is_saved'] == true,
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
      },
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Icon(icon, size: 32, color: _muted),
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
      ],
    );
  }

  Widget _buildErrorCard(String message) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: _muted, fontSize: 14),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => _performSearch(_activeQuery),
                style: FilledButton.styleFrom(backgroundColor: _ink),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}