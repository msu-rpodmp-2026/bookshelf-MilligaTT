import 'exportable.dart';
import 'library_item.dart';
import 'reading_status.dart';
import 'searchable.dart';

class Book extends LibraryItem
    implements Searchable, Exportable, Comparable<Book> {
  @override
  final String title;
  final String author;
  final int year;
  final int pages;
  final Set<String> genres;
  final ReadingStatus status;
  final String? coverUrl; // Поле для ЛР5
  double? _rating;

  Book({
    required this.title,
    required this.author,
    this.year = 2024,
    this.pages = 100,
    Set<String>? genres,
    this.status = ReadingStatus.planned,
    this.coverUrl,
    double? rating,
  }) : genres = genres ?? <String>{} {
    this.rating = rating;
  }

  factory Book.fromJson(Map<String, dynamic> j) => Book(
    title: j['title'] as String? ?? 'Без названия',
    author: j['author'] as String? ?? 'Автор неизвестен',
    year: (j['year'] as num?)?.toInt() ?? 0,
    pages: (j['pages'] as num?)?.toInt() ?? 0,
    genres: (j['genres'] as List?)?.cast<String>().toSet() ?? <String>{},
    status: ReadingStatus.fromName(j['status'] as String? ?? ''),
    coverUrl: j['coverUrl'] as String?,
    rating: (j['rating'] as num?)?.toDouble(),
  );

  String get shortTitle =>
      title.length > 20 ? '${title.substring(0, 17)}...' : title;
  double get readingHours => pages / 50.0;
  int get age => DateTime.now().year - year;
  bool get isRated => _rating != null;

  double? get rating => _rating;
  set rating(double? value) {
    if (value != null && (value < 0 || value > 5)) {
      throw ArgumentError('Рейтинг должен быть от 0 до 5');
    }
    _rating = value;
  }

  @override
  bool matches(String query) {
    final q = query.toLowerCase();
    return title.toLowerCase().contains(q) ||
        author.toLowerCase().contains(q) ||
        genres.any((g) => g.toLowerCase().contains(q));
  }

  @override
  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'year': year,
    'pages': pages,
    'genres': genres.toList(),
    'status': status.name,
    if (coverUrl != null) 'coverUrl': coverUrl,
    if (rating != null) 'rating': rating,
  };

  @override
  String describe() =>
      '«$title» — $author, $year, $pages стр., '
      'жанры: ${genres.join(", ")}, статус: ${status.label}';

  @override
  String toString() => '«$shortTitle» ($author, $year)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Book &&
          title == other.title &&
          author == other.author &&
          year == other.year;

  @override
  int get hashCode => Object.hash(title, author, year);

  @override
  int compareTo(Book other) => title.compareTo(other.title);

  Book copyWith({
    String? title,
    String? author,
    int? year,
    int? pages,
    Set<String>? genres,
    ReadingStatus? status,
    String? coverUrl,
    double? rating,
  }) {
    return Book(
      title: title ?? this.title,
      author: author ?? this.author,
      year: year ?? this.year,
      pages: pages ?? this.pages,
      genres: genres ?? this.genres,
      status: status ?? this.status,
      coverUrl: coverUrl ?? this.coverUrl,
      rating: rating ?? this.rating,
    );
  }
}
