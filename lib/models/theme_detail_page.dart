import 'package:flutter/material.dart';
import 'season_task.dart';

class ThemeDetailPage extends StatelessWidget {
  final String season;
  final String? category;
  final List<SeasonTask> tasks;

  const ThemeDetailPage({
    super.key,
    required this.season,
    this.category,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {
    final filteredTasks = tasks
        .where((t) => t.season == season && (category == null || t.category == category))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text('$season ${category ?? ""}')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredTasks.length,
        itemBuilder: (context, index) {
          final task = filteredTasks[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8.0),
                  Text(task.description),
                  if (task.recipes.isNotEmpty) ...[
                    const SizedBox(height: 8.0),
                    const Text('Recettes associées:', style: TextStyle(fontWeight: FontWeight.bold)),
                    ...task.recipes.map((r) => Text('- $r')).toList(),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
