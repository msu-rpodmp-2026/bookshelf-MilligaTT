import 'book.dart';
import 'reading_status.dart';

class EBook extends Book {
  final String format;
  final double sizeMb;

  EBook({
    required super.title,
    required super.author,
    required this.format,
    required this.sizeMb,
    super.year,
    super.pages,
    super.genres,
    super.status,
    super.rating,
  });

  factory EBook.fromJson(Map<String, dynamic> j) => EBook(
    title: j['title'] as String? ?? 'Без названия',
    author: j['author'] as String? ?? 'Автор неизвестен',
    year: (j['year'] as num?)?.toInt() ?? 0,
    pages: (j['pages'] as num?)?.toInt() ?? 0,
    genres: (j['genres'] as List?)?.cast<String>().toSet() ?? <String>{},
    status: ReadingStatus.fromName(j['status'] as String? ?? ''),
    rating: (j['rating'] as num?)?.toDouble(),
    format: j['format'] as String? ?? 'PDF',
    sizeMb: (j['sizeMb'] as num?)?.toDouble() ?? 0.0,
  );

  @override
  String describe() =>
      '«$title» (электронная) — $author, формат $format, '
      '$sizeMb МБ, статус: ${status.label}';

  @override
  Map<String, dynamic> toJson() {
    final map = super.toJson();
    map['type'] = 'EBook';
    map['format'] = format;
    map['sizeMb'] = sizeMb;
    return map;
  }
}
