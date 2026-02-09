import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:calendrier_autonomie/models/season_task.dart';
import 'package:calendrier_autonomie/models/recipe.dart';
import 'package:calendrier_autonomie/pages/forms/edit_recipe_page.dart';
import 'package:calendrier_autonomie/pages/forms/edit_task_page.dart';
import 'package:calendrier_autonomie/utils/seasonal_colors.dart';

class MyContentPage extends StatefulWidget {
  const MyContentPage({super.key});

  @override
  State<MyContentPage> createState() => _MyContentPageState();
}

class _MyContentPageState extends State<MyContentPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter du contenu'),
        content: const Text('Que souhaitez-vous créer ?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler')),
          ElevatedButton(onPressed: () {
            Navigator.of(context).pop();
            // FIX: Removed "const"
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => EditRecipePage()));
          }, child: const Text('Nouvelle Recette')),
          ElevatedButton(onPressed: () {
            Navigator.of(context).pop();
            // FIX: Removed "const"
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => EditTaskPage()));
          }, child: const Text('Nouvelle Tâche')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final season = getSeason(DateTime.now());
    final theme = seasonalThemes[season]!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Contenu'),
        backgroundColor: theme.primaryColor,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.nature_people), text: 'Tâches'),
            Tab(icon: Icon(Icons.restaurant_menu), text: 'Recettes'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildTasksList(context), _buildRecipesList(context)],
      ),
      floatingActionButton: FloatingActionButton(onPressed: _showAddDialog, backgroundColor: theme.primaryColor, child: const Icon(Icons.add)),
    );
  }

  Widget _buildTasksList(BuildContext context) {
    final tasksBox = Hive.box<SeasonTask>('season_tasks');
    return ValueListenableBuilder(
      valueListenable: tasksBox.listenable(),
      builder: (context, Box<SeasonTask> box, _) {
        final tasks = box.values.toList();
        if (tasks.isEmpty) return const Center(child: Text('Aucune tâche. Appuyez sur + pour en créer une.'));
        return ListView.builder(itemCount: tasks.length, itemBuilder: (context, index) {
          final task = tasks[index];
          return ListTile(
            title: Text(task.title),
            subtitle: Text(task.category ?? ''),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.edit), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => EditTaskPage(task: task)))),
              IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteItem(context, task)),
            ]),
          );
        });
      },
    );
  }

  Widget _buildRecipesList(BuildContext context) {
    final recipesBox = Hive.box<Recipe>('recipesbox');
    return ValueListenableBuilder(
      valueListenable: recipesBox.listenable(),
      builder: (context, Box<Recipe> box, _) {
        final recipes = box.values.toList();
        if (recipes.isEmpty) return const Center(child: Text('Aucune recette. Appuyez sur + pour en créer une.'));
        return ListView.builder(itemCount: recipes.length, itemBuilder: (context, index) {
          final recipe = recipes[index];
          return ListTile(
            title: Text(recipe.title),
            subtitle: Text(recipe.category ?? ''),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.edit), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => EditRecipePage(recipe: recipe)))),
              IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteItem(context, recipe)),
            ]),
          );
        });
      },
    );
  }

  void _deleteItem(BuildContext context, HiveObject item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer cet élément ? Cette action est irréversible.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler')),
          TextButton(onPressed: () async {
            await item.delete();
            Navigator.of(context).pop();
          }, child: const Text('Supprimer', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}
