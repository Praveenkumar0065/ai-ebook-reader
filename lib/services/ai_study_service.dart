import 'dart:convert';

import 'package:http/http.dart' as http;

class AiStudyResult {
  final String text;
  final bool usedRemoteLlm;
  final String provider;

  const AiStudyResult({
    required this.text,
    required this.usedRemoteLlm,
    required this.provider,
  });
}

class AiStudyService {
  final http.Client _client;
  final String openAiKey;
  final String geminiKey;

  AiStudyService({
    http.Client? client,
    String? openAiKey,
    String? geminiKey,
  })  : _client = client ?? http.Client(),
        openAiKey = openAiKey ?? const String.fromEnvironment('OPENAI_API_KEY'),
        geminiKey = geminiKey ?? const String.fromEnvironment('GEMINI_API_KEY');

  Future<AiStudyResult> summarizeChapter(String chapterTitle, String content) =>
      _runPrompt(
        taskType: 'summary',
        prompt: 'Summarize the chapter "$chapterTitle" in 3-5 clear sentences:\n\n$content',
        content: content,
      );

  Future<AiStudyResult> extractKeyPoints(String chapterTitle, String content) =>
      _runPrompt(
        taskType: 'key_points',
        prompt: 'Extract 5 concise bullet-point key takeaways from "$chapterTitle":\n\n$content',
        content: content,
      );

  Future<AiStudyResult> generateStudyNotes(String chapterTitle, String content) =>
      _runPrompt(
        taskType: 'study_notes',
        prompt: 'Create structured study notes (definitions, core concepts, review questions) for "$chapterTitle":\n\n$content',
        content: content,
      );

  Future<AiStudyResult> askQuestion(String chapterTitle, String content, String question) =>
      _runPrompt(
        taskType: 'qa',
        prompt:
            'Answer the reader question strictly using the chapter "$chapterTitle" below. '
            'If the answer is not in the text, state that clearly.\n\nQuestion: $question\n\nChapter:\n$content',
        content: content,
        question: question,
      );

  Future<AiStudyResult> _runPrompt({
    required String taskType,
    required String prompt,
    required String content,
    String? question,
  }) async {
    if (openAiKey.trim().isNotEmpty) {
      final res = await _client.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $openAiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'messages': [
            {'role': 'system', 'content': 'You are an expert academic reading assistant.'},
            {'role': 'user', 'content': prompt},
          ],
          'temperature': 0.3,
        }),
      );
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final reply = data['choices'][0]['message']['content'] as String;
        return AiStudyResult(text: reply.trim(), usedRemoteLlm: true, provider: 'openai');
      }
    }

    if (geminiKey.trim().isNotEmpty) {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${Uri.encodeQueryComponent(geminiKey)}',
      );
      final res = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
        }),
      );
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final reply = data['candidates'][0]['content']['parts'][0]['text'] as String;
        return AiStudyResult(text: reply.trim(), usedRemoteLlm: true, provider: 'gemini');
      }
    }

    return AiStudyResult(
      text: _extractiveFallback(taskType: taskType, content: content, question: question),
      usedRemoteLlm: false,
      provider: 'offline_extractive',
    );
  }

  /// Deterministic extractive fallback when no LLM API key is configured.
  String _extractiveFallback({
    required String taskType,
    required String content,
    String? question,
  }) {
    final sentences = content
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (sentences.isEmpty) {
      return '[Offline Mode] Chapter has no text to analyze.';
    }

    if (taskType == 'qa' && question != null && question.trim().isNotEmpty) {
      final terms = question.toLowerCase().split(RegExp(r'\W+')).where((w) => w.length > 3).toSet();
      final matched = sentences.where((s) {
        final lower = s.toLowerCase();
        return terms.any((t) => lower.contains(t));
      }).toList();
      if (matched.isEmpty) {
        return '[Offline Mode] No direct match found in this chapter for "$question". Configure OPENAI_API_KEY or GEMINI_API_KEY for full semantic Q&A.';
      }
      return '[Offline Mode — Matched Excerpts]\n${matched.take(2).join(' ')}';
    }

    if (taskType == 'key_points') {
      return '[Offline Extractive Key Points]\n${sentences.take(4).map((s) => '• $s').join('\n')}';
    }

    if (taskType == 'study_notes') {
      return '[Offline Study Notes]\nCore Excerpts:\n${sentences.take(3).map((s) => '- $s').join('\n')}\n\nReview Prompt: Explain the main mechanism described above in your own words.';
    }

    return '[Offline Extractive Summary]\n${sentences.take(2).join(' ')}';
  }
}
