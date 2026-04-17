// views/recipe/recipe_list_view.dart
// Tela de listagem de receitas

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/recipe_controller.dart';
import '../../app/routes.dart';
import 'widgets/recipe_card.dart';

class RecipeListView extends StatelessWidget {
  const RecipeListView({super.key});

  @override
  Widget build(BuildContext context) {
    final recipes = context.watch<RecipeController>().allRecipes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receitas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Buscar',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.recipeSearch),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.recipeForm),
        icon: const Icon(Icons.add),
        label: const Text('Nova receita'),
      ),
      body: recipes.isEmpty
          ? const _EmptyState()
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: recipes.length,
              itemBuilder: (ctx, i) {
                final recipe = recipes[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RecipeCard(
                    recipe: recipe,
                    onTap: () => Navigator.pushNamed(
                      ctx,
                      AppRoutes.recipeDetail,
                      arguments: recipe.id,
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.no_food, size: 72, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Nenhuma receita cadastrada.'),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.recipeForm),
            icon: const Icon(Icons.add),
            label: const Text('Adicionar receita'),
          ),
        ],
      ),
    );
  }
}
