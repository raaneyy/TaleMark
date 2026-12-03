import 'package:flutter_test/flutter_test.dart';
import 'package:tale_mark/services/book_search_service.dart';

void main() {
  group('BookSearchResult', () {
    test(
      'parses backend search fields and allows missing optional metadata',
      () {
        final result = BookSearchResult.fromJson({
          'title': 'The Hobbit',
          'authors': ['J. R. R. Tolkien'],
          'first_publish_year': 1937,
          'cover_url': 'https://covers.example/book.jpg',
        });

        expect(result.title, 'The Hobbit');
        expect(result.authors, ['J. R. R. Tolkien']);
        expect(result.firstPublishYear, 1937);
        expect(result.coverUrl, 'https://covers.example/book.jpg');

        final withoutOptionalFields = BookSearchResult.fromJson({
          'title': 'Untitled',
          'authors': [],
        });
        expect(withoutOptionalFields.firstPublishYear, isNull);
        expect(withoutOptionalFields.coverUrl, isNull);
      },
    );

    test('rejects malformed book records', () {
      expect(
        () => BookSearchResult.fromJson({'authors': []}),
        throwsFormatException,
      );
    });
  });
}
