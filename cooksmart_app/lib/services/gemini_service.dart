import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/recipe.dart';

class GeminiService {
  static const String _apiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );
  static const String _apiBaseUrl = String.fromEnvironment(
    'GEMINI_API_BASE_URL',
    defaultValue: '',
  );

  static const List<String> _models = [
    'gemini-2.5-flash',
    'gemini-2.0-flash',
  ];

  final String apiKey;
  final String apiBaseUrl;

  GeminiService({String? apiKey, String? apiBaseUrl})
      : apiKey = apiKey ?? _apiKey,
        apiBaseUrl = apiBaseUrl ?? _apiBaseUrl;

  bool get isConfigured =>
      apiBaseUrl.trim().isNotEmpty || apiKey.trim().isNotEmpty;

  Future<Recipe> generateRecipe({
    required List<String> ingredients,
    String cookTimePref = 'Any',
    String dietPref = 'Balanced',
  }) async {
    if (!isConfigured) {
      throw Exception(
        'Gemini is not configured. Add GEMINI_API_KEY when launching the app; see README for setup.',
      );
    }
    if (ingredients.isEmpty) {
      throw Exception('Please add at least one ingredient.');
    }
    if (apiBaseUrl.trim().isNotEmpty) {
      return _generateThroughProxy(
        ingredients: ingredients,
        cookTimePref: cookTimePref,
        dietPref: dietPref,
      );
    }

    final prompt = '''
Create a unique, practical recipe using these primary ingredients: ${ingredients.join(', ')}.
Preferences: cook time "$cookTimePref", diet "$dietPref".
Do not include ingredients that conflict with the diet preference. Use common pantry ingredients when needed.
Return ONLY valid JSON matching this exact schema:
{
  "title": "Creative Recipe Name",
  "category": "Dinner",
  "cookTime": "25 mins",
  "servings": "2 servings",
  "difficulty": "Easy",
  "calories": "420 kcal",
  "ingredients": [
    { "name": "Ingredient name", "quantity": "Amount and unit" }
  ],
  "steps": [
    "Clear step 1 instruction.",
    "Clear step 2 instruction."
  ]
}
''';

    Exception? lastError;

    for (final model in _models) {
      final uri = Uri.https(
        'generativelanguage.googleapis.com',
        '/v1beta/models/$model:generateContent',
        {'key': apiKey.trim()},
      );

      final response = await http
          .post(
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
              'generationConfig': {
                'responseMimeType': 'application/json',
                'temperature': 0.9,
              },
            }),
          )
          .timeout(const Duration(seconds: 45));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final candidates = decoded['candidates'] as List<dynamic>? ?? [];
        if (candidates.isEmpty) {
          throw Exception(
            'Gemini returned no recipe candidates. Try different ingredients.',
          );
        }

        final content = candidates.first['content'] as Map<String, dynamic>?;
        final parts = content?['parts'] as List<dynamic>? ?? [];
        final rawText =
            parts.isNotEmpty ? (parts.first['text'] ?? '').toString() : '';
        final cleaned = rawText
            .replaceAll(RegExp(r'^```json\s*', caseSensitive: false), '')
            .replaceAll(RegExp(r'```\s*$'), '')
            .trim();

        try {
          final recipeMap = jsonDecode(cleaned) as Map<String, dynamic>;
          return Recipe.fromJson(recipeMap);
        } on FormatException {
          throw Exception(
            'Gemini returned an unreadable recipe. Please try again.',
          );
        }
      }

      final responseBody = response.body;
      final message = switch (response.statusCode) {
        400 => 'Gemini rejected the request. Check the API key and request settings.',
        403 when responseBody.toLowerCase().contains('free tier is not available') =>
          'Gemini requires billing for this Google Cloud project. Enable billing for the project linked to your API key in Google AI Studio, then try again.',
        403 =>
          'Gemini denied access. Check that the API key is valid, the Gemini API is enabled, and billing is set up for its Google Cloud project.',
        429 => 'Gemini rate limit or quota reached. Please try again later.',
        _ => 'Gemini could not generate a recipe (HTTP ${response.statusCode}). Please try again.',
      };
      lastError = Exception(message);
      if (response.statusCode != 404) break;
    }

    throw lastError ?? Exception('Failed to generate recipe. Please try again.');
  }

  Future<Recipe> _generateThroughProxy({
    required List<String> ingredients,
    required String cookTimePref,
    required String dietPref,
  }) async {
    final baseUrl = apiBaseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
    final response = await http
        .post(
          Uri.parse('$baseUrl/api/recipe'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'ingredients': ingredients,
            'cookTimePref': cookTimePref,
            'dietPref': dietPref,
          }),
        )
        .timeout(const Duration(seconds: 45));

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Gemini server returned an invalid recipe response.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        (decoded['error'] ?? 'Recipe generation failed. Please try again.')
            .toString(),
      );
    }
    return Recipe.fromJson(decoded);
  }
}