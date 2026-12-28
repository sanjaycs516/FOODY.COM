import 'package:flutter/material.dart';
import 'data/featured_recipes.dart';
import 'models/recipe.dart';
import 'screens/home_screen.dart';
import 'screens/ingredients_screen.dart';
import 'screens/recipe_screen.dart';
import 'screens/saved_screen.dart';
import 'services/gemini_service.dart';
import 'services/recipe_storage.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CookSmartApp());
}

class CookSmartApp extends StatelessWidget {
  const CookSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CookSmart',
      debugShowCheckedModeBanner: false,
      theme: buildCookSmartTheme(),
      home: const CookSmartShell(),
    );
  }
}

class CookSmartShell extends StatefulWidget {
  const CookSmartShell({super.key});

  @override
  State<CookSmartShell> createState() => _CookSmartShellState();
}

class _CookSmartShellState extends State<CookSmartShell> {
  final GeminiService _geminiService = GeminiService();
  final RecipeStorage _storage = RecipeStorage();

  int _currentIndex = 0;
  Recipe _activeRecipe = featuredRecipes.first;
  List<Recipe> _savedRecipes = [];

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final loaded = await _storage.loadSavedRecipes();
    if (mounted) {
      setState(() {
        _savedRecipes = loaded.isEmpty ? [featuredRecipes.first] : loaded;
      });
    }
  }

  void _openRecipe(Recipe recipe) {
    setState(() {
      _activeRecipe = recipe;
      _currentIndex = 2;
    });
  }

  Future<void> _toggleSave(Recipe recipe) async {
    setState(() {
      final exists = _savedRecipes.any((r) => r.id == recipe.id);
      if (exists) {
        _savedRecipes.removeWhere((r) => r.id == recipe.id);
      } else {
        _savedRecipes.insert(0, recipe);
      }
    });
    await _storage.saveRecipes(_savedRecipes);
  }

  @override
  Widget build(BuildContext context) {
    final isActiveSaved = _savedRecipes.any((r) => r.id == _activeRecipe.id);

    final screens = [
      HomeScreen(
        savedRecipes: _savedRecipes,
        onOpenRecipe: _openRecipe,
        onToggleSave: _toggleSave,
        onOpenPantry: () => setState(() => _currentIndex = 1),
      ),
      IngredientsScreen(
        geminiService: _geminiService,
        onRecipeGenerated: _openRecipe,
      ),
      RecipeScreen(
        recipe: _activeRecipe,
        isSaved: isActiveSaved,
        onToggleSave: () => _toggleSave(_activeRecipe),
        onBackToPantry: () => setState(() => _currentIndex = 1),
      ),
      SavedScreen(
        savedRecipes: _savedRecipes,
        onOpenRecipe: _openRecipe,
        onRemoveRecipe: _toggleSave,
        onOpenPantry: () => setState(() => _currentIndex = 1),
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.kitchen_outlined),
            selectedIcon: Icon(Icons.kitchen),
            label: 'Pantry',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Recipe',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
        ],
      ),
    );
  }
}
