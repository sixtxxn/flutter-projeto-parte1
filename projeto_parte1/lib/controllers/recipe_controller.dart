// controllers/recipe_controller.dart
// Controlador de receitas: CRUD, busca, filtros, avaliações e favoritos

import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import '../models/rating.dart';

class RecipeController extends ChangeNotifier {
  // ── Dados em memória ─────────────────────────────────────────────────────
  // Lista começa vazia — receitas são criadas em runtime pelo usuário logado
  final List<Recipe> _recipes = [];

  /// Mapa de favoritos: userId → Set de recipeIds favoritados
  final Map<String, Set<String>> _favorites = {};

  // ── Getters ───────────────────────────────────────────────────────────────
  List<Recipe> get allRecipes => List.unmodifiable(_recipes);

  /// Receitas de um usuário específico
  List<Recipe> recipesByUser(String userId) =>
      _recipes.where((r) => r.authorId == userId).toList();

  // ── FAVORITOS ─────────────────────────────────────────────────────────────

  /// Verifica se uma receita está favoritada pelo usuário
  bool isFavorite(String userId, String recipeId) {
    return _favorites[userId]?.contains(recipeId) ?? false;
  }

  /// Retorna quantos usuários favoritaram uma receita
  int favoriteCount(String recipeId) {
    return _favorites.values.where((set) => set.contains(recipeId)).length;
  }

  /// Adiciona ou remove dos favoritos (toggle)
  void toggleFavorite(String userId, String recipeId) {
    _favorites.putIfAbsent(userId, () => {});
    if (_favorites[userId]!.contains(recipeId)) {
      _favorites[userId]!.remove(recipeId);
    } else {
      _favorites[userId]!.add(recipeId);
    }
    notifyListeners();
  }

  /// Retorna as receitas favoritadas pelo usuário, ordenadas por melhor avaliação
  List<Recipe> favoritesByUser(String userId) {
    final ids = _favorites[userId] ?? {};
    final favRecipes = _recipes.where((r) => ids.contains(r.id)).toList();
    // Ordena por média de avaliação decrescente
    favRecipes.sort((a, b) => b.averageRating.compareTo(a.averageRating));
    return favRecipes;
  }

  // ── Busca e filtros combinados ────────────────────────────────────────────
  List<Recipe> search({
    String? query,
    String? withIngredient,
    String? withoutIngredient,
    RecipeCategory? category,
    RecipeType? type,
  }) {
    return _recipes.where((r) {
      if (query != null && query.isNotEmpty) {
        if (!r.name.toLowerCase().contains(query.toLowerCase())) return false;
      }
      if (withIngredient != null && withIngredient.isNotEmpty) {
        final has = r.ingredients.any(
          (i) => i.toLowerCase().contains(withIngredient.toLowerCase()),
        );
        if (!has) return false;
      }
      if (withoutIngredient != null && withoutIngredient.isNotEmpty) {
        final has = r.ingredients.any(
          (i) => i.toLowerCase().contains(withoutIngredient.toLowerCase()),
        );
        if (has) return false;
      }
      if (category != null && r.category != category) return false;
      if (type != null && r.type != type) return false;
      return true;
    }).toList();
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────

  void addRecipe(Recipe recipe) {
    _recipes.add(recipe);
    notifyListeners();
  }

  String? editRecipe({
    required String id,
    required String name,
    required List<String> ingredients,
    required String preparation,
    required RecipeCategory category,
    required RecipeType type,
  }) {
    if (name.trim().isEmpty) return 'Informe o nome da receita.';
    if (ingredients.isEmpty) return 'Adicione pelo menos um ingrediente.';
    if (preparation.trim().isEmpty) return 'Informe o modo de preparo.';

    final index = _recipes.indexWhere((r) => r.id == id);
    if (index < 0) return 'Receita não encontrada.';

    _recipes[index]
      ..name = name.trim()
      ..ingredients = ingredients
      ..preparation = preparation.trim()
      ..category = category
      ..type = type;

    notifyListeners();
    return null;
  }

  void deleteRecipe(String id) {
    _recipes.removeWhere((r) => r.id == id);
    // Remove dos favoritos de todos os usuários
    for (final set in _favorites.values) {
      set.remove(id);
    }
    notifyListeners();
  }

  Recipe? getById(String id) {
    try {
      return _recipes.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── AVALIAÇÃO ─────────────────────────────────────────────────────────────

  String? rateRecipe({
    required String recipeId,
    required String userId,
    required int score,
  }) {
    if (score < 1 || score > 5) return 'Nota deve ser entre 1 e 5.';
    final recipe = getById(recipeId);
    if (recipe == null) return 'Receita não encontrada.';
    recipe.ratings.removeWhere((r) => r.userId == userId);
    recipe.ratings.add(Rating(userId: userId, score: score));
    notifyListeners();
    return null;
  }

  // ── HELPERS ───────────────────────────────────────────────────────────────

  String generateId() => 'r${DateTime.now().millisecondsSinceEpoch}';
}
