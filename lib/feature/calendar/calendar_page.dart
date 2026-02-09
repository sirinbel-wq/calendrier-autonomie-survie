import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:calendrier_autonomie/models/day_note.dart';
import 'package:calendrier_autonomie/pages/season_tasks_page.dart';
import 'package:calendrier_autonomie/pages/settings_page.dart';
import 'package:calendrier_autonomie/search/global_search_delegate.dart';
import 'package:calendrier_autonomie/utils/seasonal_colors.dart';
import 'package:calendrier_autonomie/Widgets/month_selector.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late final Box<DayNote> _dayNotesBox;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _dayNotesBox = Hive.box<DayNote>('daynotesbox');
    _selectedDay = _focusedDay;
  }

  List<DayNote> _getNotesForDay(DateTime day) {
    return _dayNotesBox.values.where((note) => isSameDay(note.date, day)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final currentSeason = getSeason(_focusedDay);
    final currentTheme = seasonalThemes[currentSeason]!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: _buildSeasonalTitle(currentSeason, currentTheme),
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: currentTheme.primaryColor),
            onPressed: () => showSearch(context: context, delegate: GlobalSearchDelegate()),
          ),
          IconButton(
            icon: Icon(Icons.settings, color: currentTheme.primaryColor),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage())),
          ),
        ],
      ),
      body: Column(
        children: [
          MonthSelector(
            focusedDate: _focusedDay,
            onMonthSelected: (newDate) {
              setState(() {
                _focusedDay = newDate;
              });
            },
          ),
          TableCalendar(
            locale: 'fr_FR',
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            headerVisible: false,
            calendarStyle: const CalendarStyle(
              isTodayHighlighted: true,
              weekendTextStyle: TextStyle(),
            ),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onPageChanged: (focusedDay) {
              setState(() {
                _focusedDay = focusedDay;
              });
            },
            eventLoader: _getNotesForDay,
            calendarBuilders: _calendarBuilders(context),
          ),
          const Divider(height: 1),
          Expanded(
            child: _buildNoteList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => SeasonTasksPage(season: currentSeason))),
        label: const Text('Tâches de la saison'),
        icon: const Icon(Icons.nature_people),
        backgroundColor: currentTheme.colorScheme.primary,
      ),
    );
  }

  Widget _buildSeasonalTitle(Season season, ThemeData theme) {
    IconData icon;
    String title;
    switch (season) {
      case Season.printemps:
        icon = Icons.local_florist_outlined;
        title = 'Printemps';
        break;
      case Season.ete:
        icon = Icons.wb_sunny_outlined;
        title = 'Été';
        break;
      case Season.automne:
        icon = Icons.forest_outlined;
        title = 'Automne';
        break;
      case Season.hiver:
        icon = Icons.ac_unit_outlined;
        title = 'Hiver';
        break;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: Row(
        key: ValueKey<Season>(season),
        children: [
          Icon(icon, color: theme.primaryColor, size: 28),
          const SizedBox(width: 10),
          Text(title, style: TextStyle(color: theme.primaryColor, fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Georgia')),
        ],
      ),
    );
  }

  CalendarBuilders _calendarBuilders(BuildContext context) {
    return CalendarBuilders(
      defaultBuilder: (context, day, focusedDay) {
        return Container(
          margin: const EdgeInsets.all(6.0),
          child: Center(child: Text(day.day.toString(), style: const TextStyle(fontFamily: 'Georgia', fontSize: 16))),
        );
      },
      selectedBuilder: (context, day, focusedDay) {
        final theme = seasonalThemes[getSeason(day)]!;
        return Container(
          margin: const EdgeInsets.all(6.0),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(12.0),
            boxShadow: [BoxShadow(color: theme.primaryColor.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))],
          ),
          child: Center(child: Text(day.day.toString(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Georgia', fontSize: 16))),
        );
      },
      todayBuilder: (context, day, focusedDay) {
        final theme = seasonalThemes[getSeason(day)]!;
        return Container(
          margin: const EdgeInsets.all(6.0),
          decoration: BoxDecoration(
            border: Border.all(color: theme.primaryColor, width: 2.5),
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Center(child: Text(day.day.toString(), style: const TextStyle(fontFamily: 'Georgia', fontSize: 16))),
        );
      },
      outsideBuilder: (context, day, focusedDay) {
        return Container(
          margin: const EdgeInsets.all(6.0),
          child: Center(child: Text(day.day.toString(), style: TextStyle(color: Colors.grey.shade300, fontFamily: 'Georgia'))),
        );
      },
    );
  }

  Widget _buildNoteList() {
    if (_selectedDay == null) return const Center(child: Text('Sélectionnez un jour pour voir vos notes.'));
    
    return ValueListenableBuilder(
      valueListenable: _dayNotesBox.listenable(),
      builder: (context, Box<DayNote> box, _ ){
        final notes = _getNotesForDay(_selectedDay!);
        if (notes.isEmpty) return const Center(child: Text('Aucune note pour ce jour.'));
        
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          itemCount: notes.length,
          itemBuilder: (context, index) {
            final note = notes[index];
            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(title: Text(note.note)),
            );
          },
        );
      }
    );
  }
}
