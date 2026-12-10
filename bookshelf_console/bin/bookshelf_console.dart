import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:path/path.dart' as p;

import 'package:bookshelf_console/models/audio_book.dart';
import 'package:bookshelf_console/models/book.dart';
import 'package:bookshelf_console/models/ebook.dart';
import 'package:bookshelf_console/models/library.dart';
import 'package:bookshelf_console/models/library_storage.dart';
import 'package:bookshelf_console/models/paper_book.dart';
import 'package:bookshelf_console/models/reading_status.dart';
import 'package:bookshelf_console/services/open_library_service.dart';
import 'package:bookshelf_console/utils/async_demos.dart';


final Library<Book> library = Library<Book>();

LibraryStorage storage = const LibraryStorage('data');

LibraryEvents events = LibraryEvents();

void seedSampleBooks() {
  library
    ..add(
      PaperBook(
        title: 'Основы Dart',
        author: 'С. А. Чернышев',
        year: 2024,
        pages: 521,
        genres: {'учебник'},
        status: ReadingStatus.finished,
        shelf: 1,
      ),
    )
    ..add(
      EBook(
        title: 'Flutter на практике',
        author: 'Ф. Заметти',
        year: 2020,
        pages: 328,
        genres: {'учебник'},
        status: ReadingStatus.planned,
        format: 'PDF',
        sizeMb: 15.5,
      ),
    )
    ..add(
      PaperBook(
        title: 'Мастер и Маргарита',
        author: 'М. А. Булгаков',
        year: 1967,
        pages: 480,
        genres: {'роман'},
        status: ReadingStatus.finished,
        shelf: 2,
      ),
    )
    ..add(
      Book(
        title: '1984',
        author: 'Дж. Оруэлл',
        year: 1949,
        pages: 320,
        genres: {'фантастика'},
        status: ReadingStatus.finished,
      ),
    )
    ..add(
      Book(
        title: 'Преступление и наказание',
        author: 'Ф. М. Достоевский',
        year: 1866,
        pages: 671,
        genres: {'роман'},
        status: ReadingStatus.planned,
      ),
    )
    ..add(
      Book(
        title: 'Дюна',
        author: 'Ф. Герберт',
        year: 1965,
        pages: 512,
        genres: {'фантастика'},
        status: ReadingStatus.reading,
      ),
    )
    ..add(
      AudioBook(
        title: 'Краткая история времени',
        author: 'С. Хокинг',
        year: 1988,
        pages: 256,
        genres: {'научпоп'},
        status: ReadingStatus.finished,
        duration: Duration(hours: 6, minutes: 30),
        narrator: 'И. Иванов',
      ),
    )
    ..add(
      Book(
        title: 'Убийство в «Восточном экспрессе»',
        author: 'А. Кристи',
        year: 1934,
        pages: 288,
        genres: {'детектив'},
        status: ReadingStatus.finished,
      ),
    )
    ..add(
      Book(
        title: 'Гарри Поттер и философский камень',
        author: 'Дж. Роулинг',
        year: 1997,
        pages: 410,
        genres: {'фантастика'},
        status: ReadingStatus.finished,
      ),
    )
    ..add(
      Book(
        title: 'Код да Винчи',
        author: 'Д. Браун',
        year: 2003,
        pages: 542,
        genres: {'детектив'},
        status: ReadingStatus.abandoned,
      ),
    );
}

String? tryReadLine() => stdin.readLineSync(encoding: utf8)?.trim();

int? askInt(String prompt, {int min = 0, int? max}) {
  while (true) {
    stdout.write('$prompt: ');
    final line = tryReadLine();
    if (line == null) return null;
    final value = int.tryParse(line);
    if (value == null || value < min || (max != null && value > max)) {
      print(
        'Некорректное значение. Ожидается целое число'
        '${max == null ? ' не меньше $min' : ' от $min до $max'}.',
      );
      continue;
    }
    return value;
  }
}

void printAll(List<Book> books, {String emptyMessage = 'Ничего не найдено.'}) {
  if (books.isEmpty) {
    print(emptyMessage);
    return;
  }
  print('-' * 78);
  for (int i = 0; i < books.length; i++) {
    final Book b = books[i];
    final String mark = b.status.isDone ? '[x]' : '[ ]';
    final String num = (i + 1).toString().padLeft(2);
    print('$num. $mark ${b.describe()}');
    if (b.coverUrl != null && b.coverUrl!.isNotEmpty) {
      print('    Обложка: ${b.coverUrl}');
    }
  }
  print('-' * 78);
}

