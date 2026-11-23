import 'book.dart';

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
