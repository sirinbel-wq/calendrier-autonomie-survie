import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/day_note.dart';

class DayNotesPage extends StatefulWidget {
  const DayNotesPage({super.key});

  @override
  State<DayNotesPage> createState() => _DayNotesPageState();
}

class _DayNotesPageState extends State<DayNotesPage> {
  final Box<DayNote> _dayNotesBox = Hive.box<DayNote>('daynotesbox');
  final TextEditingController _noteController = TextEditingController();

  void _addNote(DateTime date) {
    if (_noteController.text.isNotEmpty) {
      final newNote = DayNote(date: date, note: _noteController.text);
      _dayNotesBox.add(newNote);
      _noteController.clear();
      Navigator.pop(context);
    }
  }

  void _showAddNoteDialog(DateTime date) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ajouter une note pour le ${date.day}/${date.month}/${date.year}'),
        content: TextField(
          controller: _noteController,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Votre note...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => _addNote(date), child: const Text('Ajouter')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes du jour')),
      body: ValueListenableBuilder(
        valueListenable: _dayNotesBox.listenable(),
        builder: (context, Box<DayNote> box, _) {
          if (box.values.isEmpty) {
            return const Center(child: Text('Aucune note pour le moment.'));
          }
          return ListView.builder(
            itemCount: box.values.length,
            itemBuilder: (context, index) {
              final note = box.getAt(index)!;
              return ListTile(
                title: Text('${note.date.day}/${note.date.month}/${note.date.year}'),
                subtitle: Text(note.note),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddNoteDialog(DateTime.now()),
        child: const Icon(Icons.add),
      ),
    );
  }
}
