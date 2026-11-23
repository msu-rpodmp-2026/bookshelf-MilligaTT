import 'book.dart';
import 'borrowable.dart';
import 'loggable.dart';
import 'rateable.dart';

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
