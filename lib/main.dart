import 'package:flutter/material.dart';

import 'screens/library_screen.dart';

void main() {
  runApp(const AiEbookReaderApp());
}

class AiEbookReaderApp extends StatelessWidget {
  const AiEbookReaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Ebook Reader & Summarizer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const LibraryScreen(),
    );
  }
}
