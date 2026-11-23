import 'book.dart';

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
