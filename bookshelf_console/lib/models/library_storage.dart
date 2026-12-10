import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'audio_book.dart';
import 'book.dart';
import 'ebook.dart';
import 'paper_book.dart';
import 'reading_status.dart';

class LibraryFormatException implements Exception {
  final String message;
  final int line;
  LibraryFormatException(this.message, this.line);

  @override
  String toString() => 'Ошибка в строке $line: $message';
}

class LibraryStorage {
  final String directory;
  const LibraryStorage(this.directory);

  String get _jsonPath => p.join(directory, 'library.json');
  String get _csvPath => p.join(directory, 'library.csv');

  Future<List<Book>> load() async {
    final file = File(_jsonPath);
    if (!await file.exists()) {
      return <Book>[];
    }
    try {
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw const FormatException('Ожидался массив книг в JSON');
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(_decodeBook)
          .toList();
    } on FormatException {
      final bak = File('$_jsonPath.bak');
      if (await bak.exists()) await bak.delete();
      await file.rename(bak.path);
      stderr.writeln('Повреждённый файл переименован в ${bak.path}');
      rethrow;
    }
  }

  Future<void> save(List<Book> books) async {
    await Directory(directory).create(recursive: true);
    final data = books.map((b) => b.toJson()).toList();
    final encoder = const JsonEncoder.withIndent('  ');
    final jsonStr = encoder.convert(data);

    final tmp = File('$_jsonPath.tmp');
    await tmp.writeAsString(jsonStr);
    await tmp.rename(_jsonPath);
  }

  Future<void> exportCsv(List<Book> books) async {
    await Directory(directory).create(recursive: true);
    final buf = StringBuffer();
    buf.writeln('title;author;year;pages;genres;status;rating');
    for (final b in books) {
      buf.writeln(
        [
          _csvEscape(b.title),
          _csvEscape(b.author),
          b.year.toString(),
          b.pages.toString(),
          _csvEscape(b.genres.join(',')),
          b.status.name,
          b.rating?.toString() ?? '',
        ].join(';'),
      );
    }
    await File(_csvPath).writeAsString(buf.toString());
  }

  Future<List<Book>> importCsv() async {
    final file = File(_csvPath);
    if (!await file.exists()) {
      throw PathNotFoundException(_csvPath, const OSError('CSV не найден', 2));
    }

    final lines = await file.readAsLines();
    final books = <Book>[];
    var skipped = 0;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (i == 0) continue;
      if (line.trim().isEmpty) continue;

      final fields = _splitCsv(line, i + 1);
      if (fields.length < 5) {
        skipped++;
        stderr.writeln('Строка ${i + 1} пропущена: неверное число полей');
        continue;
      }

      final year = int.tryParse(fields[2].trim()) ?? 0;
      final pages = int.tryParse(fields[3].trim()) ?? 0;
      final genres = fields[4]
          .split(',')
          .map((g) => g.trim())
          .where((g) => g.isNotEmpty)
          .toSet();
      final status = fields.length > 5 && fields[5].trim().isNotEmpty
          ? ReadingStatus.fromName(fields[5].trim())
          : ReadingStatus.planned;
      final rating = fields.length > 6 && fields[6].trim().isNotEmpty
          ? double.tryParse(fields[6].trim())
          : null;

      books.add(
        Book(
          title: fields[0],
          author: fields[1],
          year: year,
          pages: pages,
          genres: genres,
          status: status,
          rating: rating,
        ),
      );
    }

    if (skipped > 0) {
      print('Пропущено некорректных строк: $skipped');
    }
    return books;
  }

  Future<bool> backup() async {
    final src = File(_jsonPath);
    if (!await src.exists()) return false;
    await Directory(directory).create(recursive: true);

    final stamp = DateTime.now()
        .toIso8601String()
        .split('.')
        .first
        .replaceAll(':', '-');
    final dst = File(p.join(directory, 'library-$stamp.json.bak'));
    await src.copy(dst.path);
    return true;
  }

  Book _decodeBook(Map<String, dynamic> j) {
    switch (j['type']) {
      case 'EBook':
        return EBook.fromJson(j);
      case 'PaperBook':
        return PaperBook.fromJson(j);
      case 'AudioBook':
        return AudioBook.fromJson(j);
      default:
        return Book.fromJson(j);
    }
  }

  String _csvEscape(String s) =>
      s.contains(';') || s.contains('"') || s.contains('\n')
      ? '"${s.replaceAll('"', '""')}"'
      : s;

  List<String> _splitCsv(String line, int lineNumber) {
    final fields = <String>[];
    final sb = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          sb.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == ';' && !inQuotes) {
        fields.add(sb.toString());
        sb.clear();
      } else {
        sb.write(ch);
      }
    }
    if (inQuotes) {
      throw LibraryFormatException('Незакрытая кавычка в поле', lineNumber);
    }
    fields.add(sb.toString());
    return fields;
  }
}
