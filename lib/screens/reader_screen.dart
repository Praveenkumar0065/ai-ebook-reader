import 'package:flutter/material.dart';

import '../models/book.dart';
import '../services/ai_study_service.dart';
import '../services/library_store.dart';

class ReaderScreen extends StatefulWidget {
  final Book book;
  const ReaderScreen({super.key, required this.book});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final _store = LibraryStore();
  final _ai = AiStudyService();
  final _questionController = TextEditingController();

  late int _chapterIdx;
  double _fontSize = 16.0;
  String? _aiOutput;
  bool _aiBusy = false;

  @override
  void initState() {
    super.initState();
    _chapterIdx = widget.book.currentChapterIndex.clamp(0, widget.book.chapters.length - 1);
  }

  Chapter get _chapter => widget.book.chapters[_chapterIdx];

  Future<void> _saveProgress(int newIndex) async {
    setState(() {
      _chapterIdx = newIndex;
      _aiOutput = null;
    });
    final books = await _store.loadBooks();
    final updated = books
        .map((b) => b.id == widget.book.id ? b.copyWith(currentChapterIndex: newIndex) : b)
        .toList();
    await _store.saveBooks(updated);
  }

  Future<void> _runAiTask(String taskType, {String? question}) async {
    setState(() => _aiBusy = true);
    try {
      final AiStudyResult res;
      if (taskType == 'key_points') {
        res = await _ai.extractKeyPoints(_chapter.title, _chapter.content);
      } else if (taskType == 'study_notes') {
        res = await _ai.generateStudyNotes(_chapter.title, _chapter.content);
      } else if (taskType == 'qa') {
        res = await _ai.askQuestion(_chapter.title, _chapter.content, question ?? '');
      } else {
        res = await _ai.summarizeChapter(_chapter.title, _chapter.content);
      }

      final notes = await _store.loadNotes();
      notes.insert(
        0,
        StudyNote(
          id: 'note-${DateTime.now().millisecondsSinceEpoch}',
          bookId: widget.book.id,
          chapterIndex: _chapterIdx,
          noteType: taskType,
          content: res.text,
          createdAt: DateTime.now(),
        ),
      );
      await _store.saveNotes(notes);

      if (!mounted) return;
      setState(() => _aiOutput = res.text);
    } finally {
      if (mounted) setState(() => _aiBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_decrease),
            onPressed: () => setState(() => _fontSize = (_fontSize - 2).clamp(12.0, 26.0)),
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            onPressed: () => setState(() => _fontSize = (_fontSize + 2).clamp(12.0, 26.0)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: _chapterIdx,
                    items: widget.book.chapters
                        .map((c) => DropdownMenuItem(value: c.index, child: Text(c.title)))
                        .toList(),
                    onChanged: (idx) {
                      if (idx != null) _saveProgress(idx);
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _chapter.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _chapter.content,
                    style: TextStyle(fontSize: _fontSize, height: 1.6),
                  ),
                  const Divider(height: 32),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonal(
                        onPressed: _aiBusy ? null : () => _runAiTask('summary'),
                        child: const Text('Summarize'),
                      ),
                      FilledButton.tonal(
                        onPressed: _aiBusy ? null : () => _runAiTask('key_points'),
                        child: const Text('Key Points'),
                      ),
                      FilledButton.tonal(
                        onPressed: _aiBusy ? null : () => _runAiTask('study_notes'),
                        child: const Text('Study Notes'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _questionController,
                          decoration: const InputDecoration(
                            hintText: 'Ask a question about this chapter...',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _aiBusy
                            ? null
                            : () {
                                final q = _questionController.text.trim();
                                if (q.isNotEmpty) _runAiTask('qa', question: q);
                              },
                        child: const Text('Ask'),
                      ),
                    ],
                  ),
                  if (_aiBusy)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  if (_aiOutput != null) ...[
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(_aiOutput!),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
