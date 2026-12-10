import 'dart:async';

import '../models/book.dart';

void demoTask1() {
  print('\n--- Порядок выполнения ---');
  print('A');
  Future(() => print('B'));
  Future.delayed(Duration.zero, () => print('C'));
  Future.value(0).then((_) => print('D'));
  scheduleMicrotask(() => print('E'));
  print('F');
}

Future<String> slowTask(String name, int seconds) async {
  await Future.delayed(Duration(seconds: seconds));
  return 'Задача "$name" выполнена за $seconds сек.';
}

Future<void> demoTask2() async {
  print('\n--- Future и async/await ---');
  final sw = Stopwatch();

  print('1. Последовательный вызов (1с + 2с + 1с = 4с):');
  sw.start();
  await slowTask('A', 1);
  await slowTask('B', 2);
  await slowTask('C', 1);
  sw.stop();
  print('Общее время (последовательно): ${sw.elapsedMilliseconds} мс');

  print('\n2. Параллельный вызов через Future.wait (макс 2с):');
  sw.reset();
  sw.start();
  await Future.wait([slowTask('A', 1), slowTask('B', 2), slowTask('C', 1)]);
  sw.stop();
  print('Общее время (параллельно): ${sw.elapsedMilliseconds} мс');

  print('\n3. Future.any и timeout:');
  try {
    final result = await Future.any([
      slowTask('Быстрая', 1),
      slowTask('Медленная', 3),
    ]);
    print(result);

    await Future.delayed(Duration(seconds: 3))
        .timeout(Duration(milliseconds: 500));
  } on TimeoutException {
    print('Перехвачено TimeoutException: задача заняла слишком много времени.');
  }

  print('\n4. Забытый await:');
  print('Перед вызовом без await');
  slowTask('Забытая', 1); // Нет await
  print('После вызова без await (выполнится сразу, не дождавшись)');
  await Future.delayed(Duration(seconds: 2));
}

Stream<Book> bookStream(Iterable<Book> books) async* {
  for (final b in books) {
    await Future.delayed(const Duration(milliseconds: 300));
    yield b;
  }
}

class LibraryEvents {
  final _controller = StreamController<String>.broadcast();
  Stream<String> get stream => _controller.stream;

  void notify(String event) => _controller.add(event);
  void dispose() => _controller.close();
}

Future<void> demoTask3(List<Book> books) async {
  print('\n--- Потоки Stream ---');
  if (books.isEmpty) {
    print('Нет книг для демонстрации.');
    return;
  }

  print('Чтение через await for (задержка 300мс):');
  await for (final b in bookStream(books.take(3))) {
    print(' - ${b.title}');
  }

  print('\nЧтение через listen:');
  final completer = Completer<void>();
  bookStream(books.take(3)).listen(
    (b) => print(' - ${b.title}'),
    onError: (e) => print('Ошибка: $e'),
    onDone: () {
      print('Поток завершен (listen).');
      completer.complete();
    },
  );
  await completer.future;

  print('\nЦепочка where -> map -> take (первые 2 книги с годом > 2000):');
  final futureChain = bookStream(books)
      .where((b) => b.year > 2000)
      .map((b) => 'Книга: ${b.title} (${b.year})')
      .take(2)
      .toList();

  final results = await futureChain;
  for (final r in results) {
    print(r);
  }
}
