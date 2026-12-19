import 'package:material_ui/material_ui.dart';
import 'services/post_service.dart';

const _kBg = Color(0xFFFAFAF8);
const _kCard = Colors.white;
const _kInk = Color(0xFF111111);
const _kMuted = Color(0xFF8A8A86);
const _kBody = Color(0xFF4A4A48);
const _kSub = Color(0xFF6B6B6B);
const _kInset = Color(0xFFF4F4F2);
const _kSerif = 'Newsreader';
const _kSans = 'Inter';

class BlockedUsersPage extends StatefulWidget {
  const BlockedUsersPage({super.key});

  @override
  State<BlockedUsersPage> createState() => _BlockedUsersPageState();
}

class _BlockedUsersPageState extends State<BlockedUsersPage> {
  List<Map<String, dynamic>> _blockedUsers = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _hasChanged = false;
  final Set<int> _unblockingIds = {};

  @override
  void initState() {
    super.initState();
    _loadBlockedUsers();
  }

  Future<void> _loadBlockedUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await PostService.getBlockedUsers();
      if (!mounted) return;
      setState(() {
        _blockedUsers = list;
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

  Future<void> _confirmAndUnblock(Map<String, dynamic> user) async {
    final idUser = (user['id_user'] as num).toInt();
    final name = user['name']?.toString() ?? 'Pengguna';
    final handle = user['handle']?.toString() ?? '@reader';

    if (_unblockingIds.contains(idUser)) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Buka blokir $name?',
          style: const TextStyle(
            fontFamily: _kSerif,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: _kInk,
          ),
        ),
        content: Text(
          'Postingan $handle akan dapat muncul kembali di feed-mu, dan kalian dapat saling berinteraksi lagi.',
          style: const TextStyle(
            fontFamily: _kSans,
            fontSize: 14,
            height: 1.5,
            color: _kSub,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: TextButton.styleFrom(foregroundColor: _kBody),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: _kInk,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Buka Blokir'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _unblockingIds.add(idUser));
    try {
      final msg = await PostService.unblockUser(idUser);
      if (!mounted) return;
      setState(() {
        _unblockingIds.remove(idUser);
        _blockedUsers.removeWhere(
          (item) => (item['id_user'] as num).toInt() == idUser,
        );
        _hasChanged = true;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _unblockingIds.remove(idUser));
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, _hasChanged);
        }
      },
      child: Scaffold(
        backgroundColor: _kBg,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 22, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context, _hasChanged),
                      icon: const Icon(
                        Icons.chevron_left_rounded,
                        size: 34,
                        color: _kInk,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Akun Diblokir',
                      style: TextStyle(
                        fontFamily: _kSerif,
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                        color: _kInk,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadBlockedUsers,
                  color: _kInk,
                  child: _buildBody(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: _kInk));
    }

    if (_errorMessage != null) {
      return ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _kCard,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: _kSans,
                    fontSize: 14,
                    color: _kSub,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _loadBlockedUsers,
                  style: FilledButton.styleFrom(backgroundColor: _kInk),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (_blockedUsers.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            decoration: BoxDecoration(
              color: _kCard,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Column(
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 36, color: _kMuted),
                SizedBox(height: 12),
                Text(
                  'Belum ada akun yang diblokir',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: _kSerif,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: _kInk,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Akun yang kamu blokir dari Feed atau profil akan muncul di sini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: _kSans,
                    fontSize: 13.5,
                    height: 1.5,
                    color: _kSub,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
      itemCount: _blockedUsers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, index) {
        final user = _blockedUsers[index];
        final idUser = (user['id_user'] as num).toInt();
        final name = user['name']?.toString() ?? 'Pengguna';
        final handle = user['handle']?.toString() ?? '@reader';
        final blockedDate = user['blocked_date']?.toString();
        final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
        final isUnblocking = _unblockingIds.contains(idUser);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _kCard,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: _kInset,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontFamily: _kSerif,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: _kBody,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: _kSans,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: _kInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      blockedDate != null
                          ? '$handle · $blockedDate'
                          : handle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: _kSans,
                        fontSize: 13,
                        color: _kSub,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              TextButton(
                onPressed: isUnblocking ? null : () => _confirmAndUnblock(user),
                style: TextButton.styleFrom(
                  backgroundColor: _kInset,
                  foregroundColor: _kInk,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: _kSans,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: isUnblocking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _kInk,
                        ),
                      )
                    : const Text('Buka Blokir'),
              ),
            ],
          ),
        );
      },
    );
  }
}