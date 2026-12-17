import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/book.dart';

class LibraryStore {
  static const _booksKey = 'ai_ebook_reader_books_v1';
  static const _notesKey = 'ai_ebook_reader_notes_v1';

  Future<List<Book>> loadBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_booksKey);
    if (raw == null) {
      final seeded = [_sampleBook()];
      await saveBooks(seeded);
      return seeded;
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Book.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveBooks(List<Book> books) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_booksKey, jsonEncode(books.map((b) => b.toJson()).toList()));
  }

  Future<List<StudyNote>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_notesKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => StudyNote.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveNotes(List<StudyNote> notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notesKey, jsonEncode(notes.map((n) => n.toJson()).toList()));
  }

  Book _sampleBook() => const Book(
        id: 'sample-ml-foundations',
        title: 'Foundations of Deep Learning',
        author: 'BrainTrain Press',
        shelf: 'AI & ML',
        chapters: [
          Chapter(
            index: 0,
            title: 'Chapter 1: Tensors and Automatic Differentiation',
            content:
                'Modern deep learning frameworks represent data and parameters as multi-dimensional arrays called tensors. '
                'Automatic differentiation (autograd) records operations in a dynamic or static computational graph so gradients '
                'can be computed efficiently via reverse-mode backpropagation. Choosing appropriate tensor layouts and minimizing '
                'host-to-device memory transfers are critical for high-throughput GPU training.',
          ),
          Chapter(
            index: 1,
            title: 'Chapter 2: Optimization and Generalization',
            content:
                'Stochastic Gradient Descent (SGD) and adaptive optimizers such as AdamW update model weights using mini-batch '
                'gradient estimates. Regularization techniques including weight decay, dropout, and early stopping prevent '
                'overfitting on finite datasets while preserving generalization on unseen test distributions.',
          ),
        ],
      );
}
