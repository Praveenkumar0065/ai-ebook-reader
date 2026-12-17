# AI-Powered Ebook Reader & Summarizer

A cross-platform **Flutter / Dart** ebook reader and AI study companion supporting `.txt`, `.md`, and `.epub` imports, shelf organization, chapter summaries, key point extraction, grounded chapter Q&A, and saved study notes.

## Features
- **Ebook Import & Parsing (`lib/services/ebook_parser.dart`)**: Imports `.txt`, `.md`, and `.epub` files and splits them into navigable chapters.
- **Library & Shelf Organization (`lib/screens/library_screen.dart`, `lib/services/library_store.dart`)**: Organizes books into shelves (`General`, `AI & ML`, `Favorites`) and persists reading progress locally via `shared_preferences`.
- **Interactive Chapter Reader (`lib/screens/reader_screen.dart`)**: Adjustable font size, chapter selector, and integrated AI study actions.
- **AI Study Service (`lib/services/ai_study_service.dart`)**: Supports OpenAI (`OPENAI_API_KEY`) and Gemini (`GEMINI_API_KEY`) via `--dart-define`, with a deterministic offline extractive fallback when no API key is configured.

## Setup & Running Locally
```bash
flutter pub get
flutter test
flutter run --dart-define=OPENAI_API_KEY=your_key_here
```

## Known Limitations
- **SDK Requirement**: Requires the Flutter & Dart SDK (`>=3.3.0`) installed locally to compile and run `flutter test` / `flutter run`. (In environments without the Flutter SDK installed, tests cannot be executed locally.)
- **Offline AI Mode**: Without `OPENAI_API_KEY` or `GEMINI_API_KEY`, the app uses an extractive sentence-matching fallback instead of a generative LLM.
