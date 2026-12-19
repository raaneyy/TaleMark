part of 'feed.dart';

// ═══════════════════════════════════════════════════════════════
//  8. HALAMAN DAFTAR PENGIKUT & MENGIKUTI (Bertahap 20 per Halaman)
// ═══════════════════════════════════════════════════════════════

class FollowListPage extends StatefulWidget {
  final int idUser;
  final String profileName;
  final String profileHandle;
  final int initialTab; // 0 = Pengikut, 1 = Mengikuti

  const FollowListPage({
    super.key,
    required this.idUser,
    required this.profileName,
    required this.profileHandle,
    this.initialTab = 0,
  });

  @override
  State<FollowListPage> createState() => _FollowListPageState();
}

class _FollowListPageState extends State<FollowListPage> {
  static const int _perPage = 20;

  late int _selectedTab;
  bool _isNotAvailable = false;

  // State tab 0: Pengikut
  List<_ProfileJson> _followers = [];
  int _followersPage = 1;
  int _followersTotal = 0;
  bool _followersHasMore = false;
  bool _followersLoaded = false;
  bool _followersLoading = false;
  bool _followersLoadingMore = false;
  String? _followersError;
  int _followersSeq = 0;

  // State tab 1: Mengikuti
  List<_ProfileJson> _following = [];
  int _followingPage = 1;
  int _followingTotal = 0;
  bool _followingHasMore = false;
  bool _followingLoaded = false;
  bool _followingLoading = false;
  bool _followingLoadingMore = false;
  String? _followingError;
  int _followingSeq = 0;