void printStatistics(Library<Book> lib) {
  final books = lib.items;
  if (books.isEmpty) {
    print('Каталог пуст.');
    return;
  }
  final int total = books.length;
  final int readCount = books.where((Book b) => b.status.isDone).length;
  final int totalPages = books.fold<int>(0, (int s, Book b) => s + b.pages);
  final double avgPages = totalPages / total;
  final Book oldest = books.reduce(
    (Book a, Book b) => a.year <= b.year ? a : b,
  );
  final Book newest = books.reduce(
    (Book a, Book b) => a.year >= b.year ? a : b,
  );
  final Book thickest = books.reduce(
    (Book a, Book b) => a.pages >= b.pages ? a : b,
  );

  final Map<String, int> byGenre = lib.countByGenre();
  final double readPercent = readCount / total * 100;

  print('=' * 50);
  print('СТАТИСТИКА КАТАЛОГА');
  print('=' * 50);
  print('Всего книг:              $total');
  print('Прочитано:               $readCount');
  print('Суммарно страниц:        $totalPages');
  print('Среднее страниц:         ${avgPages.toStringAsFixed(1)}');
  print('Самая старая:            «${oldest.title}» (${oldest.year})');
  print('Самая новая:             «${newest.title}» (${newest.year})');
  print(
    'Самая объёмная:          «${thickest.title}» (${thickest.pages} стр.)',
  );
  print('Книг по жанрам:          $byGenre');
  print('Доля прочитанного:       ${readPercent.toStringAsFixed(1)}%');
  print('=' * 50);
}

void addBook() {
  stdout.write('Название: ');
  final String? title = tryReadLine();
  if (title == null || title.isEmpty) {
    print('Название не может быть пустым. Отменено.');
    return;
  }

  stdout.write('Автор: ');
  final String? author = tryReadLine();
  if (author == null) {
    print('Ввод прерван. Добавление отменено.');
    return;
  }

  final int? year = askInt('Год издания', min: 0, max: 2100);
  if (year == null) {
    print('Ввод прерван. Добавление отменено.');
    return;
  }

  final int? pages = askInt('Количество страниц', min: 1);
  if (pages == null) {
    print('Ввод прерван. Добавление отменено.');
    return;
  }

  stdout.write('Жанры (через запятую): ');
  final String? genresLine = tryReadLine();
  if (genresLine == null) {
    print('Ввод прерван. Добавление отменено.');
    return;
  }
  final Set<String> genres = genresLine
      .split(',')
      .map((g) => g.trim())
      .where((g) => g.isNotEmpty)
      .toSet();

  stdout.write('Статус (planned / reading / finished / abandoned): ');
  final String? statusLine = tryReadLine();
  if (statusLine == null) {
    print('Ввод прерван. Добавление отменено.');
    return;
  }
  final ReadingStatus status = ReadingStatus.fromName(statusLine);

  library.add(
    Book(
      title: title,
      author: author,
      year: year,
      pages: pages,
      genres: genres,
      status: status,
    ),
  );
  events.notify('Добавлена книга: $title');
  print('Книга «$title» успешно добавлена.');
}

void removeBook() {
  if (library.count == 0) {
    print('Каталог пуст.');
    return;
  }
  final items = library.items.toList();
  printAll(items);

  final int? choice = askInt(
    'Номер книги для удаления',
    min: 1,
    max: library.count,
  );
  if (choice == null) {
    print('Ввод прерван. Отменено.');
    return;
  }
  final Book b = items[choice - 1];

  stdout.write('Удалить книгу «${b.title}»? (да/нет): ');
  final String? confirmRaw = tryReadLine();
  if (confirmRaw == null) {
    print('Ввод прерван. Отменено.');
    return;
  }
  final String confirm = confirmRaw.toLowerCase();
  if (confirm == 'да' || confirm == '+') {
    library.remove(b);
    events.notify('Удалена книга: ${b.title}');
    print('Книга удалена.');
  } else {
    print('Отменено.');
  }
}

typedef BookPredicate = bool Function(Book book);
List<Book> filter(List<Book> books, BookPredicate test) =>
    books.where(test).toList();

Function makeCounter() {
  int count = 0;
  return () {
    count++;
    return count;
  };
}

