// views/recipe/widgets/recipe_card.dart
// Widget reutilizável — card de receita

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/recipe.dart';
import '../../../controllers/recipe_controller.dart';

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const RecipeCard({super.key, required this.recipe, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final avg = recipe.averageRating;
    final cs = Theme.of(context).colorScheme;
    // Lê o número de favoritos reativamente
    final favCount =
        context.watch<RecipeController>().favoriteCount(recipe.id);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Ícone de categoria
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _categoryColor(recipe.category).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.restaurant,
                  color: _categoryColor(recipe.category),
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _Chip(
                          label: recipe.category.label,
                          color: _categoryColor(recipe.category),
                        ),
                        const SizedBox(width: 6),
                        _Chip(
                          label: recipe.type.label,
                          color: cs.secondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Coluna direita: avaliação + favoritos
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Avaliação média
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 2),
                      Text(
                        avg > 0 ? avg.toStringAsFixed(1) : '--',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Contador de favoritos
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        favCount > 0 ? Icons.favorite : Icons.favorite_border,
                        color: favCount > 0 ? Colors.red : Colors.grey,
                        size: 14,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '$favCount',
                        style: TextStyle(
                          fontSize: 12,
                          color: favCount > 0 ? Colors.red : Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _categoryColor(RecipeCategory cat) {
    switch (cat) {
      case RecipeCategory.easy:
        return Colors.green;
      case RecipeCategory.medium:
        return Colors.orange;
      case RecipeCategory.hard:
        return Colors.red;
    }
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
