import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recipe.dart';

class RecipeStorage {
  static const String _savedKey = 'cooksmart_saved_recipes';

  Future<List<Recipe>> loadSavedRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_savedKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(Recipe.fromJson)
        .toList();
  }

  Future<void> saveRecipes(List<Recipe> recipes) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(recipes.map((r) => r.toJson()).toList());
    await prefs.setString(_savedKey, encoded);
  }
}
