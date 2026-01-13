import '../config/secrets.dart';

class AppConstants {
  // API
  static const String zenQuotesBaseUrl = 'https://zenquotes.io/api';
  static const String groqApiUrl = 'https://api.groq.com/openai/v1/chat/completions';
  
  // API Key is now stored in secrets.dart (gitignored)
  static String get groqApiKey => Secrets.groqApiKey;
  
  static const String groqModel = 'llama-3.1-8b-instant'; // or 'mixtral-8x7b-32768'
  
  // Database
  static const String quotesTableName = 'favorite_quotes';
  static const String databaseName = 'quotes_database.db';
  static const int databaseVersion = 1;
  
  // App
  static const String appName = 'Daily Quote';
  
  // Quote Categories
  static const List<Map<String, dynamic>> quoteCategories = [
    {'id': 'motivation', 'name': 'Motivation', 'icon': '💪', 'color': 0xFFFF6B6B},
    {'id': 'inspiration', 'name': 'Inspiration', 'icon': '✨', 'color': 0xFF4ECDC4},
    {'id': 'success', 'name': 'Success', 'icon': '🎯', 'color': 0xFFFFD93D},
    {'id': 'happiness', 'name': 'Happiness', 'icon': '😊', 'color': 0xFF95E1D3},
    {'id': 'wisdom', 'name': 'Wisdom', 'icon': '🦉', 'color': 0xFFA8E6CF},
    {'id': 'life', 'name': 'Life', 'icon': '🌟', 'color': 0xFFFFAAB6},
    {'id': 'love', 'name': 'Love', 'icon': '❤️', 'color': 0xFFFF8FB1},
    {'id': 'courage', 'name': 'Courage', 'icon': '🦁', 'color': 0xFFFFB7B2},
  ];
}
