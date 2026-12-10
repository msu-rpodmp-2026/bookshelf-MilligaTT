import 'book.dart';
import 'borrowable.dart';
import 'loggable.dart';
import 'rateable.dart';
import 'reading_status.dart';

class PaperBook extends Book with Rateable, Loggable, Borrowable {
  final int shelf;

  PaperBook({
    required super.title,
    required super.author,
    required this.shelf,
    super.year,
    super.pages,
    super.genres,
    super.status,
    super.rating,
  });

  factory PaperBook.fromJson(Map<String, dynamic> j) => PaperBook(
    title: j['title'] as String? ?? 'Без названия',
    author: j['author'] as String? ?? 'Автор неизвестен',
    year: (j['year'] as num?)?.toInt() ?? 0,
    pages: (j['pages'] as num?)?.toInt() ?? 0,
    genres: (j['genres'] as List?)?.cast<String>().toSet() ?? <String>{},
    status: ReadingStatus.fromName(j['status'] as String? ?? ''),
    rating: (j['rating'] as num?)?.toDouble(),
    shelf: (j['shelf'] as num?)?.toInt() ?? 1,
  );

  @override
  String describe() {
    final borrowedStr = isBorrowed ? ' [Выдана]' : '';
    return '«$title» (бумажная) — $author, полка $shelf, '
        'статус: ${status.label}$borrowedStr';
  }

  @override
  Map<String, dynamic> toJson() {
    final map = super.toJson();
    map['type'] = 'PaperBook';
    map['shelf'] = shelf;
    map['isBorrowed'] = isBorrowed;
    return map;
  }
}
