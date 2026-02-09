import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:calendrier_autonomie/models/day_note.dart';
import 'package:calendrier_autonomie/pages/season_tasks_page.dart';
import 'package:calendrier_autonomie/utils/seasonal_colors.dart';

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
        title: const Text('Calendrier d\'Autonomie'),
        backgroundColor: currentTheme.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () { /* TODO: Naviguer vers SettingsPage */ },
          ),
        ],
      ),
      body: ValueListenableBuilder<Box<DayNote>>(
        valueListenable: _dayNotesBox.listenable(),
        builder: (context, box, _) {
          return Column(
            children: [
              TableCalendar(
                locale: 'fr_FR',
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                // --- NOUVEAU DESIGN PREMIUM POUR L'EN-TÊTE ---
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: const TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold),
                  decoration: BoxDecoration(
                    color: currentTheme.colorScheme.secondary.withOpacity(0.1),
                  ),
                  leftChevronIcon: const Icon(Icons.chevron_left, size: 30),
                  rightChevronIcon: const Icon(Icons.chevron_right, size: 30),
                  headerPadding: const EdgeInsets.symmetric(vertical: 16.0),
                ),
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
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, focusedDay) {
                    final season = getSeason(day);
                    final theme = seasonalThemes[season]!;
                    return Container(
                      margin: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Center(child: Text(day.day.toString())),
                    );
                  },
                  selectedBuilder: (context, day, focusedDay) {
                    final season = getSeason(day);
                    final theme = seasonalThemes[season]!;
                    return Container(
                      margin: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Center(
                        child: Text(
                          day.day.toString(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    );
                  },
                  todayBuilder: (context, day, focusedDay) {
                     final season = getSeason(day);
                    final theme = seasonalThemes[season]!;
                    return Container(
                       margin: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.primaryColor, width: 2),
                        borderRadius: BorderRadius.circular(8.0),
                         color: theme.colorScheme.secondary.withOpacity(0.2),
                      ),
                      child: Center(child: Text(day.day.toString())),
                    );
                  },
                  outsideBuilder: (context, day, focusedDay) {
                     return Container(
                      margin: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Center(
                        child: Text(
                          day.day.toString(),
                          style: TextStyle(color: Colors.grey.shade400),
                        ),
                      ),
                    );
                  },
                  markerBuilder: (context, day, events) {
                    if (events.isNotEmpty) {
                      return Positioned(
                        right: 1,
                        bottom: 1,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blueAccent.withOpacity(0.8),
                          ),
                          child: Center(
                            child: Text(
                              '${events.length}',
                              style: const TextStyle(color: Colors.white, fontSize: 10),
                            ),
                          ),
                        ),
                      );
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 8.0),
              Expanded(
                child: _buildNoteList(),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SeasonTasksPage(season: currentSeason),
            ),
          );
        },
        label: const Text('Tâches de la saison'),
        icon: const Icon(Icons.nature_people),
        backgroundColor: currentTheme.colorScheme.primary,
      ),
    );
  }

  Widget _buildNoteList() {
    if (_selectedDay == null) return const SizedBox.shrink();
    final notes = _getNotesForDay(_selectedDay!);
    if (notes.isEmpty) {
      return const Center(child: Text('Aucune note pour ce jour.'));
    }
    return ListView.builder(
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            title: Text(note.note),
          ),
        );
      },
    );
  }
}
