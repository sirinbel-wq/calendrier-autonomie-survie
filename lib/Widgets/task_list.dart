import 'package:flutter/material.dart';
import '../models/personal_task.dart';

class TaskList extends StatelessWidget {
  final List<PersonalTask> tasks;

  const TaskList({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Card(
          child: ListTile(
            title: Text(task.title),
            subtitle: Text(task.category),
            trailing: Checkbox(
              value: task.completed,
              onChanged: (value) {
                if (value != null) {
                  task.completed = value;
                  task.save();
                }
              },
            ),
          ),
        );
      },
    );
  }
}