void demoHigherOrder() {
  final books = library.items.toList();
  print('\n 1. Толстые книги (страниц > 400) ');
  printAll(filter(books, (Book b) => b.pages > 400), emptyMessage: 'Нет.');

  print('\n 2. Книги нового века (год >= 2000) ');
  printAll(filter(books, (Book b) => b.year >= 2000), emptyMessage: 'Нет.');

  print('\n 3. Непрочитанные книги выбранного жанра ---');
  stdout.write('Введите жанр: ');
  final String? genreInput = tryReadLine();
  if (genreInput == null) {
    print('Ввод прерван.');
    return;
  }
  final String genre = genreInput.toLowerCase();
  printAll(
    filter(
      books,
      (Book b) =>
          b.genres.map((g) => g.toLowerCase()).contains(genre) &&
          !b.status.isDone,
    ),
    emptyMessage: 'Нет.',
  );
}

void demoInterfacesAndMixins() {
  print('\n 1. Интерфейс Searchable ');
  printAll(library.search('Дарт').toList(), emptyMessage: 'Совпадений нет.');

  print('\n 2. Интерфейс Exportable ');
  final ebooks = library.items.whereType<EBook>();
  if (ebooks.isNotEmpty) print(ebooks.first.toJson());

  print('\n 3. Миксины на бумажной книге ');
  final papers = library.items.whereType<PaperBook>();
  if (papers.isNotEmpty) {
    final paper = papers.first;
    paper.borrow(14);
    paper.log('Статус на руках: ${paper.isBorrowed}');
    paper.giveBack();
    paper.log('Статус на руках: ${paper.isBorrowed}');

    print('\n 4. Миксин Rateable ');
    paper.vote(4.5);
    paper.vote(5.0);
    paper.vote(3.5);
    print('Средняя оценка: ${paper.averageRating.toStringAsFixed(1)}');
  }
}

void demoSpecialMethods() {
  print('\n 1. Демонстрация ==, hashCode и Set ');
  final b1 = Book(title: 'Дюна', author: 'Ф. Герберт', year: 1965);
  final b2 = Book(title: 'Дюна', author: 'Ф. Герберт', year: 1965);
  print('b1 == b2: ${b1 == b2}');
  final set = <Book>{b1, b2};
  print('Размер Set (должен быть 1): ${set.length}');

  print('\n 2. Демонстрация Comparable и sort() ');
  final books = library.items.toList();
  books.sort();
  print('Отсортировано по названию:');
  for (final b in books) {
    print(' - ${b.title}');
  }

  print('\n 3. Демонстрация copyWith ');
  final original = Book(title: 'Оригинал', author: 'Автор', year: 2000);
  final copy = original.copyWith(title: 'Копия', year: 2024);
  print('Оригинал: $original');
  print('Копия:    $copy');

  print('\n 4. Демонстрация findByTitle ');
  final found = library.findByTitle('1984');
  print('Найдено: ${found?.describe() ?? "не найдено"}');
}

void demoPath() {
  final base = p.join('data', 'library.json');
  print('\n 1. p.join      -> $base');
  print(' 2. p.basename  -> ${p.basename(base)}');
  print(' 3. p.extension -> ${p.extension(base)}');
  print(' 4. p.dirname   -> ${p.dirname(base)}');
  print(' 5. p.absolute  -> ${p.absolute(base)}');
}

Future<void> searchOpenLibrary() async {
  stdout.write('Поисковый запрос (Open Library): ');
  final query = tryReadLine();
  if (query == null || query.isEmpty) return;

  final service = OpenLibraryService();
  Timer? spinner;

  stdout.write('Идет поиск');
  spinner = Timer.periodic(const Duration(milliseconds: 500), (t) {
    stdout.write('.');
  });

  try {
    final found = await service.search(query);
    spinner.cancel();
    stdout.write('\n');

    if (found.isEmpty) {
      print('Ничего не найдено.');
      return;
    }

    printAll(found);

    final choice = askInt(
      'Номер книги для добавления в каталог (0 - отмена)',
      min: 0,
      max: found.length,
    );

    if (choice != null && choice > 0) {
      final selectedBook = found[choice - 1];
      library.add(selectedBook);
      await storage.save(library.items.toList());
      events.notify('Добавлена книга из сети: ${selectedBook.title}');
      print('Книга успешно добавлена и сохранена!');
    } else {
      print('Отменено.');
    }
  } on SocketException {
    spinner.cancel();
    stdout.write('\n');
    print('Нет соединения с сетью. Работаем с локальным каталогом.');
  } on TimeoutException {
    spinner.cancel();
    stdout.write('\n');
    print('Сервис не ответил за 10 секунд. Повторите попытку позже.');
  } on FormatException {
    spinner.cancel();
    stdout.write('\n');
    print('Сервис вернул данные в неожиданном формате.');
  } on HttpException catch (e) {
    spinner.cancel();
    stdout.write('\n');
    print('Ошибка сервиса: ${e.message}');
  } catch (e) {
    spinner.cancel();
    stdout.write('\n');
    print('Неизвестная ошибка: $e');
  } finally {
    service.dispose();
  }
}