  final Set<int> _togglingFollowIds = {};

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab == 1 ? 1 : 0;
    _loadTab(_selectedTab, reset: true);
  }

  Future<void> _loadTab(int tabIndex, {required bool reset}) async {
    final isFollowers = tabIndex == 0;

    if (!reset) {
      final loading = isFollowers ? _followersLoading : _followingLoading;
      final loadingMore =
          isFollowers ? _followersLoadingMore : _followingLoadingMore;
      final hasMore = isFollowers ? _followersHasMore : _followingHasMore;
      if (loading || loadingMore || !hasMore) return;
    }

    final nextPage = reset
        ? 1
        : ((isFollowers ? _followersPage : _followingPage) + 1);
    final seq = isFollowers ? ++_followersSeq : ++_followingSeq;

    setState(() {
      if (reset) {
        _isNotAvailable = false;
      }
      if (isFollowers) {
        if (reset) {
          _followersLoading = true;
          _followersError = null;
        } else {
          _followersLoadingMore = true;
        }
      } else {
        if (reset) {
          _followingLoading = true;
          _followingError = null;
        } else {
          _followingLoadingMore = true;
        }
      }
    });

    try {
      final res = await PostService.getFollowList(
        idUser: widget.idUser,
        type: isFollowers ? 'followers' : 'following',
        page: nextPage,
        perPage: _perPage,
      );

      if (!mounted) return;
      final currentSeq = isFollowers ? _followersSeq : _followingSeq;
      if (seq != currentSeq) return;

      if (res['status'] == 'not_available') {
        setState(() {
          _isNotAvailable = true;
          _followersLoading = false;
          _followersLoadingMore = false;
          _followingLoading = false;
          _followingLoadingMore = false;
        });
        return;
      }

      final List rawUsers = (res['users'] is List) ? res['users'] as List : [];
      final newUsers =
          rawUsers.map((e) => _ProfileJson.from(e as Map)).toList();
      final _ProfileJson meta = (res['meta'] is Map)
          ? _ProfileJson.from(res['meta'] as Map)
          : <String, dynamic>{};

      final total = (meta['total'] as num?)?.toInt() ?? newUsers.length;
      final hasMore = meta['has_more'] == true;

      setState(() {
        if (isFollowers) {
          if (reset) {
            _followers = newUsers;
          } else {
            final existingIds = _followers
                .map((u) => (u['id_user'] as num).toInt())
                .toSet();
            for (final u in newUsers) {
              final id = (u['id_user'] as num).toInt();
              if (!existingIds.contains(id)) {
                _followers.add(u);
                existingIds.add(id);
              }
            }
          }
          _followersPage = nextPage;
          _followersTotal = total;
          _followersHasMore = hasMore;
          _followersLoaded = true;
          _followersLoading = false;
          _followersLoadingMore = false;
          _followersError = null;
        } else {
          if (reset) {
            _following = newUsers;
          } else {
            final existingIds = _following
                .map((u) => (u['id_user'] as num).toInt())
                .toSet();
            for (final u in newUsers) {
              final id = (u['id_user'] as num).toInt();
              if (!existingIds.contains(id)) {
                _following.add(u);
                existingIds.add(id);
              }
            }
          }
          _followingPage = nextPage;
          _followingTotal = total;
          _followingHasMore = hasMore;
          _followingLoaded = true;
          _followingLoading = false;
          _followingLoadingMore = false;
          _followingError = null;
        }
      });
    } catch (e) {
      if (!mounted) return;
      final currentSeq = isFollowers ? _followersSeq : _followingSeq;
      if (seq != currentSeq) return;

      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        if (isFollowers) {
          _followersLoading = false;
          _followersLoadingMore = false;
          if (reset && _followers.isEmpty) {
            _followersError = msg;
          }
        } else {
          _followingLoading = false;
          _followingLoadingMore = false;
          if (reset && _following.isEmpty) {
            _followingError = msg;
          }
        }
      });

      final hasExisting =
          isFollowers ? _followers.isNotEmpty : _following.isNotEmpty;
      if (!reset || hasExisting) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  }

  void _onTabSelected(int index) {
    if (_selectedTab == index) return;
    setState(() => _selectedTab = index);
    final loaded = index == 0 ? _followersLoaded : _followingLoaded;
    if (!loaded) {
      _loadTab(index, reset: true);
    }
  }

  Future<void> _openUserProfile(int targetId, String name) async {
    final blocked = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ProfilePage(idUser: targetId)),
    );
    if (!mounted) return;

    if (blocked == true) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$name diblokir')));
    }

    // Tandai tab lain agar ikut segar jika nanti dibuka, lalu muat ulang tab aktif
    if (_selectedTab == 0) {
      _followingLoaded = false;
    } else {
      _followersLoaded = false;
    }
    await _loadTab(_selectedTab, reset: true);
  }

  Future<void> _toggleFollowUser(_ProfileJson user) async {
    final targetId = (user['id_user'] as num).toInt();
    if (_togglingFollowIds.contains(targetId) || user['is_self'] == true) {
      return;
    }

    final currentlyFollowing = user['is_following'] == true;
    setState(() => _togglingFollowIds.add(targetId));

    try {
      final res = currentlyFollowing
          ? await PostService.unfollowUser(targetId)
          : await PostService.followUser(targetId);

      if (!mounted) return;

      if (res['status'] == 'not_available') {
        setState(() {
          _togglingFollowIds.remove(targetId);
          _followers.removeWhere(
            (u) => (u['id_user'] as num).toInt() == targetId,
          );
          _following.removeWhere(
            (u) => (u['id_user'] as num).toInt() == targetId,
          );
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

      final newFollowing = res['is_following'] == true;
      setState(() {
        _togglingFollowIds.remove(targetId);
        // Sinkronkan status tombol pada kedua daftar jika akun muncul di keduanya
        for (final item in _followers) {
          if ((item['id_user'] as num).toInt() == targetId) {
            item['is_following'] = newFollowing;
          }
        }
        for (final item in _following) {
          if ((item['id_user'] as num).toInt() == targetId) {
            item['is_following'] = newFollowing;
          }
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
      setState(() => _togglingFollowIds.remove(targetId));
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final followersLabel =
        _followersLoaded ? 'Pengikut ($_followersTotal)' : 'Pengikut';
    final followingLabel =
        _followingLoaded ? 'Mengikuti ($_followingTotal)' : 'Mengikuti';

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.profileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: _serif,
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: _ink,
                          ),
                        ),
                        Text(
                          widget.profileHandle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            if (!_isNotAvailable) ...[
              _TabChips(
                compact: true,
                selectedIndex: _selectedTab,
                onSelected: _onTabSelected,
                labels: [followersLabel, followingLabel],
              ),
              const SizedBox(height: 12),
            ],
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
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
                  'Daftar ini tidak ditemukan atau tidak dapat diakses.',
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

    final isFollowers = _selectedTab == 0;
    final users = isFollowers ? _followers : _following;
    final isLoading = isFollowers ? _followersLoading : _followingLoading;
    final isLoadingMore =
        isFollowers ? _followersLoadingMore : _followingLoadingMore;
    final hasMore = isFollowers ? _followersHasMore : _followingHasMore;
    final error = isFollowers ? _followersError : _followingError;

    if (isLoading && users.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: _ink));
    }

    if (error != null && users.isEmpty) {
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
                  error,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _muted, fontSize: 14),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => _loadTab(_selectedTab, reset: true),
                  style: FilledButton.styleFrom(backgroundColor: _ink),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (users.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadTab(_selectedTab, reset: true),
        color: _ink,
        child: ListView(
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
                  const Icon(Icons.people_outline, size: 32, color: _muted),
                  const SizedBox(height: 8),
                  Text(
                    isFollowers
                        ? 'Belum ada pengikut'
                        : 'Belum mengikuti siapa pun',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: _serif,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isFollowers
                        ? 'Pengguna yang mengikuti akun ini akan tampil di sini.'
                        : 'Akun yang diikuti pengguna ini akan tampil di sini.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _muted, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadTab(_selectedTab, reset: true),
      color: _ink,
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: users.length + (hasMore ? 1 : 0),
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          if (i == users.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Center(
                child: TextButton(
                  onPressed: isLoadingMore
                      ? null
                      : () => _loadTab(_selectedTab, reset: false),
                  style: TextButton.styleFrom(
                    backgroundColor: _chip,
                    foregroundColor: _ink,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoadingMore
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _ink,
                          ),
                        )
                      : const Text(
                          'Muat lebih banyak',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            );
          }

          final user = users[i];
          final targetId = (user['id_user'] as num).toInt();
          final name = user['name']?.toString() ?? 'Pengguna';
          return _UserListTile(
            user: user,
            showFollowButton: true,
            isTogglingFollow: _togglingFollowIds.contains(targetId),
            onTap: () => _openUserProfile(targetId, name),
            onFollowTap: () => _toggleFollowUser(user),
          );
        },
      ),
    );
  }
}