// views/recipe/recipe_search_view.dart
// Tela de busca e filtros de receitas

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/recipe_controller.dart';
import '../../models/recipe.dart';
import '../../app/routes.dart';
import 'widgets/recipe_card.dart';

class RecipeSearchView extends StatefulWidget {
  /// Quando true, não exibe AppBar própria (usada como aba no MainNavigationView)
  final bool embeddedMode;
  const RecipeSearchView({super.key, this.embeddedMode = false});

  @override
  State<RecipeSearchView> createState() => _RecipeSearchViewState();
}

class _RecipeSearchViewState extends State<RecipeSearchView> {
  final _queryCtrl = TextEditingController();
  final _withIngCtrl = TextEditingController();
  final _withoutIngCtrl = TextEditingController();

  RecipeCategory? _category;
  RecipeType? _type;

  List<Recipe>? _results; // null = ainda não buscou
  bool _searched = false;

  @override
  void dispose() {
    _queryCtrl.dispose();
    _withIngCtrl.dispose();
    _withoutIngCtrl.dispose();
    super.dispose();
  }

  void _doSearch() {
    final recipeCtrl = context.read<RecipeController>();
    setState(() {
      _results = recipeCtrl.search(
        query: _queryCtrl.text,
        withIngredient: _withIngCtrl.text,
        withoutIngredient: _withoutIngCtrl.text,
        category: _category,
        type: _type,
      );
      _searched = true;
    });
  }

  void _clearFilters() {
    setState(() {
      _queryCtrl.clear();
      _withIngCtrl.clear();
      _withoutIngCtrl.clear();
      _category = null;
      _type = null;
      _results = null;
      _searched = false;
    });
  }

  /// Retorna as receitas ordenadas por melhor avaliação (estado padrão)
  List<Recipe> _topRated(List<Recipe> all) {
    final sorted = List<Recipe>.from(all);
    sorted.sort((a, b) => b.averageRating.compareTo(a.averageRating));
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final recipeCtrl = context.watch<RecipeController>();
    final allRecipes = recipeCtrl.allRecipes;

    // Define o que mostrar na área de resultados:
    // • Nenhuma receita cadastrada → mensagem de vazio
    // • Não buscou ainda          → top-rated
    // • Buscou mas sem resultado  → "nenhum encontrado"
    // • Buscou com resultado      → lista filtrada
    final Widget resultArea;
    if (allRecipes.isEmpty) {
      resultArea = const _EmptyState();
    } else if (!_searched) {
      final topRated = _topRated(allRecipes.toList());
      resultArea = _RecipeList(
        recipes: topRated,
        header: 'Receitas mais bem avaliadas',
      );
    } else if (_results!.isEmpty) {
      resultArea = const _NoResultsState();
    } else {
      resultArea = _RecipeList(
        recipes: _results!,
        header: '${_results!.length} resultado(s) encontrado(s)',
      );
    }

    return Scaffold(
      appBar: widget.embeddedMode
          ? null
          : AppBar(
              title: const Text('Buscar Receitas'),
              actions: [
                TextButton(
                  onPressed: _clearFilters,
                  child: const Text('Limpar'),
                ),
              ],
            ),
      body: Column(
        children: [
          // ── Painel de Filtros ───────────────────────────────────────────
          Container(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                // Botão limpar visível no modo embedded (sem AppBar)
                if (widget.embeddedMode)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _clearFilters,
                      icon: const Icon(Icons.clear, size: 16),
                      label: const Text('Limpar filtros'),
                    ),
                  ),
                // Nome da receita
                TextField(
                  controller: _queryCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nome da receita',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                    filled: true,
                  ),
                  onSubmitted: (_) => _doSearch(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _withIngCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Com ingrediente',
                          prefixIcon: Icon(Icons.check_circle_outline,
                              color: Colors.green),
                          isDense: true,
                          filled: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _withoutIngCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Sem ingrediente',
                          prefixIcon: Icon(Icons.cancel_outlined,
                              color: Colors.red),
                          isDense: true,
                          filled: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _FilterRow(
                  label: 'Dificuldade:',
                  child: Wrap(
                    spacing: 6,
                    children: RecipeCategory.values
                        .map((c) => FilterChip(
                              label: Text(c.label),
                              selected: _category == c,
                              onSelected: (v) =>
                                  setState(() => _category = v ? c : null),
                            ))
                        .toList(),
                  ),
                ),
                _FilterRow(
                  label: 'Tipo:',
                  child: Wrap(
                    spacing: 6,
                    children: RecipeType.values
                        .map((t) => FilterChip(
                              label: Text(t.label),
                              selected: _type == t,
                              onSelected: (v) =>
                                  setState(() => _type = v ? t : null),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _doSearch,
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar'),
                  ),
                ),
              ],
            ),
          ),

          // ── Área de resultados ──────────────────────────────────────────
          Expanded(child: resultArea),
        ],
      ),
    );
  }
}

// ── Widgets auxiliares ─────────────────────────────────────────────────────

/// Lista de receitas com cabeçalho opcional
class _RecipeList extends StatelessWidget {
  final List<Recipe> recipes;
  final String header;
  const _RecipeList({required this.recipes, required this.header});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      itemCount: recipes.length + 1, // +1 para o cabeçalho
      itemBuilder: (ctx, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 4),
            child: Row(
              children: [
                Icon(Icons.star, size: 14,
                    color: Theme.of(ctx).colorScheme.primary),
                const SizedBox(width: 4),
                Text(
                  header,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }
        final r = recipes[i - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: RecipeCard(
            recipe: r,
            onTap: () => Navigator.pushNamed(
              ctx,
              AppRoutes.recipeDetail,
              arguments: r.id,
            ),
          ),
        );
      },
    );
  }
}

class _FilterRow extends StatelessWidget {
  final String label;
  final Widget child;
  const _FilterRow({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(width: 8),
        Expanded(child: child),
      ],
    );
  }
}

/// Exibido somente quando não há nenhuma receita cadastrada
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.no_food, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'Nenhuma receita cadastrada ainda.',
            style: TextStyle(color: Colors.grey.shade500),
          ),
          const SizedBox(height: 4),
          Text(
            'Crie a primeira receita na aba Nova Receita!',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _NoResultsState extends StatelessWidget {
  const _NoResultsState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Nenhuma receita encontrada.',
              style: TextStyle(color: Colors.grey.shade500)),
        ],
      ),
    );
  }
}
