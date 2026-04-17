// views/recipe/recipe_form_view.dart
// Tela de cadastro/edição de receita

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/recipe_controller.dart';
import '../../models/recipe.dart';

class RecipeFormView extends StatefulWidget {
  /// null = nova receita | ID = edição
  final String? recipeId;
  /// Quando true, não exibe AppBar própria (usada como aba no MainNavigationView)
  final bool embeddedMode;
  const RecipeFormView({super.key, this.recipeId, this.embeddedMode = false});

  @override
  State<RecipeFormView> createState() => _RecipeFormViewState();
}

class _RecipeFormViewState extends State<RecipeFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _prepCtrl = TextEditingController();
  final _ingredientCtrl = TextEditingController();

  RecipeCategory _category = RecipeCategory.easy;
  RecipeType _type = RecipeType.everyday;
  final List<String> _ingredients = [];

  bool get _isEditing => widget.recipeId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadRecipe());
    }
  }

  void _loadRecipe() {
    final recipe =
        context.read<RecipeController>().getById(widget.recipeId!);
    if (recipe == null) return;
    setState(() {
      _nameCtrl.text = recipe.name;
      _prepCtrl.text = recipe.preparation;
      _ingredients
        ..clear()
        ..addAll(recipe.ingredients);
      _category = recipe.category;
      _type = recipe.type;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _prepCtrl.dispose();
    _ingredientCtrl.dispose();
    super.dispose();
  }

  void _addIngredient() {
    final text = _ingredientCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _ingredients.add(text);
      _ingredientCtrl.clear();
    });
  }

  void _removeIngredient(int index) {
    setState(() => _ingredients.removeAt(index));
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;
    if (_ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adicione pelo menos um ingrediente.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final recipeCtrl = context.read<RecipeController>();
    final auth = context.read<AuthController>();

    String? error;

    if (_isEditing) {
      error = recipeCtrl.editRecipe(
        id: widget.recipeId!,
        name: _nameCtrl.text,
        ingredients: List.from(_ingredients),
        preparation: _prepCtrl.text,
        category: _category,
        type: _type,
      );
    } else {
      final newRecipe = Recipe(
        id: recipeCtrl.generateId(),
        name: _nameCtrl.text.trim(),
        ingredients: List.from(_ingredients),
        preparation: _prepCtrl.text.trim(),
        category: _category,
        type: _type,
        authorId: auth.currentUser!.id,
      );
      recipeCtrl.addRecipe(newRecipe);
    }

    if (error != null) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Erro'),
          content: Text(error!),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK')),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Receita atualizada com sucesso!'
              : 'Receita cadastrada com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
      if (widget.embeddedMode) {
        // No modo aba, apenas limpa o formulário após salvar
        _clearForm();
      } else {
        Navigator.pop(context);
      }
    }
  }

  /// Limpa o formulário após salvar no modo embedded
  void _clearForm() {
    _nameCtrl.clear();
    _prepCtrl.clear();
    _ingredientCtrl.clear();
    setState(() {
      _ingredients.clear();
      _category = RecipeCategory.easy;
      _type = RecipeType.everyday;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.embeddedMode
          ? null
          : AppBar(
              title: Text(_isEditing ? 'Editar Receita' : 'Nova Receita'),
              actions: [
                TextButton(
                  onPressed: _onSave,
                  child: const Text('Salvar',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Nome
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nome da receita',
                prefixIcon: Icon(Icons.restaurant_menu),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe o nome.' : null,
            ),
            const SizedBox(height: 20),

            // Categoria
            const Text('Dificuldade',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SegmentedButton<RecipeCategory>(
              segments: RecipeCategory.values
                  .map((c) => ButtonSegment(value: c, label: Text(c.label)))
                  .toList(),
              selected: {_category},
              onSelectionChanged: (s) => setState(() => _category = s.first),
            ),
            const SizedBox(height: 20),

            // Tipo
            const Text('Tipo', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SegmentedButton<RecipeType>(
              segments: RecipeType.values
                  .map((t) => ButtonSegment(value: t, label: Text(t.label)))
                  .toList(),
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 24),

            // Ingredientes
            const Text('Ingredientes',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ingredientCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Ex: 2 ovos',
                      isDense: true,
                    ),
                    onSubmitted: (_) => _addIngredient(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _addIngredient,
                  child: const Text('Adicionar'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_ingredients.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Nenhum ingrediente adicionado.',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              )
            else
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _ingredients.length,
                onReorder: (old, nw) {
                  setState(() {
                    final item = _ingredients.removeAt(old);
                    _ingredients.insert(nw > old ? nw - 1 : nw, item);
                  });
                },
                itemBuilder: (_, index) {
                  return ListTile(
                    key: ValueKey(_ingredients[index] + index.toString()),
                    leading: const Icon(Icons.drag_handle),
                    title: Text(_ingredients[index]),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => _removeIngredient(index),
                    ),
                    dense: true,
                  );
                },
              ),
            const SizedBox(height: 20),

            // Modo de preparo
            TextFormField(
              controller: _prepCtrl,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Modo de preparo',
                alignLabelWithHint: true,
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 80),
                  child: Icon(Icons.format_list_numbered),
                ),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe o modo de preparo.' : null,
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _onSave,
              child: Text(
                _isEditing ? 'Salvar alterações' : 'Cadastrar receita',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
