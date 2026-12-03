import 'package:flutter_test/flutter_test.dart';
import 'package:tale_mark/services/library_book_service.dart';

void main() {
  group('LibraryBookRecord', () {
    test('parses backend reading state and saved quotes', () {
      final record = LibraryBookRecord.fromJson({
        'id': 12,
        'status': 'Sedang Dibaca',
        'total_pages': 300,
        'current_page': 42,
        'rating': 4.5,
        'quotes': [
          {'label': 'PAGE 42', 'text': 'A saved quote.'},
        ],
      });

      expect(record.id, 12);
      expect(record.status, 'Sedang Dibaca');
      expect(record.totalPages, 300);
      expect(record.currentPage, 42);
      expect(record.rating, 4.5);
      expect(record.quotes, [
        {'label': 'PAGE 42', 'text': 'A saved quote.'},
      ]);
    });

    test('rejects records without an id or current page', () {
      expect(
        () => LibraryBookRecord.fromJson({'id': 1, 'current_page': 3}),
        throwsFormatException,
      );
    });
  });
}
