// views/profile/profile_view.dart
// Tela de perfil do usuário — receitas criadas e média de avaliações

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/recipe_controller.dart';
import '../../app/routes.dart';
import '../recipe/widgets/recipe_card.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final recipeCtrl = context.watch<RecipeController>();
    final user = auth.currentUser!;

    final myRecipes = recipeCtrl.recipesByUser(user.id);

    // Calcula média geral das receitas do usuário
    double globalAvg = 0;
    if (myRecipes.isNotEmpty) {
      final rated = myRecipes.where((r) => r.ratings.isNotEmpty).toList();
      if (rated.isNotEmpty) {
        globalAvg =
            rated.map((r) => r.averageRating).reduce((a, b) => a + b) /
                rated.length;
      }
    }

    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Perfil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () => _confirmLogout(context, auth),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.recipeForm),
        icon: const Icon(Icons.add),
        label: const Text('Nova receita'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Card de informações do usuário ──────────────────────────────
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: cs.primaryContainer,
                    child: Text(
                      user.name.isNotEmpty
                          ? user.name[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                          fontSize: 28,
                          color: cs.primary,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(user.email,
                            style:
                                TextStyle(color: cs.onSurfaceVariant)),
                        const SizedBox(height: 2),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Estatísticas ─────────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.receipt_long,
                  value: myRecipes.length.toString(),
                  label: 'Receitas',
                  color: cs.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.star,
                  value: globalAvg > 0
                      ? globalAvg.toStringAsFixed(1)
                      : '--',
                  label: 'Média geral',
                  color: Colors.amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Lista de receitas ─────────────────────────────────────────────
          const Text(
            'Minhas receitas',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (myRecipes.isEmpty)
            _EmptyRecipes(
              onAdd: () => Navigator.pushNamed(context, AppRoutes.recipeForm),
            )
          else
            ...myRecipes.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RecipeCard(
                  recipe: r,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.recipeDetail,
                    arguments: r.id,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, AuthController auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sair'),
        content: const Text('Deseja realmente sair?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              auth.logout();
              Navigator.pushNamedAndRemoveUntil(
                  context, AppRoutes.login, (_) => false);
            },
            child: const Text('Sair'),
          ),
        ],
      ),
    );
  }
}

// ── Widgets auxiliares ─────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color)),
            Text(label,
                style:
                    const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _EmptyRecipes extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyRecipes({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 16),
          const Icon(Icons.no_food, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('Você ainda não criou nenhuma receita.'),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Criar receita'),
          ),
        ],
      ),
    );
  }
}
