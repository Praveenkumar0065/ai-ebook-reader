import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:ai_ebook_reader/services/ai_study_service.dart';
import 'package:ai_ebook_reader/services/ebook_parser.dart';

void main() {
  test('EbookParser splits markdown headings into chapters', () {
    const raw = '''
# Chapter 1: Intro
Neural networks learn hierarchical representations.

# Chapter 2: Backprop
Gradients flow backward through the computational graph.
''';
    final book = EbookParser.parseText(id: 'b1', title: 'Test Book', rawText: raw);
    expect(book.chapters.length, 2);
    expect(book.chapters[0].title, 'Chapter 1: Intro');
    expect(book.chapters[1].content, contains('Gradients flow backward'));
  });

  test('AiStudyService returns offline extractive fallback when no key is set', () async {
    final service = AiStudyService(openAiKey: '', geminiKey: '');
    final res = await service.summarizeChapter(
      'Ch 1',
      'Tensors represent data. Autograd computes gradients automatically.',
    );
    expect(res.usedRemoteLlm, false);
    expect(res.provider, 'offline_extractive');
    expect(res.text, contains('Tensors represent data'));
  });

  test('AiStudyService parses OpenAI response when key is configured', () async {
    final mockClient = MockClient((req) async {
      return http.Response(
        jsonEncode({
          'choices': [
            {
              'message': {'content': 'Concise chapter summary.'}
            }
          ]
        }),
        200,
      );
    });

    final service = AiStudyService(client: mockClient, openAiKey: 'sk-test');
    final res = await service.summarizeChapter('Ch 1', 'Sample content.');
    expect(res.usedRemoteLlm, true);
    expect(res.provider, 'openai');
    expect(res.text, 'Concise chapter summary.');
  });
}
