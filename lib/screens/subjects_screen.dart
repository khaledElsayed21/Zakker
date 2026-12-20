import 'package:flutter/material.dart';
import 'tasks_screen.dart';
import '../database/database_helper.dart';
import '../models/subject.dart';

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  List<Subject> _subjects = [];
  Map<int, List<int>> _counts = {};
  String _query = '';
  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    final data = await _db.getSubjects();
    final counts = await _db.getTaskCounts();
    setState(() {
      _subjects = data;
      _counts = counts;
    });
  }

  // Add (subject == null) or edit (subject != null)
  Future<void> _showSubjectDialog({Subject? subject}) async {
    final controller = TextEditingController(text: subject?.name ?? '');
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(subject == null ? 'New Subject' : 'Edit Subject'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Subject name'),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Enter a subject name'
                : null,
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
                final name = controller.text.trim();
                if (subject == null) {
                  await _db.insertSubject(Subject(name: name));
                } else {
                  subject.name = name;
                  await _db.updateSubject(subject);
                }
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    _loadSubjects();
  }

  Future<void> _deleteSubject(int id) async {
    await _db.deleteSubject(id);
    _loadSubjects();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _subjects
        .where((s) => s.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Zakker')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search subjects...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No subjects found'))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final s = filtered[i];
                      final c = _counts[s.id] ?? [0, 0];
                      return ListTile(
                        title: Text(s.name),
                        subtitle: Text('${c[0]} / ${c[1]} tasks done'),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TasksScreen(subject: s),
                            ),
                          );
                          _loadSubjects();
                        },
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showSubjectDialog(subject: s),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _deleteSubject(s.id!),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSubjectDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}