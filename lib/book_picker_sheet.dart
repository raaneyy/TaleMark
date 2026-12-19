part of 'feed.dart';

// ═══════════════════════════════════════════════════════════════
//  9. KARTU BUKU TERKAIT, NAVIGASI DETAIL, & PEMILIH BUKU RESMI
// ═══════════════════════════════════════════════════════════════

List<Color> _feedBookPalette(String title) {
  const palettes = [
    [Color(0xFF2C3E50), Color(0xFF1A252F)],
    [Color(0xFF4A3B32), Color(0xFF261E19)],
    [Color(0xFF2E4A3E), Color(0xFF172620)],
    [Color(0xFF3D354B), Color(0xFF1F1B26)],
    [Color(0xFF5A3E36), Color(0xFF2E1F1B)],
    [Color(0xFF2B4450), Color(0xFF152329)],
  ];
  final sum = title.codeUnits.fold<int>(0, (acc, c) => acc + c);
  return palettes[sum % palettes.length];
}

// Membuka halaman BookDetailScreen dari kartu BUKU TERKAIT di Feed/Profil/Pencarian
Future<void> _openRelatedBookDetail(
  BuildContext context,
  _ProfileJson post,
) async {
  final rawTitle = post['book_name']?.toString().trim() ?? '';
  if (rawTitle.isEmpty) return;

  final isOwner = post['is_owner'] == true;
  final rawAuthor = post['book_author']?.toString().trim() ?? '';
  final rawGenre = post['book_genre']?.toString().trim() ?? '';
  final colors = _feedBookPalette(rawTitle);

  final totalPages = (post['book_total_pages'] as num?)?.toInt() ?? 0;
  final currentPage = isOwner
      ? ((post['book_current_page'] as num?)?.toInt() ?? 0)
      : 0;
  final progress = totalPages > 0
      ? (currentPage / totalPages).clamp(0.0, 1.0).toDouble()
      : 0.0;

  final book = BookModel(
    idBuku: (post['id_buku'] as num?)?.toInt(),
    libraryId: isOwner ? (post['library_book_id'] as num?)?.toInt() : null,
    status: isOwner ? post['book_status']?.toString() : null,
    title: rawTitle,
    author: rawAuthor.isNotEmpty ? rawAuthor : 'Penulis Tidak Diketahui',
    genre: rawGenre.isNotEmpty ? rawGenre : 'Buku',
    coverTopColor: colors[0],
    coverBottomColor: colors[1],
    coverUrl: post['book_cover_url']?.toString(),
    progress: progress,
    totalPages: totalPages,
    currentPage: currentPage,
    rating: (post['book_rating'] as num?)?.toDouble() ?? 0.0,
    description: post['book_description']?.toString() ?? '',
    year: int.tryParse(post['book_year']?.toString() ?? ''),
    format: post['book_format']?.toString(),
    isFavorite: post['book_is_favorite'] == true,
  );

  await Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => BookDetailScreen(book: book)),
  );
}

class _BookCoverThumb extends StatelessWidget {
  final String? coverUrl;
  final double width;
  final double height;

  const _BookCoverThumb({
    this.coverUrl,
    this.width = 46,
    this.height = 66,
  });

  @override
  Widget build(BuildContext context) {
    final url = coverUrl?.trim() ?? '';
    final placeholder = Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _chip,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE0DFDB)),
      ),
      child: const Icon(
        Icons.menu_book_outlined,
        size: 20,
        color: _muted,
      ),
    );

    if (url.isEmpty ||
        (!url.startsWith('http://') && !url.startsWith('https://'))) {
      return placeholder;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }
}

class _RelatedBookCard extends StatelessWidget {
  final String title;
  final String? author;
  final String? coverUrl;
  final String? year;
  final String? page;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;
  final Color backgroundColor;
  final bool showBorder;

