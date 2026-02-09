import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:calendrier_autonomie/models/recipe.dart';
import 'package:calendrier_autonomie/utils/seasonal_colors.dart';

class EditRecipePage extends StatefulWidget {
  final Recipe? recipe;

  EditRecipePage({super.key, this.recipe});

  @override
  _EditRecipePageState createState() => _EditRecipePageState();
}

class _EditRecipePageState extends State<EditRecipePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _categoryController;
  late TextEditingController _contentController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.recipe?.title ?? '');
    _categoryController = TextEditingController(text: widget.recipe?.category ?? '');
    _contentController = TextEditingController(text: widget.recipe?.content ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveForm() async {
    if (_formKey.currentState!.validate()) {
      final recipesBox = Hive.box<Recipe>('recipesbox');

      if (widget.recipe == null) {
        final newRecipe = Recipe(
          title: _titleController.text,
          category: _categoryController.text,
          content: _contentController.text,
        );
        await recipesBox.add(newRecipe);
      } else {
        widget.recipe!.title = _titleController.text;
        widget.recipe!.category = _categoryController.text;
        widget.recipe!.content = _contentController.text;
        await widget.recipe!.save();
      }

      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final season = getSeason(DateTime.now());
    final theme = seasonalThemes[season]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recipe == null ? 'Nouvelle Recette' : 'Modifier la Recette'),
        backgroundColor: theme.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveForm,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Titre'),
                validator: (value) => value!.isEmpty ? 'Le titre est obligatoire' : null,
              ),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Catégorie'),
              ),
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(labelText: 'Contenu / Instructions'),
                maxLines: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
