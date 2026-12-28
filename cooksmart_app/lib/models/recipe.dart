class RecipeIngredient {
  final String name;
  final String quantity;

  const RecipeIngredient({
    required this.name,
    required this.quantity,
  });

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      name: (json['name'] ?? '').toString(),
      quantity: (json['quantity'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'quantity': quantity,
      };
}

class Recipe {
  final String id;
  final String title;
  final String category;
  final String cookTime;
  final String servings;
  final String difficulty;
  final String calories;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;

  const Recipe({
    required this.id,
    required this.title,
    this.category = 'AI Chef',
    required this.cookTime,
    required this.servings,
    this.difficulty = 'Easy',
    this.calories = '420 kcal',
    required this.ingredients,
    required this.steps,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final rawIngredients = (json['ingredients'] as List<dynamic>? ?? []);
    final parsedIngredients = rawIngredients.map((item) {
      if (item is Map<String, dynamic>) {
        return RecipeIngredient.fromJson(item);
      }
      return RecipeIngredient(name: item.toString(), quantity: '');
    }).toList();

    final rawSteps = (json['steps'] as List<dynamic>? ?? [])
        .map((s) => s.toString())
        .where((s) => s.trim().isNotEmpty)
        .toList();

    final title = (json['title'] ?? 'Chef Special').toString();

    return Recipe(
      id: (json['id'] ?? title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-'))
          .toString(),
      title: title,
      category: (json['category'] ?? 'AI Chef').toString(),
      cookTime: (json['cookTime'] ?? '25 mins').toString(),
      servings: (json['servings'] ?? '2 servings').toString(),
      difficulty: (json['difficulty'] ?? 'Easy').toString(),
      calories: (json['calories'] ?? '420 kcal').toString(),
      ingredients: parsedIngredients,
      steps: rawSteps,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'cookTime': cookTime,
        'servings': servings,
        'difficulty': difficulty,
        'calories': calories,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
        'steps': steps,
      };
}
