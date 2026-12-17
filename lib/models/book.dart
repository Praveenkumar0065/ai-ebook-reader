class Chapter {
  final int index;
  final String title;
  final String content;

  const Chapter({
    required this.index,
    required this.title,
    required this.content,
  });

  Map<String, dynamic> toJson() => {
        'index': index,
        'title': title,
        'content': content,
      };

  factory Chapter.fromJson(Map<String, dynamic> json) => Chapter(
        index: json['index'] as int,
        title: json['title'] as String,
        content: json['content'] as String,
      );
}

class StudyNote {
  final String id;
  final String bookId;
  final int chapterIndex;
  final String noteType; // 'summary' | 'key_points' | 'study_notes' | 'qa'
  final String content;
  final DateTime createdAt;

  const StudyNote({
    required this.id,
    required this.bookId,
    required this.chapterIndex,
    required this.noteType,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookId': bookId,
        'chapterIndex': chapterIndex,
        'noteType': noteType,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
      };

  factory StudyNote.fromJson(Map<String, dynamic> json) => StudyNote(
        id: json['id'] as String,
        bookId: json['bookId'] as String,
        chapterIndex: json['chapterIndex'] as int,
        noteType: json['noteType'] as String,
        content: json['content'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class Book {
  final String id;
  final String title;
  final String author;
  final String shelf;
  final List<Chapter> chapters;
  final int currentChapterIndex;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.shelf = 'General',
    required this.chapters,
    this.currentChapterIndex = 0,
  });

  Book copyWith({
    String? shelf,
    int? currentChapterIndex,
  }) =>
      Book(
        id: id,
        title: title,
        author: author,
        shelf: shelf ?? this.shelf,
        chapters: chapters,
        currentChapterIndex: currentChapterIndex ?? this.currentChapterIndex,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'shelf': shelf,
        'currentChapterIndex': currentChapterIndex,
        'chapters': chapters.map((c) => c.toJson()).toList(),
      };

  factory Book.fromJson(Map<String, dynamic> json) => Book(
        id: json['id'] as String,
        title: json['title'] as String,
        author: json['author'] as String,
        shelf: (json['shelf'] as String?) ?? 'General',
        currentChapterIndex: (json['currentChapterIndex'] as int?) ?? 0,
        chapters: (json['chapters'] as List<dynamic>)
            .map((e) => Chapter.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
