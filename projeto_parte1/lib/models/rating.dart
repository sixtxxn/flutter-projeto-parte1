// models/rating.dart
// Modelo de avaliação de receita

class Rating {
  final String userId;
  final int score; // 1 a 5

  Rating({
    required this.userId,
    required this.score,
  });
}