void printMenu() {
  print('');
  print('=== BookShelf ===');
  print('1 - Показать весь каталог');
  print('2 - Поиск по автору');
  print('3 - Поиск по названию');
  print('4 - Фильтр по жанру');
  print('5 - Фильтр по признаку «прочитана»');
  print('6 - Сортировка');
  print('7 - Статистика каталога');
  print('8 - Добавить книгу');
  print('9 - Удалить книгу по номеру');
  print('10 - Демонстрация функций высшего порядка');
  print('11 - Демонстрация интерфейсов и миксинов');
  print('12 - Демонстрация спец. методов (==, sort, copyWith)');
  print('13 - Экспорт в CSV');
  print('14 - Импорт из CSV');
  print('15 - Резервная копия');
  print('16 - Демонстрация пакета path');
  print('17 - Демо: Асинхронность');
  print('18 - Поиск в Open Library (Интернет)');
  print('0 - Выход');
  stdout.write('> ');
}

class _Args {
  final String directory;
  final bool exportCsv;
  final bool importCsv;
  final bool stats;
  final bool help;
  const _Args({
    required this.directory,
    required this.exportCsv,
    required this.importCsv,
    required this.stats,
    required this.help,
  });
}

_Args _parseArgs(List<String> args) {
  var dir = 'data';
  var export = false;
  var import = false;
  var stats = false;
  var help = false;

  for (final a in args) {
    switch (a) {
      case '--export-csv':
        export = true;
        break;
      case '--import-csv':
        import = true;
        break;
      case '--stats':
        stats = true;
        break;
      case '--help':
        help = true;
        break;
      default:
        if (!a.startsWith('--')) dir = a;
    }
  }
  return _Args(
    directory: dir,
    exportCsv: export,
    importCsv: import,
    stats: stats,
    help: help,
  );
}

void _printHelp() {
  print('''
BookShelf — консольный каталог книг.

Использование:
  dart run bookshelf_console.dart [<путь>] [флаги]

Аргументы:
  <путь>         каталог хранения данных (по умолчанию data)
  --export-csv   выгрузить каталог в CSV и завершить работу
  --import-csv   загрузить каталог из CSV
  --stats        вывести статистику и завершить работу
  --help         вывести эту справку и завершить работу
''');
}

Future<void> _loadCatalog() async {
  final jsonFile = File(p.join(storage.directory, 'library.json'));
  final fileExists = await jsonFile.exists();

  if (!fileExists) {
    print('Файл каталога не найден — добавляю демонстрационные данные.');
    seedSampleBooks();
    await storage.save(library.items.toList());
    return;
  }

  try {
    final loaded = await storage.load();
    for (final b in loaded) {
      library.add(b);
    }
    print('Загружено книг: ${library.count}');
  } on PathNotFoundException {
    print('Файл каталога не найден — создан новый пустой каталог.');
  } on FormatException catch (e) {
    print('Файл повреждён: ${e.message}');
    await storage.save(library.items.toList());
  } on FileSystemException catch (e) {
    print('Ошибка файловой системы: ${e.message} код(${e.osError?.errorCode})');
    rethrow;
  } finally {
    print('Загрузка завершена.');
  }
}

Future<void> exportCsvFromLibrary() async {
  await storage.exportCsv(library.items.toList());
  print('Экспорт в CSV выполнен: ${p.join(storage.directory, 'library.csv')}');
}

Future<void> importCsvIntoLibrary() async {
  try {
    final imported = await storage.importCsv();
    library.clear();
    for (final b in imported) {
      library.add(b);
    }
    await storage.save(library.items.toList());
    print('Импортировано книг: ${imported.length}');
  } on PathNotFoundException {
    print('CSV-файл не найден.');
  } on LibraryFormatException catch (e) {
    print('Ошибка формата: $e');
  }
}

