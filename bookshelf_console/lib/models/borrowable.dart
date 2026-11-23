import 'book.dart';

mixin Borrowable on Book {
  DateTime? _dueDate;

  bool get isBorrowed => _dueDate != null;

  void borrow(int days) {
    _dueDate = DateTime.now().add(Duration(days: days));
    print(
      'Книга «$title» выдана на $days дней. '
      'Вернуть до: ${_dueDate.toString().split(' ')[0]}',
    );
  }

  void giveBack() {
    _dueDate = null;
    print('Книга «$title» возвращена.');
  }
}
