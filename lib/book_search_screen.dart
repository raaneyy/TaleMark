import 'package:material_ui/material_ui.dart';

import 'services/book_search_service.dart';

class BookSearchScreen extends StatefulWidget {
  final String query;

  const BookSearchScreen({super.key, required this.query});

  @override
  State<BookSearchScreen> createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  late final TextEditingController _queryController;
  final List<BookSearchResult> _books = [];
  int _page = 1;
  int _perPage = 20;
  int _total = 0;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(text: widget.query);
    _loadBooks();
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _loadBooks({bool nextPage = false}) async {
    final query = _queryController.text.trim();
    if (query.isEmpty || _isLoading) return;

    final requestedPage = nextPage ? _page + 1 : 1;
    setState(() {
      _isLoading = true;
      _error = null;
      if (!nextPage) {
        _books.clear();
        _page = 1;
      }
    });

    try {
      final result = await BookSearchService.search(query, page: requestedPage);
      if (!mounted) return;
      setState(() {
        _books.addAll(result.books);
        _page = result.page;
        _perPage = result.perPage;
        _total = result.total;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasMore = _page * _perPage < _total;

    return Scaffold(
      appBar: AppBar(title: const Text('Cari Buku')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _queryController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _loadBooks(),
              decoration: InputDecoration(
                hintText: 'Judul, penulis, atau ISBN',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Cari',
                  onPressed: () => _loadBooks(),
                  icon: const Icon(Icons.arrow_forward),
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _loadBooks(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  if (_error != null)
                    _Message(
                      message: _error!,
                      action: TextButton(
                        onPressed: () => _loadBooks(),
                        child: const Text('Coba lagi'),
                      ),
                    )
                  else if (_isLoading && _books.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (!_isLoading && _books.isEmpty)
                    const _Message(message: 'Tidak ada buku yang ditemukan.')
                  else ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '$_total hasil untuk "${_queryController.text.trim()}"',
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ),
                    for (final book in _books) _BookSearchTile(book: book),
                    if (hasMore)
                      Center(
                        child: TextButton(
                          onPressed: _isLoading
                              ? null
                              : () => _loadBooks(nextPage: true),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Muat lebih banyak'),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookSearchTile extends StatelessWidget {
  final BookSearchResult book;

  const _BookSearchTile({required this.book});

  @override
  Widget build(BuildContext context) {
    final details = [
      if (book.authors.isNotEmpty) book.authors.join(', '),
      if (book.firstPublishYear != null) '${book.firstPublishYear}',
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: SizedBox(
          width: 52,
          height: 72,
          child: book.coverUrl == null
              ? const _CoverPlaceholder()
              : Image.network(
                  book.coverUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _CoverPlaceholder(),
                ),
        ),
        title: Text(
          book.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            details.isEmpty ? 'Penulis tidak diketahui' : details.join(' · '),
          ),
        ),
      ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder();

  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFFF0F0EE),
    alignment: Alignment.center,
    child: const Icon(Icons.menu_book_outlined, color: Colors.black45),
  );
}

class _Message extends StatelessWidget {
  final String message;
  final Widget? action;

  const _Message({required this.message, this.action});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 48),
    child: Column(
      children: [
        Text(message, textAlign: TextAlign.center),
        ?action,
      ],
    ),
  );
}
