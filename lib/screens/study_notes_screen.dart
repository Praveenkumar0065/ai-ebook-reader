import 'package:flutter/material.dart';

import '../models/book.dart';

class StudyNotesScreen extends StatelessWidget {
  final List<StudyNote> notes;
  final List<Book> books;

  const StudyNotesScreen({
    super.key,
    required this.notes,
    required this.books,
  });

  String _bookTitle(String bookId) {
    for (final b in books) {
      if (b.id == bookId) return b.title;
    }
    return 'Book';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Study Notes')),
      body: notes.isEmpty
          ? const Center(child: Text('No saved AI summaries or study notes yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notes.length,
              itemBuilder: (context, idx) {
                final n = notes[idx];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_bookTitle(n.bookId)} • Ch ${n.chapterIndex + 1} • ${n.noteType.toUpperCase()}',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(n.content),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