Future<void> _runMenu() async {
  bool running = true;
  final Function counter = makeCounter();
  int executedCommands = 0;

  while (running) {
    printMenu();
    final String? choice = tryReadLine();
    if (choice == null) {
      print('\nВвод завершён.');
      break;
    }

    switch (choice) {
      case '1':
        printAll(library.items.toList());
        break;
      case '2':
        stdout.write('Автор: ');
        final input = tryReadLine();
        if (input == null) {
          running = false;
          break;
        }
        printAll(
          library
              .where(
                (b) => b.author.toLowerCase().contains(input.toLowerCase()),
              )
              .toList(),
          emptyMessage: 'Не найдено.',
        );
        break;
      case '3':
        stdout.write('Название: ');
        final input = tryReadLine();
        if (input == null) {
          running = false;
          break;
        }
        printAll(
          library
              .where((b) => b.title.toLowerCase().contains(input.toLowerCase()))
              .toList(),
          emptyMessage: 'Не найдено.',
        );
        break;
      case '4':
        stdout.write('Жанр: ');
        final input = tryReadLine();
        if (input == null) {
          running = false;
          break;
        }
        printAll(
          library
              .where(
                (b) => b.genres.any(
                  (g) => g.toLowerCase().contains(input.toLowerCase()),
                ),
              )
              .toList(),
          emptyMessage: 'Не найдено.',
        );
        break;
      case '5':
        stdout.write('Показать прочитанные? (да/нет): ');
        final input = tryReadLine();
        if (input == null) {
          running = false;
          break;
        }
        final bool isRead = input.toLowerCase() == 'да';
        printAll(library.where((b) => b.status.isDone == isRead).toList());
        break;
      case '6':
        stdout.write('Поле (title/author/year/pages): ');
        final field = tryReadLine();
        if (field == null) {
          running = false;
          break;
        }
        const Set<String> valid = {'title', 'author', 'year', 'pages'};
        if (!valid.contains(field)) {
          print('Неверное поле.');
          break;
        }
        stdout.write('По убыванию? (да/нет): ');
        final descInput = tryReadLine();
        if (descInput == null) {
          running = false;
          break;
        }
        final bool desc = descInput.toLowerCase() == 'да';
        final listToSort = library.items.toList();
        listToSort.sort((Book a, Book b) {
          int cmp;
          switch (field) {
            case 'title':
              cmp = a.title.compareTo(b.title);
              break;
            case 'author':
              cmp = a.author.compareTo(b.author);
              break;
            case 'year':
              cmp = a.year.compareTo(b.year);
              break;
            case 'pages':
              cmp = a.pages.compareTo(b.pages);
              break;
            default:
              cmp = 0;
          }
          return desc ? -cmp : cmp;
        });
        printAll(listToSort);
        break;
      case '7':
        {
          printStatistics(library);
          break;
        }
      case '8':
        addBook();
        await storage.save(library.items.toList());
        break;
      case '9':
        removeBook();
        await storage.save(library.items.toList());
        break;
      case '10':
        {
          demoHigherOrder();
          break;
        }
      case '11':
        {
          demoInterfacesAndMixins();
          break;
        }
      case '12':
        demoSpecialMethods();
        break;
      case '13':
        await exportCsvFromLibrary();
        break;
      case '14':
        await importCsvIntoLibrary();
        break;
      case '15':
        final ok = await storage.backup();
        print(ok ? 'Резервная копия создана.' : 'Нет файла для копирования.');
        break;
      case '16':
        demoPath();
        break;
      case '17':
        demoTask1();
        await demoTask2();
        await demoTask3(library.items.toList());
        break;
      case '18':
        await searchOpenLibrary();
        break;
      case '0':
        {
          running = false;
          continue;
        }
      default:
        {
          print('Неизвестная команда.');
          continue;
        }
    }
    executedCommands = counter() as int;
  }

  await storage.save(library.items.toList());
  print('Работа завершена. Выполнено команд за сессию: $executedCommands');
  print('Сохранено записей в каталоге: ${library.count}');
}

Future<void> main(List<String> args) async {
  stdout.encoding = utf8;
  stderr.encoding = utf8;

  final parsed = _parseArgs(args);
  storage = LibraryStorage(parsed.directory);

  if (parsed.help) {
    _printHelp();
    return;
  }

  final sub = events.stream.listen((event) {});

  await _loadCatalog();

  if (parsed.exportCsv) {
    await exportCsvFromLibrary();
    return;
  }
  if (parsed.importCsv) {
    await importCsvIntoLibrary();
    return;
  }
  if (parsed.stats) {
    printStatistics(library);
    return;
  }

  await _runMenu();
  await sub.cancel();
  events.dispose();
}
