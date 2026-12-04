import 'book.dart';
import 'reading_status.dart';

class AudioBook extends Book {
  final Duration duration;
  final String narrator;

  AudioBook({
    required super.title,
    required super.author,
    required this.duration,
    required this.narrator,
    super.year,
    super.pages,
    super.genres,
    super.status,
    super.rating,
  });

  factory AudioBook.fromJson(Map<String, dynamic> j) => AudioBook(
    title: j['title'] as String? ?? 'Без названия',
    author: j['author'] as String? ?? 'Автор неизвестен',
    year: (j['year'] as num?)?.toInt() ?? 0,
    pages: (j['pages'] as num?)?.toInt() ?? 0,
    genres: (j['genres'] as List?)?.cast<String>().toSet() ?? <String>{},
    status: ReadingStatus.fromName(j['status'] as String? ?? ''),
    rating: (j['rating'] as num?)?.toDouble(),
    duration: Duration(minutes: (j['durationMinutes'] as num?)?.toInt() ?? 0),
    narrator: j['narrator'] as String? ?? 'Неизвестен',
  );

  @override
  double get readingHours => duration.inMinutes / 60.0;

  @override
  String describe() =>
      '«$title» (аудио) — $author, читает $narrator, '
      '${duration.inMinutes} мин., статус: ${status.label}';

  @override
  Map<String, dynamic> toJson() {
    final map = super.toJson();
    map['type'] = 'AudioBook';
    map['durationMinutes'] = duration.inMinutes;
    map['narrator'] = narrator;
    return map;
  }
}
