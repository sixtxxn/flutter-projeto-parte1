// app/app.dart
// Configuração do tema e roteamento do app

import 'package:flutter/material.dart';
import 'package:device_preview_plus/device_preview_plus.dart';
import '../app/routes.dart';
import '../views/login/login_view.dart';
import '../views/register/register_view.dart';
import '../views/forgot_password/forgot_password_view.dart';
import '../views/about/about_view.dart';
import '../views/home/home_view.dart';
import '../views/recipe/recipe_list_view.dart';
import '../views/recipe/recipe_detail_view.dart';
import '../views/recipe/recipe_form_view.dart';
import '../views/recipe/recipe_search_view.dart';
import '../views/favorites/favorites_view.dart';
import '../views/main_navigation/main_navigation_view.dart';
import '../views/profile/profile_view.dart';

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ChefBook',
      debugShowCheckedModeBanner: false,
      // ── Integração DevicePreview ──────────────────────────────────────────
      // useInheritedMediaQuery foi removido no Flutter 3.x — não usar
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      // ─────────────────────────────────────────────────────────────────────
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE65100),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      initialRoute: AppRoutes.login,
      routes: {
        AppRoutes.login: (_) => const LoginView(),
        AppRoutes.register: (_) => const RegisterView(),
        AppRoutes.forgotPassword: (_) => const ForgotPasswordView(),
        AppRoutes.about: (_) => const AboutView(),
        AppRoutes.home: (_) => const HomeView(),
        AppRoutes.recipeList: (_) => const RecipeListView(),
        AppRoutes.recipeSearch: (_) => const RecipeSearchView(),
        AppRoutes.favorites: (_) => const FavoritesView(),
        AppRoutes.profile: (_) => const ProfileView(),
      },
      onGenerateRoute: (settings) {
        // MainNavigationView — recebe o índice inicial da aba como argumento
        if (settings.name == AppRoutes.mainNav) {
          final index = (settings.arguments as int?) ?? 0;
          return MaterialPageRoute(
            builder: (_) => MainNavigationView(initialIndex: index),
          );
        }
        if (settings.name == AppRoutes.recipeDetail) {
          final recipeId = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => RecipeDetailView(recipeId: recipeId),
          );
        }
        if (settings.name == AppRoutes.recipeForm) {
          final recipeId = settings.arguments as String?;
          return MaterialPageRoute(
            builder: (_) => RecipeFormView(recipeId: recipeId),
          );
        }
        return null;
      },
    );
  }
}