  const _RelatedBookCard({
    required this.title,
    this.author,
    this.coverUrl,
    this.year,
    this.page,
    this.onTap,
    this.onEdit,
    this.onRemove,
    this.backgroundColor = Colors.white,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final cleanAuthor = author?.trim() ?? '';
    final cleanYear = year?.trim() ?? '';
    final cleanPage = page?.trim() ?? '';

    final metaParts = <String>[];
    if (cleanAuthor.isNotEmpty) metaParts.add(cleanAuthor);
    if (cleanYear.isNotEmpty) metaParts.add(cleanYear);
    final metaLine = metaParts.join(' • ');

    final content = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: showBorder ? Border.all(color: const Color(0xFFE6E5E2)) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _BookCoverThumb(coverUrl: coverUrl),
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _accentBg,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text(
                        'BUKU TERKAIT',
                        style: TextStyle(
                          color: _accent,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    if (cleanPage.isNotEmpty)
                      Text(
                        'Hal. $cleanPage',
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: _serif,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
                if (metaLine.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    metaLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _muted, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
          if (onEdit != null)
            IconButton(
              onPressed: onEdit,
              tooltip: 'Ubah buku terkait',
              icon: const Icon(Icons.edit_outlined, size: 19, color: _muted),
              padding: const EdgeInsets.all(6),
              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            ),
          if (onRemove != null)
            IconButton(
              onPressed: onRemove,
              tooltip: 'Lepas buku terkait',
              icon: const Icon(Icons.close, size: 19, color: _muted),
              padding: const EdgeInsets.all(6),
              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            ),
          if (onTap != null && onEdit == null && onRemove == null)
            const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Icon(Icons.chevron_right_rounded, size: 22, color: _muted),
            ),
        ],
      ),
    );

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16),
      child: onTap != null
          ? InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: content,
            )
          : content,
    );
  }
}

Future<_ProfileJson?> showBookPickerSheet(
  BuildContext context, {
  _ProfileJson? initialBook,
}) {
  return showModalBottomSheet<_ProfileJson>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: _bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _BookPickerSheet(initialBook: initialBook),
  );
}

class _BookPickerSheet extends StatefulWidget {
  final _ProfileJson? initialBook;

  const _BookPickerSheet({this.initialBook});

  @override
  State<_BookPickerSheet> createState() => _BookPickerSheetState();
}

class _BookPickerSheetState extends State<_BookPickerSheet> {
  static const int _fallbackMaxPage = 5000;

  int get _pickedTotalPages {
    final pages = (_pickedBook?['book_total_pages'] as num?)?.toInt() ?? 0;
    return pages > 0 ? pages : 0;
  }

  late int _selectedTab; // 0 = Dari Library, 1 = Katalog Resmi, 2 = Open Library

  // Pilihan aktif bersama lintas tab
  _ProfileJson? _pickedBook;
  final TextEditingController _pageCtrl = TextEditingController();
  String? _pageError;

  // Tab 0: Dari Library
  final TextEditingController _libSearchCtrl = TextEditingController();
  List<_ProfileJson> _libraryBooks = [];
  bool _libLoading = true;
  String? _libError;

  // Tab 1: Katalog Resmi (tabel buku disetujui Admin)
  final TextEditingController _catSearchCtrl = TextEditingController();
  List<_ProfileJson> _catalogBooks = [];
  bool _catLoaded = false;
  bool _catLoading = false;
  String? _catError;

  // Tab 2: Open Library API
  final TextEditingController _olSearchCtrl = TextEditingController();
  List<_ProfileJson> _olBooks = [];
  bool _olSearched = false;
  bool _olLoading = false;
  String? _olError;

