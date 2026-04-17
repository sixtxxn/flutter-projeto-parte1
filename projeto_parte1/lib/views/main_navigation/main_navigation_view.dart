// views/main_navigation/main_navigation_view.dart
// View unificada com navegação por abas (BottomNavigationBar):
//   0 → Buscar Receitas
//   1 → Receitas Favoritas
//   2 → Nova Receita

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../app/routes.dart';
import '../recipe/recipe_search_view.dart';
import '../favorites/favorites_view.dart';
import '../recipe/recipe_form_view.dart';

class MainNavigationView extends StatefulWidget {
  /// Permite abrir já em uma aba específica (0=Buscar, 1=Favoritas, 2=Nova)
  final int initialIndex;
  const MainNavigationView({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationView> createState() => _MainNavigationViewState();
}

class _MainNavigationViewState extends State<MainNavigationView> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  // Títulos de cada aba
  static const _titles = ['Buscar Receitas', 'Receitas Favoritas', 'Nova Receita'];

  // As três views — RecipeFormView embutida como tab (sem pop de navegação)
  static const _pages = [
    _SearchTab(),
    _FavoritesTab(),
    _NewRecipeTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          // Atalho para perfil
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Perfil',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
          ),
          // Logout
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () => _confirmLogout(context, auth),
          ),
        ],
      ),
      body: IndexedStack(
        // IndexedStack mantém o estado de cada aba ao trocar
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Buscar',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoritas',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Nova Receita',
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

// ── Wrappers de aba (necessários para o IndexedStack) ────────────────────

class _SearchTab extends StatelessWidget {
  const _SearchTab();

  @override
  Widget build(BuildContext context) => const RecipeSearchView(embeddedMode: true);
}

class _FavoritesTab extends StatelessWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context) => const FavoritesView();
}

class _NewRecipeTab extends StatelessWidget {
  const _NewRecipeTab();

  @override
  Widget build(BuildContext context) => const RecipeFormView(embeddedMode: true);
}
