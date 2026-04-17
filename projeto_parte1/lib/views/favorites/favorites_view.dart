// views/favorites/favorites_view.dart
// Tela de receitas favoritas — ordenadas por avaliação, com busca por nome

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/recipe_controller.dart';
import '../../models/recipe.dart';
import '../../app/routes.dart';
import '../recipe/widgets/recipe_card.dart';

class FavoritesView extends StatefulWidget {
  const FavoritesView({super.key});

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Filtra a lista de favoritos pelo nome digitado
  List<Recipe> _filtered(List<Recipe> all) {
    if (_query.trim().isEmpty) return all;
    return all
        .where((r) => r.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthController>().currentUser!.id;
    final allFavorites =
        context.watch<RecipeController>().favoritesByUser(userId);
    final favorites = _filtered(allFavorites);
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        // ── Barra de pesquisa ─────────────────────────────────────────────
        Container(
          color: cs.surfaceContainerLow,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Buscar nos favoritos...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              filled: true,
              isDense: true,
            ),
          ),
        ),

        // ── Contador de resultados ────────────────────────────────────────
        if (allFavorites.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                Icon(Icons.favorite, size: 14, color: cs.primary),
                const SizedBox(width: 4),
                Text(
                  _query.isEmpty
                      ? '${allFavorites.length} receita(s) favoritada(s)'
                      : '${favorites.length} de ${allFavorites.length} resultado(s)',
                  style: TextStyle(
                      fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),

        // ── Lista ─────────────────────────────────────────────────────────
        Expanded(
          child: allFavorites.isEmpty
              ? const _EmptyFavorites()
              : favorites.isEmpty
                  ? _NoSearchResults(query: _query)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                      itemCount: favorites.length,
                      itemBuilder: (ctx, i) {
                        final recipe = favorites[i];
                        // Posição real no ranking geral (sem filtro)
                        final rank = allFavorites.indexOf(recipe) + 1;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Stack(
                            children: [
                              RecipeCard(
                                recipe: recipe,
                                onTap: () => Navigator.pushNamed(
                                  ctx,
                                  AppRoutes.recipeDetail,
                                  arguments: recipe.id,
                                ),
                              ),
                              Positioned(
                                  top: 5,
                                  left: 5,
                                  child: _RankBadge(position: rank),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

// ── Widgets auxiliares ─────────────────────────────────────────────────────

class _RankBadge extends StatelessWidget {
  final int position;
  const _RankBadge({required this.position});

  Color get _color {
    switch (position) {
      case 1:
        return const Color(0xFFFFD700);
      case 2:
        return const Color(0xFFC0C0C0);
      case 3:
        return const Color(0xFFCD7F32);
      default:
        return Colors.grey.shade400;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: _color,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Center(
        child: Text(
          '#$position',
          style: const TextStyle(
              fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 72, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text(
            'Nenhuma receita favoritada ainda.',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Explore as receitas e toque em ♥ para favoritar.',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _NoSearchResults extends StatelessWidget {
  final String query;
  const _NoSearchResults({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'Nenhum favorito com "$query".',
            style: const TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
