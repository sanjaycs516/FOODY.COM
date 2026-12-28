import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/recipe.dart';
import '../services/gemini_service.dart';
import '../theme/app_theme.dart';

class IngredientsScreen extends StatefulWidget {
  final GeminiService geminiService;
  final ValueChanged<Recipe> onRecipeGenerated;

  const IngredientsScreen({
    super.key,
    required this.geminiService,
    required this.onRecipeGenerated,
  });

  @override
  State<IngredientsScreen> createState() => _IngredientsScreenState();
}

class _IngredientsScreenState extends State<IngredientsScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _selectedIngredients = ['Chicken Breast', 'Garlic'];

  static const List<String> _staples = [
    'Chicken Breast',
    'Garlic',
    'Spinach',
    'Pasta',
    'Olive Oil',
    'Cherry Tomatoes',
    'Eggs',
    'Parmesan',
    'Rice',
    'Onion',
    'Potatoes',
    'Bell Pepper',
    'Tofu',
    'Black Beans',
    'Salmon',
    'Lemon',
    'Avocado',
    'Oats',
    'Milk',
    'Flour',
  ];

  static const List<String> _timePrefs = ['Under 20m', '30m', 'Any'];
  static const List<String> _dietPrefs = ['High Protein', 'Vegetarian', 'Balanced'];

  String _selectedTime = 'Under 20m';
  String _selectedDiet = 'High Protein';
  bool _isGenerating = false;
  String? _errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addIngredient(String raw) {
    final clean = raw.trim();
    if (clean.isEmpty) return;
    final exists = _selectedIngredients
        .any((item) => item.toLowerCase() == clean.toLowerCase());
    if (!exists) {
      setState(() {
        _selectedIngredients.add(clean);
        _errorMessage = null;
      });
    }
    _controller.clear();
  }

  Future<void> _generateRecipe() async {
    if (_controller.text.trim().isNotEmpty) {
      _addIngredient(_controller.text);
    }

    if (_selectedIngredients.isEmpty) {
      setState(() {
        _errorMessage = 'Please add at least one ingredient first.';
      });
      return;
    }

    setState(() {
      _isGenerating = true;
      _errorMessage = null;
    });

    try {
      final recipe = await widget.geminiService.generateRecipe(
        ingredients: _selectedIngredients,
        cookTimePref: _selectedTime,
        dietPref: _selectedDiet,
      );
      if (!mounted) return;
      widget.onRecipeGenerated(recipe);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              children: [
                Text(
                  "What's in your kitchen?",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Choose what you have. Gemini AI will turn your pantry into a recipe tailored to your time and diet.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        onSubmitted: _addIngredient,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Type an ingredient (e.g. salmon, basil)...',
                          hintStyle: const TextStyle(color: AppColors.textMuted),
                          filled: true,
                          fillColor: AppColors.surfaceInput,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: () => _addIngredient(_controller.text),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textPrimary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        '+ Add',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Selected (${_selectedIngredients.length})',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (_selectedIngredients.isNotEmpty)
                      TextButton(
                        onPressed: () =>
                            setState(() => _selectedIngredients.clear()),
                        child: const Text(
                          'Clear all',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_selectedIngredients.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Text(
                      'No ingredients added yet. Type above or tap quick staples below.',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _selectedIngredients.map((item) {
                      return InputChip(
                        label: Text(item),
                        labelStyle: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        backgroundColor: AppColors.surfaceCard,
                        deleteIconColor: AppColors.textMuted,
                        side: const BorderSide(color: AppColors.primary),
                        shape: const StadiumBorder(),
                        onDeleted: () {
                          setState(() => _selectedIngredients.remove(item));
                        },
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 22),
                Text(
                  'Quick Add Staples',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _staples.map((staple) {
                    final isAdded = _selectedIngredients.any(
                      (s) => s.toLowerCase() == staple.toLowerCase(),
                    );
                    return ActionChip(
                      avatar: Icon(
                        isAdded ? Icons.check : Icons.add,
                        size: 16,
                        color: isAdded ? AppColors.primary : AppColors.textMuted,
                      ),
                      label: Text(staple),
                      labelStyle: TextStyle(
                        color: isAdded
                            ? AppColors.textMuted
                            : AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      backgroundColor: isAdded
                          ? AppColors.surfaceInput
                          : AppColors.surfaceCard,
                      side: const BorderSide(color: AppColors.border),
                      shape: const StadiumBorder(),
                      onPressed: () {
                        if (isAdded) {
                          setState(() {
                            _selectedIngredients.removeWhere(
                              (s) => s.toLowerCase() == staple.toLowerCase(),
                            );
                          });
                        } else {
                          _addIngredient(staple);
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Cook Time',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _timePrefs.map((pref) {
                    final selected = pref == _selectedTime;
                    return ChoiceChip(
                      label: Text(pref),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surfaceInput,
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                      shape: const StadiumBorder(),
                      onSelected: (_) => setState(() => _selectedTime = pref),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Diet',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _dietPrefs.map((pref) {
                    final selected = pref == _selectedDiet;
                    return ChoiceChip(
                      label: Text(pref),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surfaceInput,
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                      shape: const StadiumBorder(),
                      onSelected: (_) => setState(() => _selectedDiet = pref),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                FilledButton.icon(
                  onPressed: _isGenerating ? null : _generateRecipe,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor:
                        AppColors.primary.withValues(alpha: 0.5),
                    foregroundColor: AppColors.textPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: _isGenerating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.textPrimary,
                          ),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(
                    _isGenerating
                        ? 'Gemini is cooking...'
                        : 'Create Recipe with Gemini',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
