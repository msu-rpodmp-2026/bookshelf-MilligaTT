import 'book.dart';
import 'library_item.dart';
import 'searchable.dart';

class Library<T extends LibraryItem> {
  final List<T> _items = [];

  List<T> get items => List.unmodifiable(_items);
  int get count => _items.length;

  void add(T item) {
    if (!_items.contains(item)) {
      _items.add(item);
    } else {
      print('Предмет уже существует в библиотеке (дубликат).');
    }
  }

  bool remove(T item) => _items.remove(item);

  /// Полная очистка каталога (нужна при импорте CSV «с заменой»).
  void clear() => _items.clear();

  T? findByTitle(String title) {
    for (final item in _items) {
      if (item.title == title) return item;
    }
    return null;
  }

  Iterable<T> search(String query) {
    return _items.where(
      (item) => item is Searchable && (item as Searchable).matches(query),
    );
  }

  Iterable<T> where(bool Function(T test) predicate) => _items.where(predicate);

  Map<String, int> countByGenre() {
    final Map<String, int> result = {};
    for (final item in _items) {
      if (item is Book) {
        for (final genre in item.genres) {
          result[genre] = (result[genre] ?? 0) + 1;
        }
      }
    }
    return result;
  }
}
