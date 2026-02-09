import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recipe.dart';
import '../models/season_task.dart';
import '../screens/theme_detail_page.dart';
import '../utils/category_visuals.dart';
import '../utils/seasonal_colors.dart';

class SeasonTasksPage extends StatefulWidget {
  final Season season;

  const SeasonTasksPage({super.key, required this.season});

  @override
  State<SeasonTasksPage> createState() => _SeasonTasksPageState();
}

class _SeasonTasksPageState extends State<SeasonTasksPage> {
  late Future<Map<String, List<SeasonTask>>> _groupedTasksFuture;

  @override
  void initState() {
    super.initState();
    _groupedTasksFuture = _loadFilteredData();
  }

  Future<Map<String, List<SeasonTask>>> _loadFilteredData() async {
    // Logic to force refresh data for development
    await Hive.deleteBoxFromDisk('season_tasks');
    await Hive.deleteBoxFromDisk('recipesbox');
    await Hive.openBox<Recipe>('recipesbox');
    await Hive.openBox<SeasonTask>('season_tasks');

    await _addSampleDataIfNeeded();

    final prefs = await SharedPreferences.getInstance();
    final disabledCategories = (prefs.getStringList('disabledCategories') ?? []).toSet();
    
    final tasksBox = Hive.box<SeasonTask>('season_tasks');
    final allSeasonTasks = tasksBox.values.where((task) => task.season.toLowerCase() == widget.season.name).toList();

    final tempGroupedTasks = <String, List<SeasonTask>>{};
    for (final task in allSeasonTasks) {
      final category = task.category ?? 'Autres';
      if (!disabledCategories.contains(category)) {
        (tempGroupedTasks[category] ??= []).add(task);
      }
    }
    return tempGroupedTasks;
  }

  @override
  Widget build(BuildContext context) {
    final seasonalTheme = seasonalThemes[widget.season]!;

    return Scaffold(
      appBar: AppBar(
        title: Text('Tâches d\'${_getSeasonName(widget.season)}'),
        backgroundColor: seasonalTheme.primaryColor,
      ),
      body: FutureBuilder<Map<String, List<SeasonTask>>>(
        future: _groupedTasksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Padding(padding: EdgeInsets.all(24.0), child: Text('Aucune tâche à afficher.\n\nVérifiez vos filtres dans les paramètres ou ajoutez votre propre contenu !', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, height: 1.5))));
          }

          final groupedTasks = snapshot.data!;
          final categories = groupedTasks.keys.toList()..sort((a, b) => a.compareTo(b));

          return ListView.builder(
            padding: const EdgeInsets.only(top: 24.0, bottom: 24.0),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final tasksInCategory = groupedTasks[category]!;
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 16.0, bottom: 16.0),
                    child: Text(category, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: seasonalTheme.primaryColor, fontFamily: 'Georgia')),
                  ),
                  SizedBox(
                    height: 160, // Card height
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: tasksInCategory.length,
                      itemBuilder: (context, cardIndex) {
                        final task = tasksInCategory[cardIndex];
                        return SizedBox(
                          width: 160, // Card width
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            elevation: 6.0,
                            margin: const EdgeInsets.only(right: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
                            child: InkWell(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                Navigator.push(context, MaterialPageRoute(builder: (context) => ThemeDetailPage(task: task)));
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [seasonalTheme.primaryColor, seasonalTheme.colorScheme.secondary.withOpacity(0.8)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(getIconForCategory(task.category), color: Colors.white, size: 50),
                                    const SizedBox(height: 12),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                      child: Text(task.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'Georgia'), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                   const SizedBox(height: 24.0) // Space between categories
                ],
              );
            },
          );
        },
      ),
    );
  }

  String _getSeasonName(Season season) => season == Season.ete ? 'été' : season.name;

  Future<void> _addSampleDataIfNeeded() async {
    final tasksBox = Hive.box<SeasonTask>('season_tasks');
    final recipesBox = Hive.box<Recipe>('recipesbox');
    // ... (content will be added next)
  }
}