  @override
  void initState() {
    super.initState();
    final init = widget.initialBook;
    final initSource = init?['book_source']?.toString() ?? '';

    if (initSource == 'catalog') {
      _selectedTab = 1;
    } else if (initSource == 'open_library') {
      _selectedTab = 2;
    } else {
      _selectedTab = 0;
    }

    if (init != null &&
        (init['book_title']?.toString().trim().isNotEmpty == true)) {
      _pageCtrl.text = init['book_page']?.toString() ?? '';
      if (initSource == 'library' ||
          initSource == 'catalog' ||
          initSource == 'open_library') {
        _pickedBook = _ProfileJson.from(init);
      }
    }

    _loadLibraryBooks();
    if (_selectedTab == 1) {
      _loadCatalogBooks();
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _libSearchCtrl.dispose();
    _catSearchCtrl.dispose();
    _olSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLibraryBooks() async {
    setState(() {
      _libLoading = true;
      _libError = null;
    });

    try {
      final list = await PostService.getMyLibraryBooks();
      if (!mounted) return;
      setState(() {
        _libraryBooks = list;
        _libLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _libError = e.toString().replaceFirst('Exception: ', '');
        _libLoading = false;
      });
    }
  }

  Future<void> _loadCatalogBooks({String? query}) async {
    setState(() {
      _catLoading = true;
      _catError = null;
    });

    try {
      final list = await PostService.getCatalogBooks(search: query);
      if (!mounted) return;
      setState(() {
        _catalogBooks = list;
        _catLoaded = true;
        _catLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _catError = e.toString().replaceFirst('Exception: ', '');
        _catLoading = false;
      });
    }
  }

  Future<void> _searchOpenLibrary() async {
    final q = _olSearchCtrl.text.trim();
    if (q.length < 2) {
      setState(() {
        _olError = 'Ketik minimal 2 karakter untuk mencari di Open Library.';
      });
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _olLoading = true;
      _olError = null;
      _olSearched = true;
    });

    final res = await BookService.searchBooks(q);
    if (!mounted) return;

    if (res['success'] == true) {
      final List rawList = (res['data'] is List) ? res['data'] as List : [];
      final books = rawList.map((e) => _ProfileJson.from(e as Map)).toList();
      setState(() {
        _olBooks = books;
        _olLoading = false;
      });
    } else {
      setState(() {
        _olBooks = [];
        _olLoading = false;
        _olError = res['message']?.toString() ??
            'Gagal mencari buku di Open Library.';
      });
    }
  }

  void _onTabSelected(int index) {
    if (_selectedTab == index) return;
    setState(() => _selectedTab = index);
    if (index == 1 && !_catLoaded && !_catLoading) {
      _loadCatalogBooks();
    }
  }

  void _selectLibraryBook(_ProfileJson b) {
    if (b['is_selectable'] != true) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Buku manual pribadi belum terdaftar di katalog resmi. '
              'Cari versi resminya di tab Katalog Resmi atau Open Library.',
            ),
          ),
        );
      return;
    }

    setState(() {
      _pageError = null;
      _pickedBook = {
        'library_book_id': (b['id'] as num).toInt(),
        'id_buku': (b['id_buku'] as num?)?.toInt(),
        'book_source': 'library',
        'book_title': b['title']?.toString().trim() ?? 'Buku',
        'book_author': b['author']?.toString().trim(),
        'book_cover_url': b['cover_url']?.toString().trim(),
        'book_year': b['year']?.toString().trim(),
        'book_genre': b['genre']?.toString().trim(),
        'book_total_pages': (b['total_pages'] as num?)?.toInt(),
        'book_isbn': b['isbn']?.toString().trim(),
      };
    });
  }

  void _selectCatalogBook(_ProfileJson b) {
    setState(() {
      _pageError = null;
      _pickedBook = {
        'library_book_id': null,
        'id_buku': (b['id_buku'] as num).toInt(),
        'book_source': 'catalog',
        'book_title': b['title']?.toString().trim() ?? 'Buku',
        'book_author': b['author']?.toString().trim(),
        'book_cover_url': b['cover_url']?.toString().trim(),
        'book_year': b['year']?.toString().trim(),
        'book_genre': b['genre']?.toString().trim(),
        'book_total_pages': (b['total_pages'] as num?)?.toInt(),
        'book_isbn': b['isbn']?.toString().trim(),
      };
    });
  }

  void _selectOpenLibraryBook(_ProfileJson b) {
    final title = b['book_name']?.toString().trim() ?? '';
    if (title.isEmpty) return;

    final rawYear = b['tahun']?.toString().trim() ?? '';
    final rawPages = int.tryParse('${b['page'] ?? ''}');
    final rawCover = b['cover_url']?.toString().trim() ?? '';

    setState(() {
      _pageError = null;
      _pickedBook = {
        'library_book_id': null,
        'id_buku': null,
        'book_source': 'open_library',
        'book_title': title,
        'book_author': b['author']?.toString().trim(),
        'book_cover_url': rawCover.isNotEmpty ? rawCover : null,
        'book_year': rawYear.isNotEmpty ? rawYear : null,
        'book_genre': b['genre']?.toString().trim(),
        'book_total_pages': rawPages,
        'book_isbn': b['isbn']?.toString().trim(),
      };
    });
  }

  void _confirmSelection() {
    final picked = _pickedBook;
    if (picked == null) return;

    final rawPage = _pageCtrl.text.trim();
    String? validatedPage;

    if (rawPage.isNotEmpty) {
      final pageNum = int.tryParse(rawPage);
      if (pageNum == null || pageNum < 1) {
        setState(() {
          _pageError = 'Nomor halaman minimal 1.';
        });
        return;
      }

      final totalPages = _pickedTotalPages;
      if (totalPages > 0 && pageNum > totalPages) {
        setState(() {
          _pageError =
              'Buku ini hanya memiliki $totalPages halaman.';
        });
        return;
      }

      if (totalPages == 0 && pageNum > _fallbackMaxPage) {
        setState(() {
          _pageError = 'Nomor halaman maksimal $_fallbackMaxPage.';
        });
        return;
      }

      validatedPage = '$pageNum';
    }

    final result = _ProfileJson.from(picked);
    result['book_page'] = validatedPage;
    Navigator.pop<_ProfileJson>(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final picked = _pickedBook;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.84,
        child: Column(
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
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, size: 22),
                    ),
                  ),
                  const Text(
                    'Pilih Buku Terkait',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE6E5E2)),
            const SizedBox(height: 10),
            _TabChips(
              compact: true,
              selectedIndex: _selectedTab,
              onSelected: _onTabSelected,
              labels: const ['Dari Library', 'Katalog Resmi', 'Open Library'],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _selectedTab == 0
                  ? _buildLibraryTab()
                  : (_selectedTab == 1
                        ? _buildCatalogTab()
                        : _buildOpenLibraryTab()),
            ),
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE6E5E2))),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (picked != null) ...[
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 16,
                            color: _accent,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Terpilih: ${picked['book_title']}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: _ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    TextField(
                      controller: _pageCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 5,
                      onChanged: (_) {
                        if (_pageError != null) {
                          setState(() => _pageError = null);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: _pickedTotalPages > 0
                            ? 'Nomor halaman (opsional, 1–$_pickedTotalPages)'
                            : 'Nomor halaman (opsional, maks. $_fallbackMaxPage)',
                        hintText: _pickedTotalPages > 0
                            ? 'mis. ${_pickedTotalPages >= 42 ? 42 : 1}'
                            : 'mis. 42',
                        errorText: _pageError,
                        counterText: '',
                        filled: true,
                        fillColor: _chip,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: FilledButton(
                        onPressed: picked != null ? _confirmSelection : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: _ink,
                          disabledBackgroundColor: const Color(0xFFD0CFCB),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Gunakan Buku',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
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
    );
  }

  Widget _buildLibraryTab() {
    final q = _libSearchCtrl.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _libraryBooks
        : _libraryBooks.where((b) {
            final t = (b['title']?.toString() ?? '').toLowerCase();
            final a = (b['author']?.toString() ?? '').toLowerCase();
            return t.contains(q) || a.contains(q);
          }).toList();

    final pickedLibId = _pickedBook?['book_source'] == 'library'
        ? (_pickedBook?['library_book_id'] as num?)?.toInt()
        : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _libSearchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Filter buku di Library milikmu…',
              hintStyle: const TextStyle(color: _muted, fontSize: 14),
              prefixIcon: const Icon(Icons.search, color: _muted, size: 20),
              suffixIcon: _libSearchCtrl.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _libSearchCtrl.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close, size: 18, color: _muted),
                    )
                  : null,
              filled: true,
              fillColor: _chip,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: _libLoading
              ? const Center(child: CircularProgressIndicator(color: _ink))
              : _libError != null
                  ? _buildErrorBox(_libError!, _loadLibraryBooks)
                  : filtered.isEmpty
                      ? _buildEmptyBox(
                          title: _libraryBooks.isEmpty
                              ? 'Library milikmu masih kosong'
                              : 'Buku tidak ditemukan di Library',
                          subtitle:
                              'Coba cari bukumu di tab Katalog Resmi atau Open Library.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final book = filtered[i];
                            final id = (book['id'] as num).toInt();
                            final selectable = book['is_selectable'] == true;
                            final isSelected = selectable && pickedLibId == id;
                            final reason = book['disabled_reason']?.toString();

                            return _buildSelectableBookRow(
                              title: book['title']?.toString() ?? 'Buku',
                              author: book['author']?.toString() ?? '',
                              year: book['year']?.toString() ?? '',
                              coverUrl: book['cover_url']?.toString(),
                              isSelected: isSelected,
                              isSelectable: selectable,
                              badgeText: selectable
                                  ? 'Resmi'
                                  : (reason ?? 'Buku pribadi'),
                              onTap: () => _selectLibraryBook(book),
                            );
                          },
                        ),
        ),
      ],
    );
  }

  Widget _buildCatalogTab() {
    final pickedCatalogId = _pickedBook?['book_source'] == 'catalog'
        ? (_pickedBook?['id_buku'] as num?)?.toInt()
        : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _catSearchCtrl,
            textInputAction: TextInputAction.search,
            onSubmitted: (v) => _loadCatalogBooks(query: v),
            decoration: InputDecoration(
              hintText: 'Cari di katalog resmi TaleMark…',
              hintStyle: const TextStyle(color: _muted, fontSize: 14),
              prefixIcon: const Icon(Icons.search, color: _muted, size: 20),
              suffixIcon: IconButton(
                onPressed: () => _loadCatalogBooks(query: _catSearchCtrl.text),
                icon: const Icon(Icons.arrow_forward, size: 19, color: _ink),
              ),
              filled: true,
              fillColor: _chip,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: _catLoading
              ? const Center(child: CircularProgressIndicator(color: _ink))
              : _catError != null
                  ? _buildErrorBox(
                      _catError!,
                      () => _loadCatalogBooks(query: _catSearchCtrl.text),
                    )
                  : _catalogBooks.isEmpty
                      ? _buildEmptyBox(
                          title: 'Belum ada buku katalog yang cocok',
                          subtitle:
                              'Coba kata kunci lain atau cari lewat tab Open Library.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          itemCount: _catalogBooks.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final book = _catalogBooks[i];
                            final idBuku = (book['id_buku'] as num).toInt();
                            final isSelected = pickedCatalogId == idBuku;

                            return _buildSelectableBookRow(
                              title: book['title']?.toString() ?? 'Buku',
                              author: book['author']?.toString() ?? '',
                              year: book['year']?.toString() ?? '',
                              coverUrl: book['cover_url']?.toString(),
                              isSelected: isSelected,
                              isSelectable: true,
                              badgeText: 'Katalog Resmi',
                              onTap: () => _selectCatalogBook(book),
                            );
                          },
                        ),
        ),
      ],
    );
  }

  Widget _buildOpenLibraryTab() {
    final isPickedOl = _pickedBook?['book_source'] == 'open_library';
    final pickedTitle = _pickedBook?['book_title']?.toString() ?? '';
    final pickedAuthor = _pickedBook?['book_author']?.toString() ?? '';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _olSearchCtrl,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _searchOpenLibrary(),
                  decoration: InputDecoration(
                    hintText: 'Cari judul/penulis di Open Library…',
                    hintStyle: const TextStyle(color: _muted, fontSize: 14),
                    prefixIcon: const Icon(
                      Icons.public,
                      color: _muted,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: _chip,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _olLoading ? null : _searchOpenLibrary,
                style: FilledButton.styleFrom(
                  backgroundColor: _ink,
                  minimumSize: const Size(54, 46),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Cari'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: _olLoading
              ? const Center(child: CircularProgressIndicator(color: _ink))
              : _olError != null
                  ? _buildErrorBox(_olError!, _searchOpenLibrary)
                  : !_olSearched
                      ? _buildEmptyBox(
                          title: 'Cari Buku di Open Library',
                          subtitle:
                              'Ketik judul atau penulis (min. 2 karakter) lalu tekan Cari '
                              'untuk menautkan buku resmi lengkap dengan sampulnya.',
                        )
                      : _olBooks.isEmpty
                          ? _buildEmptyBox(
                              title: 'Buku tidak ditemukan di Open Library',
                              subtitle:
                                  'Buku belum terdaftar di Katalog Resmi maupun Open Library. '
                                  'Kamu tetap bisa membagikan kutipan tanpa menautkan buku.',
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                              itemCount: _olBooks.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (_, i) {
                                final book = _olBooks[i];
                                final title =
                                    book['book_name']?.toString().trim() ??
                                    'Tanpa Judul';
                                final author =
                                    book['author']?.toString().trim() ?? '';
                                final year =
                                    book['tahun']?.toString().trim() ?? '';
                                final isSelected = isPickedOl &&
                                    pickedTitle == title &&
                                    pickedAuthor == author;

                                return _buildSelectableBookRow(
                                  title: title,
                                  author: author,
                                  year: year,
                                  coverUrl: book['cover_url']?.toString(),
                                  isSelected: isSelected,
                                  isSelectable: true,
                                  badgeText: 'Open Library',
                                  onTap: () => _selectOpenLibraryBook(book),
                                );
                              },
                            ),
        ),
      ],
    );
  }

  Widget _buildSelectableBookRow({
    required String title,
    required String author,
    required String year,
    required String? coverUrl,
    required bool isSelected,
    required bool isSelectable,
    required String badgeText,
    required VoidCallback onTap,
  }) {
    final meta = [
      if (author.isNotEmpty) author,
      if (year.isNotEmpty) year,
    ].join(' • ');

    return Opacity(
      opacity: isSelectable ? 1.0 : 0.52,
      child: Material(
        color: isSelectable ? Colors.white : const Color(0xFFF3F2EF),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? _ink : const Color(0xFFE6E5E2),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                _BookCoverThumb(coverUrl: coverUrl, width: 40, height: 58),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: _serif,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (meta.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        badgeText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isSelectable ? _accent : _muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  !isSelectable
                      ? Icons.lock_outline
                      : (isSelected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked),
                  color: !isSelectable
                      ? _muted
                      : (isSelected ? _ink : _muted),
                  size: 21,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBox(String message, VoidCallback onRetry) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(backgroundColor: _ink),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyBox({required String title, required String subtitle}) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_stories_outlined, size: 34, color: _muted),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: _serif,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _muted,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}