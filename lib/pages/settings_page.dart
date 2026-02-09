// lib/pages/settings_page.dart

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calendrier_autonomie/models/season_task.dart';
import 'package:calendrier_autonomie/utils/seasonal_colors.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late Future<SharedPreferences> _prefsFuture;
  Set<String> _allCategories = {};
  Set<String> _disabledCategories = {};

  @override
  void initState() {
    super.initState();
    _prefsFuture = _loadPreferences();
  }

  Future<SharedPreferences> _loadPreferences() async {
    final tasksBox = Hive.box<SeasonTask>('season_tasks');

    // CORRECTION : On s'assure de ne prendre que les catégories non-nulles.
    // 1. On récupère les catégories (qui sont des String?).
    // 2. On filtre pour ne garder que celles qui ne sont pas nulles.
    // 3. On les "caste" en String (non-nullable) maintenant que c'est sûr.
    // 4. On convertit le tout en Set.
    final allCategories = tasksBox.values
        .map((t) => t.category)
        .where((c) => c != null)
        .cast<String>() // Ajout crucial ici
        .toSet();

    final prefs = await SharedPreferences.getInstance();
    final disabledList = prefs.getStringList('disabledCategories') ?? [];

    // Cette affectation est maintenant correcte car allCategories est bien un Set<String>
    setState(() {
      _allCategories = allCategories;
      _disabledCategories = disabledList.toSet();
    });

    return prefs;
  }

  Future<void> _toggleCategory(String category, bool isEnabled) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (isEnabled) {
        _disabledCategories.remove(category);
      } else {
        _disabledCategories.add(category);
      }
    });
    await prefs.setStringList('disabledCategories', _disabledCategories.toList());
  }

  @override
  Widget build(BuildContext context) {
    final season = getSeason(DateTime.now());
    final theme = seasonalThemes[season]!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Préférences des Thèmes'),
        backgroundColor: theme.primaryColor,
      ),
      body: FutureBuilder<SharedPreferences>(
        future: _prefsFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_allCategories.isEmpty) {
            return const Center(child: Text('Aucune catégorie à configurer.'));
          }

          return ListView.builder(
            itemCount: _allCategories.length,
            itemBuilder: (context, index) {
              final category = _allCategories.elementAt(index);
              final isEnabled = !_disabledCategories.contains(category);
              return SwitchListTile(
                title: Text(category),
                value: isEnabled,
                onChanged: (bool value) => _toggleCategory(category, value),
              );
            },
          );
        },
      ),
    );
  }
}
