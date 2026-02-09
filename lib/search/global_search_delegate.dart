import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/recipe.dart';
import '../models/season_task.dart';
import '../screens/recipe_detail_page.dart';
import '../screens/theme_detail_page.dart';

class GlobalSearchDelegate extends SearchDelegate {
  // Personnalise le thème de la page de recherche pour qu'il soit cohérent
  @override
  ThemeData appBarTheme(BuildContext context) {
    final theme = Theme.of(context);
    return theme.copyWith(
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
      ),
    );
  }

  @override
  String get searchFieldLabel => 'Rechercher une tâche, une recette...';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
          showSuggestions(context);
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    // Logique de recherche dans la base de données
    final tasksBox = Hive.box<SeasonTask>('season_tasks');
    final recipesBox = Hive.box<Recipe>('recipesbox');

    final lowerCaseQuery = query.toLowerCase();

    final taskResults = tasksBox.values.where(
      (task) => task.title.toLowerCase().contains(lowerCaseQuery) || task.description.toLowerCase().contains(lowerCaseQuery),
    ).toList();

    final recipeResults = recipesBox.values.where(
      (recipe) => recipe.title.toLowerCase().contains(lowerCaseQuery) || recipe.content.toLowerCase().contains(lowerCaseQuery),
    ).toList();

    final combinedResults = [...taskResults, ...recipeResults];

    if (combinedResults.isEmpty) {
      return const Center(child: Text('Aucun résultat trouvé.'));
    }

    return ListView.builder(
      itemCount: combinedResults.length,
      itemBuilder: (context, index) {
        final item = combinedResults[index];
        if (item is SeasonTask) {
          return ListTile(
            leading: const Icon(Icons.nature_people),
            title: Text(item.title),
            subtitle: const Text('Tâche saisonnière'),
            onTap: () {
              close(context, null);
              Navigator.push(context, MaterialPageRoute(builder: (context) => ThemeDetailPage(task: item)));
            },
          );
        } else if (item is Recipe) {
          return ListTile(
            leading: const Icon(Icons.restaurant_menu),
            title: Text(item.title),
            subtitle: const Text('Recette'),
            onTap: () {
              close(context, null);
              Navigator.push(context, MaterialPageRoute(builder: (context) => RecipeDetailPage(recipe: item)));
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    // Pour l'instant, on ne montre pas de suggestions, seulement les résultats après validation
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('Tapez votre recherche pour trouver des tâches et des recettes dans votre encyclopédie de l\'autonomie.', textAlign: TextAlign.center),
      ),
    );
  }
}
