// views/recipe/recipe_detail_view.dart
// Tela de detalhes da receita — avaliação e edição

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/recipe_controller.dart';
import '../../models/recipe.dart';
import '../../app/routes.dart';
import 'widgets/star_rating.dart';

class RecipeDetailView extends StatefulWidget {
  final String recipeId;
  const RecipeDetailView({super.key, required this.recipeId});

  @override
  State<RecipeDetailView> createState() => _RecipeDetailViewState();
}

class _RecipeDetailViewState extends State<RecipeDetailView> {
  int _selectedRating = 0;

  void _submitRating() {
    if (_selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione uma nota antes de avaliar.')),
      );
      return;
    }

    final auth = context.read<AuthController>();
    final recipeCtrl = context.read<RecipeController>();
    final error = recipeCtrl.rateRecipe(
      recipeId: widget.recipeId,
      userId: auth.currentUser!.id,
      score: _selectedRating,
    );

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Avaliação enviada!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir receita'),
        content: const Text('Tem certeza que deseja excluir esta receita?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              context.read<RecipeController>().deleteRecipe(widget.recipeId);
              Navigator.pop(context); // fecha dialog
              Navigator.pop(context); // volta para lista
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Receita excluída.')),
              );
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipeCtrl = context.watch<RecipeController>();
    final recipe = recipeCtrl.getById(widget.recipeId);

    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Receita não encontrada.')),
      );
    }

    final auth = context.read<AuthController>();
    final currentUser = auth.currentUser!;
    final isAuthor = recipe.authorId == currentUser.id;
    final existingRating = recipe.ratingByUser(currentUser.id);
    final isFav = recipeCtrl.isFavorite(currentUser.id, recipe.id);

    if (_selectedRating == 0 && existingRating != null) {
      _selectedRating = existingRating;
    }

    final author = auth.getUserById(recipe.authorId);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name),
        actions: [
          // Botão de favoritar — sempre visível
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.red : null,
            ),
            tooltip: isFav ? 'Remover dos favoritos' : 'Favoritar',
            onPressed: () {
              recipeCtrl.toggleFavorite(currentUser.id, recipe.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isFav
                      ? 'Removido dos favoritos.'
                      : 'Adicionado aos favoritos!'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          if (isAuthor) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.recipeForm,
                arguments: recipe.id,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              color: Colors.red,
              onPressed: _confirmDelete,
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                _Badge(
                  label: recipe.category.label,
                  color: _catColor(recipe.category),
                ),
                const SizedBox(width: 8),
                _Badge(label: recipe.type.label, color: cs.secondary),
                const Spacer(),
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 4),
                Text(
                  recipe.averageRating > 0
                      ? '${recipe.averageRating.toStringAsFixed(1)} (${recipe.ratings.length})'
                      : 'Sem avaliações',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (author != null)
              Text('por ${author.name}',
                  style: TextStyle(color: cs.onSurfaceVariant)),
            const Divider(height: 28),

            // Ingredientes
            const _SectionTitle('Ingredientes'),
            const SizedBox(height: 8),
            ...recipe.ingredients.map((ing) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: cs.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text(ing)),
                    ],
                  ),
                )),
            const Divider(height: 28),

            // Modo de preparo
            const _SectionTitle('Modo de preparo'),
            const SizedBox(height: 8),
            Text(recipe.preparation, style: const TextStyle(height: 1.6)),
            const Divider(height: 32),

            // Avaliação
            const _SectionTitle('Avaliar esta receita'),
            const SizedBox(height: 12),
            StarRating(
              rating: _selectedRating,
              size: 36,
              interactive: true,
              onRate: (v) => setState(() => _selectedRating = v),
            ),
            const SizedBox(height: 4),
            Text(
              existingRating != null
                  ? 'Sua avaliação atual: $existingRating estrela(s)'
                  : 'Toque nas estrelas para avaliar',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _submitRating,
              icon: const Icon(Icons.send),
              label: const Text('Enviar avaliação'),
            ),
          ],
        ),
      ),
    );
  }

  Color _catColor(RecipeCategory cat) {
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

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Theme.of(context).colorScheme.primary),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
