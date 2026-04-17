// views/about/about_view.dart
// Tela "Sobre o app"

import 'package:flutter/material.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: cs.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.restaurant_menu,
                  size: 56, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(
              'ChefBook',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: cs.primary,
                  ),
            ),
            const SizedBox(height: 8),
            const Text('Versão 1.0.0', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 28),

            // Objetivo
            const _InfoCard(
              icon: Icons.info_outline,
              title: 'Objetivo do App',
              content:
                  'O ChefBook é um aplicativo de receitas culinárias que permite cadastrar, '
                  'organizar e compartilhar suas receitas favoritas de forma simples e descontraída. '
                  'Busque receitas por ingrediente, filtre por dificuldade e avalie as '
                  'criações de outros chefs.',
            ),
            const SizedBox(height: 16),

            // Desenvolvedor
            const _InfoCard(
              icon: Icons.code,
              title: 'Desenvolvedor',
              content: 'Diogo Pereira Miranda\n\n'
                  '• Desenvolvido como projeto acadêmico de Flutter.\n'
                  '• Matéria: Programação para Dispositivos Móveis.\n'
                  '• Professor: Rodrigo de Oliveira Plotze.\n'
            ),
            const SizedBox(height: 16),

            // Tecnologias
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 10),
            Text(content, style: const TextStyle(height: 1.5)),
          ],
        ),
      ),
    );
  }
}
