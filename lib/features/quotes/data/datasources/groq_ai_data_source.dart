import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../models/quote_model.dart';

abstract class GroqAIDataSource {
  Future<List<QuoteModel>> generateQuotesForCategory(String category, {int count = 10});
  Future<List<QuoteModel>> generateSuggestedQuotes(List<String> likedCategories, {int count = 5});
}

class GroqAIDataSourceImpl implements GroqAIDataSource {
  final http.Client client;

  GroqAIDataSourceImpl({required this.client});

  @override
  Future<List<QuoteModel>> generateQuotesForCategory(
    String category, {
    int count = 10,
  }) async {
    try {
      final prompt = '''Generate exactly $count inspirational quotes about "$category".
Format each quote as: "quote text" - Author Name
Make them unique, inspiring, and meaningful.
Return ONLY the quotes, one per line, no numbering or extra text.''';

      final quotes = await _callGroqAPI(prompt);
      return _parseQuotes(quotes, category);
    } catch (e) {
      throw NetworkFailure('Failed to generate quotes: $e');
    }
  }

  @override
  Future<List<QuoteModel>> generateSuggestedQuotes(
    List<String> likedCategories, {
    int count = 5,
  }) async {
    try {
      final categoriesText = likedCategories.join(', ');
      final prompt = '''Based on someone who likes quotes about: $categoriesText
Generate exactly $count NEW inspirational quotes that would match their interests.
Format each quote as: "quote text" - Author Name
Make them unique, thought-provoking, and align with their preferences.
Return ONLY the quotes, one per line, no numbering or extra text.''';

      final quotes = await _callGroqAPI(prompt);
      return _parseQuotes(quotes, 'suggested');
    } catch (e) {
      throw NetworkFailure('Failed to generate suggested quotes: $e');
    }
  }

  Future<String> _callGroqAPI(String prompt) async {
    try {
      final response = await client.post(
        Uri.parse(AppConstants.groqApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${AppConstants.groqApiKey}',
        },
        body: jsonEncode({
          'model': AppConstants.groqModel,
          'messages': [
            {
              'role': 'system',
              'content': 'You are a wise quote generator. Generate meaningful, inspiring quotes.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'temperature': 0.8,
          'max_tokens': 1024,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        throw NetworkFailure('Groq API error: ${response.statusCode}');
      }
    } catch (e) {
      throw NetworkFailure('Failed to call Groq API: $e');
    }
  }

  List<QuoteModel> _parseQuotes(String response, String category) {
    final quotes = <QuoteModel>[];
    final lines = response.split('\n').where((line) => line.trim().isNotEmpty);

    for (final line in lines) {
      try {
        // Parse format: "quote text" - Author Name
        final parts = line.split(' - ');
        if (parts.length >= 2) {
          final content = parts[0].trim().replaceAll('"', '').replaceAll(RegExp(r'^\d+\.\s*'), '');
          final author = parts.sublist(1).join(' - ').trim();

          if (content.isNotEmpty && author.isNotEmpty) {
            quotes.add(QuoteModel(
              id: '${category}_${DateTime.now().millisecondsSinceEpoch}_${quotes.length}',
              content: content,
              author: author,
            ));
          }
        }
      } catch (e) {
        // Skip malformed quotes
        continue;
      }
    }

    return quotes;
  }
}
