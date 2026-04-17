// main.dart
// Ponto de entrada do aplicativo — registra os providers globais

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:device_preview_plus/device_preview_plus.dart';
import 'app/app.dart';
import 'controllers/auth_controller.dart';
import 'controllers/recipe_controller.dart';

void main() {
  runApp(
    DevicePreview(
      // Ativo apenas fora do modo release
      enabled: !kReleaseMode,
      builder: (context) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthController()),
          ChangeNotifierProvider(create: (_) => RecipeController()),
        ],
        child: const RecipeApp(),
      ),
    ),
  );
}
