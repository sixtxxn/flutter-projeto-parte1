// views/recipe/widgets/star_rating.dart
// Widget de avaliação por estrelas (interativo ou estático)

import 'package:flutter/material.dart';

class StarRating extends StatelessWidget {
  final int rating;       // 0–5
  final double size;
  final bool interactive;
  final ValueChanged<int>? onRate;

  const StarRating({
    super.key,
    required this.rating,
    this.size = 28,
    this.interactive = false,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < rating;
        return GestureDetector(
          onTap: interactive && onRate != null ? () => onRate!(i + 1) : null,
          child: Icon(
            filled ? Icons.star : Icons.star_border,
            color: Colors.amber,
            size: size,
          ),
        );
      }),
    );
  }
}
