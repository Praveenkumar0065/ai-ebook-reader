import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/book.dart';
import '../services/ebook_parser.dart';
import '../services/library_store.dart';
import 'reader_screen.dart';
import 'study_notes_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _store = LibraryStore();
  List<Book> _books = [];
  List<StudyNote> _notes = [];
  String _selectedShelf = 'All';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final books = await _store.loadBooks();
    final notes = await _store.loadNotes();
    if (!mounted) return;
    setState(() {
      _books = books;
      _notes = notes;
      _loading = false;
    });
  }

  Future<void> _importBook() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt', 'md', 'epub'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    final bytes = file.bytes;
    if (bytes == null) return;

    final id = 'book-${DateTime.now().millisecondsSinceEpoch}';
    final title = file.name.replaceAll(RegExp(r'\.(txt|md|epub)$', caseSensitive: false), '');

    final Book imported = file.extension?.toLowerCase() == 'epub'
        ? EbookParser.parseEpubBytes(id: id, fallbackTitle: title, bytes: Uint8List.fromList(bytes))
        : EbookParser.parseText(id: id, title: title, rawText: utf8.decode(bytes, allowMalformed: true));

    final updated = [..._books, imported];
    await _store.saveBooks(updated);
    if (!mounted) return;
    setState(() => _books = updated);
  }

  Future<void> _updateShelf(Book book, String newShelf) async {
    final updated = _books.map((b) => b.id == book.id ? b.copyWith(shelf: newShelf) : b).toList();
    await _store.saveBooks(updated);
    if (!mounted) return;
    setState(() => _books = updated);
  }

  @override
  Widget build(BuildContext context) {
    final shelves = {'All', ..._books.map((b) => b.shelf)}.toList();
    final visibleBooks =
        _selectedShelf == 'All' ? _books : _books.where((b) => b.shelf == _selectedShelf).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Ebook Library'),
        actions: [
          IconButton(
            tooltip: 'Saved Study Notes',
            icon: const Icon(Icons.note_alt_outlined),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => StudyNotesScreen(notes: _notes, books: _books)),
              );
              _loadData();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _importBook,
        icon: const Icon(Icons.upload_file),
        label: const Text('Import Ebook'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: shelves
                        .map((s) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(s),
                                selected: _selectedShelf == s,
                                onSelected: (_) => setState(() => _selectedShelf = s),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: visibleBooks.length,
                    itemBuilder: (context, idx) {
                      final book = visibleBooks[idx];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.menu_book_rounded, size: 32),
                          title: Text(book.title),
                          subtitle: Text(
                            '${book.author} • ${book.chapters.length} chapters • Shelf: ${book.shelf}',
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (shelf) => _updateShelf(book, shelf),
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'General', child: Text('Move to General')),
                              PopupMenuItem(value: 'AI & ML', child: Text('Move to AI & ML')),
                              PopupMenuItem(value: 'Favorites', child: Text('Move to Favorites')),
                            ],
                          ),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ReaderScreen(book: book)),
                            );
                            _loadData();
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
