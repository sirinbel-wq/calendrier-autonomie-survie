import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:calendrier_autonomie/models/season_task.dart';
import 'package:calendrier_autonomie/models/recipe.dart';
import 'package:calendrier_autonomie/utils/seasonal_colors.dart';

class EditTaskPage extends StatefulWidget {
  final SeasonTask? task;

  EditTaskPage({super.key, this.task});

  @override
  _EditTaskPageState createState() => _EditTaskPageState();
}

class _EditTaskPageState extends State<EditTaskPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _categoryController;
  late TextEditingController _descriptionController;
  String? _selectedSeason;
  List<Recipe> _selectedRecipes = [];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _categoryController = TextEditingController(text: widget.task?.category ?? '');
    _descriptionController = TextEditingController(text: widget.task?.description ?? '');
    _selectedSeason = widget.task?.season;
    if (widget.task != null) {
      _selectedRecipes = widget.task!.recipes.toList();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    final tasksBox = Hive.box<SeasonTask>('season_tasks');
    final recipesBox = Hive.box<Recipe>('recipesbox');

    if (widget.task == null) {
      final newTask = SeasonTask(
        title: _titleController.text,
        description: _descriptionController.text,
        season: _selectedSeason!,
        category: _categoryController.text.isNotEmpty ? _categoryController.text : null,
      );
      newTask.recipes = HiveList(recipesBox, objects: _selectedRecipes);
      await tasksBox.add(newTask);
    } else {
      final task = widget.task!;
      task.title = _titleController.text;
      task.description = _descriptionController.text;
      task.season = _selectedSeason!;
      task.category = _categoryController.text.isNotEmpty ? _categoryController.text : null;
      task.recipes.clear();
      task.recipes.addAll(_selectedRecipes);
      await task.save();
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final season = getSeason(DateTime.now());
    final theme = seasonalThemes[season]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Nouvelle Tâche' : 'Modifier la Tâche'),
        backgroundColor: theme.primaryColor,
        actions: [IconButton(icon: const Icon(Icons.save), onPressed: _saveForm)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(controller: _titleController, decoration: const InputDecoration(labelText: 'Titre'), validator: (v) => v!.isEmpty ? 'Titre obligatoire' : null),
              TextFormField(controller: _categoryController, decoration: const InputDecoration(labelText: 'Catégorie')),
              TextFormField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Description'), maxLines: 5),
              DropdownButtonFormField<String>(
                value: _selectedSeason,
                hint: const Text('Saison'),
                items: ['printemps', 'ete', 'automne', 'hiver'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (value) => setState(() => _selectedSeason = value),
                validator: (v) => v == null ? 'Saison obligatoire' : null,
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                icon: const Icon(Icons.restaurant_menu),
                label: Text('Lier des recettes (${_selectedRecipes.length})'),
                onPressed: _showRecipePicker,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRecipePicker() async {
    final recipesBox = Hive.box<Recipe>('recipesbox');
    final allRecipes = recipesBox.values.toList();
    final tempSelected = List<Recipe>.from(_selectedRecipes);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Sélectionner des recettes'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  itemCount: allRecipes.length,
                  itemBuilder: (context, index) {
                    final recipe = allRecipes[index];
                    final isSelected = tempSelected.any((r) => r.key == recipe.key);
                    return CheckboxListTile(
                      title: Text(recipe.title),
                      value: isSelected,
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) {
                            if (!tempSelected.any((r) => r.key == recipe.key)) {
                              tempSelected.add(recipe);
                            }
                          } else {
                            tempSelected.removeWhere((r) => r.key == recipe.key);
                          }
                        });
                      },
                    );
                  },
                ),
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () {
                this.setState(() {
                  _selectedRecipes = tempSelected;
                });
                Navigator.of(context).pop();
              },
              child: const Text('Valider'),
            ),
          ],
        );
      },
    );
  }
}
