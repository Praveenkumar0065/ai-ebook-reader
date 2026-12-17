import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../models/book.dart';

class EbookParser {
  /// Parse plain-text or Markdown into chapters using headings or fixed-size chunks.
  static Book parseText({
    required String id,
    required String title,
    String author = 'Unknown Author',
    String shelf = 'General',
    required String rawText,
  }) {
    final lines = rawText.replaceAll('\r\n', '\n').split('\n');
    final chapters = <Chapter>[];
    String currentTitle = 'Chapter 1';
    final buffer = StringBuffer();

    final headingPattern = RegExp(r'^(#{1,3}\s+.+|Chapter\s+\d+.*)$', caseSensitive: false);

    for (final line in lines) {
      if (headingPattern.hasMatch(line.trim()) && buffer.isNotEmpty) {
        chapters.add(Chapter(
          index: chapters.length,
          title: currentTitle,
          content: buffer.toString().trim(),
        ));
        buffer.clear();
        currentTitle = line.trim().replaceFirst(RegExp(r'^#{1,3}\s+'), '');
      } else if (headingPattern.hasMatch(line.trim()) && buffer.isEmpty) {
        currentTitle = line.trim().replaceFirst(RegExp(r'^#{1,3}\s+'), '');
      } else {
        buffer.writeln(line);
      }
    }

    if (buffer.isNotEmpty) {
      chapters.add(Chapter(
        index: chapters.length,
        title: currentTitle,
        content: buffer.toString().trim(),
      ));
    }

    if (chapters.isEmpty) {
      chapters.add(const Chapter(index: 0, title: 'Chapter 1', content: ''));
    }

    return Book(id: id, title: title, author: author, shelf: shelf, chapters: chapters);
  }

  /// Extract readable chapters from an EPUB archive (.epub bytes).
  static Book parseEpubBytes({
    required String id,
    required String fallbackTitle,
    required Uint8List bytes,
    String shelf = 'General',
  }) {
    final archive = ZipDecoder().decodeBytes(bytes);
    final chapters = <Chapter>[];
    final htmlTagRegex = RegExp(r'<[^>]*>');

    for (final file in archive) {
      if (!file.isFile) continue;
      final lower = file.name.toLowerCase();
      if (lower.endsWith('.xhtml') || lower.endsWith('.html') || lower.endsWith('.htm')) {
        final rawXml = utf8.decode(file.content as List<int>, allowMalformed: true);
        String title = 'Section ${chapters.length + 1}';
        String plainText;
        try {
          final doc = XmlDocument.parse(rawXml);
          final h1 = doc.findAllElements('h1').firstOrNull ?? doc.findAllElements('title').firstOrNull;
          if (h1 != null && h1.innerText.trim().isNotEmpty) {
            title = h1.innerText.trim();
          }
          plainText = doc.rootElement.innerText.replaceAll(RegExp(r'\s+\n'), '\n').trim();
        } catch (_) {
          plainText = rawXml.replaceAll(htmlTagRegex, ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
        }

        if (plainText.isNotEmpty) {
          chapters.add(Chapter(index: chapters.length, title: title, content: plainText));
        }
      }
    }

    return Book(
      id: id,
      title: fallbackTitle,
      author: 'EPUB Import',
      shelf: shelf,
      chapters: chapters.isNotEmpty
          ? chapters
          : [const Chapter(index: 0, title: 'Empty EPUB', content: 'No readable XHTML chapters found.')],
    );
  }
}
