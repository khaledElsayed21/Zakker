import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/subject.dart';
import '../models/task.dart';

class TasksScreen extends StatefulWidget {
  final Subject subject;
  const TasksScreen({super.key, required this.subject});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final data = await _db.getTasks(widget.subject.id!);
    data.sort((a, b) {
      if (a.isDone == b.isDone) return 0;
      return a.isDone ? 1 : -1;
    });
    setState(() => _tasks = data);
  }

  Future<void> _showTaskDialog({Task? task}) async {
    final controller = TextEditingController(text: task?.title ?? '');
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(task == null ? 'New Task' : 'Edit Task'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Task title'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter a task title' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final title = controller.text.trim();
                if (task == null) {
                  await _db.insertTask(Task(
                    subjectId: widget.subject.id!,
                    title: title,
                  ));
                } else {
                  task.title = title;
                  await _db.updateTask(task);
                }
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    _loadTasks();
  }

  Future<void> _toggleTask(Task t) async {
    t.isDone = !t.isDone;
    await _db.updateTask(t);
    _loadTasks();
  }

  Future<void> _deleteTask(int id) async {
    await _db.deleteTask(id);
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.subject.name)),
      body: _tasks.isEmpty
          ? const Center(child: Text('No tasks yet'))
          : ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, i) {
                final t = _tasks[i];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    leading: Checkbox(
                      value: t.isDone,
                      onChanged: (_) => _toggleTask(t),
                    ),
                    title: Text(
                      t.title,
                      style: TextStyle(
                        decoration:
                            t.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _showTaskDialog(task: t),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _deleteTask(t.id!),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}