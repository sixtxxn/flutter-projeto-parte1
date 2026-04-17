// models/recipe.dart
// Modelo de dados da receita

import 'rating.dart';

/// Categorias de dificuldade
enum RecipeCategory { easy, medium, hard }

/// Tipos de receita
enum RecipeType { everyday, sophisticated }

/// Extensões para exibição amigável
extension RecipeCategoryExtension on RecipeCategory {
  String get label {
    switch (this) {
      case RecipeCategory.easy:
        return 'Fácil';
      case RecipeCategory.medium:
        return 'Médio';
      case RecipeCategory.hard:
        return 'Difícil';
    }
  }
}

extension RecipeTypeExtension on RecipeType {
  String get label {
    switch (this) {
      case RecipeType.everyday:
        return 'Dia a dia';
      case RecipeType.sophisticated:
        return 'Sofisticado';
    }
  }
}

class Recipe {
  final String id;
  String name;
  List<String> ingredients;
  String preparation;
  RecipeCategory category;
  RecipeType type;
  final String authorId; // ID do usuário autor
  List<Rating> ratings;

  Recipe({
    required this.id,
    required this.name,
    required this.ingredients,
    required this.preparation,
    required this.category,
    required this.type,
    required this.authorId,
    List<Rating>? ratings,
  }) : ratings = ratings ?? [];

  /// Calcula a média das avaliações
  double get averageRating {
    if (ratings.isEmpty) return 0.0;
    final total = ratings.fold(0, (sum, r) => sum + r.score);
    return total / ratings.length;
  }

  /// Verifica se um usuário já avaliou a receita
  bool hasRatedBy(String userId) {
    return ratings.any((r) => r.userId == userId);
  }

  /// Retorna a nota do usuário, se existir
  int? ratingByUser(String userId) {
    try {
      return ratings.firstWhere((r) => r.userId == userId).score;
    } catch (_) {
      return null;
    }
  }
}
