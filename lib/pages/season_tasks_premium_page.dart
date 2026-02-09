import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/seasonal_content.dart';
import '../models/season_task.dart';
import '../utils/seasonal_colors.dart';
import '../Widgets/premium_widgets.dart';

class SeasonTasksPremiumPage extends StatefulWidget {
  final Season season;

  const SeasonTasksPremiumPage({
    Key? key,
    required this.season,
  }) : super(key: key);

  @override
  State<SeasonTasksPremiumPage> createState() => _SeasonTasksPremiumPageState();
}

class _SeasonTasksPremiumPageState extends State<SeasonTasksPremiumPage> {
  String _selectedCategory = 'Tous';
  String _sortBy = 'Priorité';
  late List<SeasonTask> _allTasks;
  late List<String> _categories;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _loadTasks() {
    _allTasks = getSeasonalTasks(widget.season.name);
    _categories = _allTasks.map((t) => t.category ?? 'Général').toSet().toList()..sort();
    _sortTasks();
  }

  List<SeasonTask> _getFilteredTasks() {
    if (_selectedCategory == 'Tous') {
      return _allTasks;
    }
    return _allTasks.where((t) => t.category == _selectedCategory).toList();
  }

  void _sortTasks() {
    final tasksToSort = _getFilteredTasks();
    if (_sortBy == 'Priorité') {
      tasksToSort.sort((a, b) => (b.priority ?? 0).compareTo(a.priority ?? 0));
    } else if (_sortBy == 'Durée') {
      tasksToSort.sort((a, b) => _parseDuration(a.duration).compareTo(_parseDuration(b.duration)));
    } else if (_sortBy == 'Difficulté') {
      tasksToSort.sort((a, b) => (a.difficulty ?? 0).compareTo(b.difficulty ?? 0));
    }
    setState(() {
      _allTasks = tasksToSort;
    });
  }

  int _parseDuration(String? duration) {
    if (duration == null) return 0;
    if (duration.contains('min')) return int.tryParse(duration.split('-')[0]) ?? 0;
    if (duration.contains('h')) return (int.tryParse(duration.split('-')[0]) ?? 0) * 60;
    if (duration.contains('jour')) return (int.tryParse(duration.split('-')[0]) ?? 0) * 480;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final gradient = seasonalGradients[widget.season]!;
    final accentColor = seasonalAccent[widget.season]!;
    final filteredTasks = _getFilteredTasks();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(gradient: gradient),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_getSeasonEmoji(widget.season), style: const TextStyle(fontSize: 48)),
                      const SizedBox(height: 8),
                      Text('Tâches d\'${_getSeasonName(widget.season)}', style: GoogleFonts.cormorantGaramond(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text('${filteredTasks.length} tâches disponibles pour cette saison', style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9))),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SizedBox(
                    height: 50,
                    child: ListView(scrollDirection: Axis.horizontal, children: ['Tous', ..._categories].map((cat) => _buildCategoryChip(cat, accentColor)).toList()),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
                    child: ListView(scrollDirection: Axis.horizontal, children: ['Priorité', 'Durée', 'Difficulté'].map((sort) => _buildSortOption(sort, accentColor)).toList()),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: filteredTasks.isEmpty
                ? SliverToBoxAdapter(child: Center(child: Padding(padding: const EdgeInsets.all(40.0), child: Text('Aucune tâche pour cette sélection', style: TextStyle(fontSize: 16, color: Colors.grey[600])))))
                : SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.75, mainAxisSpacing: 16, crossAxisSpacing: 16),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => PremiumTaskCard(task: filteredTasks[index], season: widget.season, onTap: () => _showTaskDetail(context, filteredTasks[index])),
                      childCount: filteredTasks.length,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String category, Color accentColor) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: FilterChip(
        label: Text(category, style: TextStyle(color: isSelected ? Colors.white : null)),
        selected: isSelected,
        onSelected: (selected) => setState(() => _selectedCategory = category),
        backgroundColor: Colors.grey.withOpacity(0.1),
        selectedColor: accentColor,
        side: BorderSide.none,
      ),
    );
  }

  Widget _buildSortOption(String label, Color accentColor) {
    final isSelected = _sortBy == label;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: ActionChip(
        label: Text(label, style: TextStyle(color: isSelected ? Colors.white : null)),
        onPressed: () => setState(() => _sortBy = label),
        backgroundColor: isSelected ? accentColor.withOpacity(0.8) : Colors.grey.withOpacity(0.1),
        side: BorderSide.none,
      ),
    );
  }

  void _showTaskDetail(BuildContext context, SeasonTask task) {
    // ... (modal bottom sheet logic)
  }

  String _getSeasonName(Season season) => const {
        Season.printemps: 'printemps',
        Season.ete: 'été',
        Season.automne: 'automne',
        Season.hiver: 'hiver',
      }[season] ?? '';

  String _getSeasonEmoji(Season season) => const {
        Season.printemps: '🌱',
        Season.ete: '☀️',
        Season.automne: '🍂',
        Season.hiver: '❄️',
      }[season] ?? '🌍';
}
