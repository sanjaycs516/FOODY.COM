import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';

class RecipeScreen extends StatefulWidget {
  final Recipe recipe;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onBackToPantry;

  const RecipeScreen({
    super.key,
    required this.recipe,
    required this.isSaved,
    required this.onToggleSave,
    required this.onBackToPantry,
  });

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  final Set<int> _checkedIndices = <int>{};

  @override
  void didUpdateWidget(covariant RecipeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recipe.id != widget.recipe.id) {
      _checkedIndices.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: widget.onBackToPantry,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceCard,
                  side: const BorderSide(color: AppColors.border),
                ),
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                ),
              ),
              FilledButton.icon(
                onPressed: widget.onToggleSave,
                style: FilledButton.styleFrom(
                  backgroundColor: widget.isSaved
                      ? AppColors.surfaceCard
                      : AppColors.primary,
                  foregroundColor: AppColors.textPrimary,
                  side: widget.isSaved
                      ? const BorderSide(color: AppColors.primary)
                      : BorderSide.none,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
                icon: Icon(
                  widget.isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: widget.isSaved
                      ? AppColors.primary
                      : AppColors.textPrimary,
                  size: 18,
                ),
                label: Text(
                  widget.isSaved ? 'Saved' : 'Save',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            recipe.title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetaPill(icon: Icons.schedule, label: recipe.cookTime),
              _MetaPill(icon: Icons.group_outlined, label: recipe.servings),
              _MetaPill(icon: Icons.bolt, label: recipe.difficulty),
              _MetaPill(
                icon: Icons.local_fire_department_outlined,
                label: recipe.calories,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ingredients',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${_checkedIndices.length} of ${recipe.ingredients.length} ready',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...List.generate(recipe.ingredients.length, (index) {
                  final ing = recipe.ingredients[index];
                  final checked = _checkedIndices.contains(index);
                  return Column(
                    children: [
                      if (index > 0)
                        const Divider(color: AppColors.border, height: 1),
                      InkWell(
                        onTap: () {
                          setState(() {
                            if (checked) {
                              _checkedIndices.remove(index);
                            } else {
                              _checkedIndices.add(index);
                            }
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              Checkbox(
                                value: checked,
                                activeColor: AppColors.primary,
                                onChanged: (_) {
                                  setState(() {
                                    if (checked) {
                                      _checkedIndices.remove(index);
                                    } else {
                                      _checkedIndices.add(index);
                                    }
                                  });
                                },
                              ),
                              Expanded(
                                child: Text(
                                  ing.name,
                                  style: TextStyle(
                                    color: checked
                                        ? AppColors.textMuted
                                        : AppColors.textPrimary,
                                    decoration: checked
                                        ? TextDecoration.lineThrough
                                        : null,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              if (ing.quantity.isNotEmpty)
                                Text(
                                  ing.quantity,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Step-by-Step Instructions',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(recipe.steps.length, (index) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      recipe.steps[index],
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
