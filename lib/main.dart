import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:calendrier_autonomie/pages/main_page.dart';
import 'models/day_note.dart';
import 'models/personal_task.dart';
import 'models/recipe.dart';
import 'models/season_task.dart';
import 'utils/seasonal_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // --- FORCER LA MISE À JOUR DU CONTENU --- 
  // Supprime les anciennes données pour charger les nouvelles à chaque démarrage.
  await Hive.deleteBoxFromDisk('season_tasks');
  await Hive.deleteBoxFromDisk('recipesbox');
  // ------------------------------------------

  // Enregistrement des adapters
  Hive.registerAdapter(DayNoteAdapter());
  Hive.registerAdapter(SeasonTaskAdapter());
  Hive.registerAdapter(RecipeAdapter());
  Hive.registerAdapter(PersonalTaskAdapter());

  // Ouverture des boxes
  await Hive.openBox<DayNote>('daynotesbox');
  await Hive.openBox<SeasonTask>('season_tasks');
  await Hive.openBox<Recipe>('recipesbox');
  await Hive.openBox<PersonalTask>('personaltasksbox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final currentSeason = getSeason(DateTime.now());
    final currentTheme = seasonalThemes[currentSeason]!;

    return MaterialApp(
      title: 'Calendrier Autonomie',
      theme: currentTheme,
      debugShowCheckedModeBanner: false, // Pour un look plus propre
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr', 'FR'),
      ],
      home: const MainPage(),
    );
  }
}
