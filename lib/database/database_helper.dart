import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/subject.dart';
import '../models/task.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._();
  DatabaseHelper._();
  factory DatabaseHelper() => _instance;

  Database? _db;

  Future<Database> get db async {
    _db ??= await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'zakker.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE subjects (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            subject_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            is_done INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (subject_id) REFERENCES subjects (id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  // ---- Subjects ----
  Future<int> insertSubject(Subject s) async =>
      (await db).insert('subjects', s.toMap());

  Future<List<Subject>> getSubjects() async {
    final res = await (await db).query('subjects');
    return res.map((e) => Subject.fromMap(e)).toList();
  }

  Future<int> updateSubject(Subject s) async => (await db)
      .update('subjects', s.toMap(), where: 'id = ?', whereArgs: [s.id]);

  Future<int> deleteSubject(int id) async =>
      (await db).delete('subjects', where: 'id = ?', whereArgs: [id]);

  // Returns {subjectId: [doneCount, totalCount]}
  Future<Map<int, List<int>>> getTaskCounts() async {
    final res = await (await db).rawQuery('''
      SELECT subject_id,
             SUM(is_done) AS done,
             COUNT(*) AS total
      FROM tasks
      GROUP BY subject_id
    ''');
    return {
      for (final r in res)
        r['subject_id'] as int: [
          (r['done'] as int?) ?? 0,
          (r['total'] as int?) ?? 0,
        ]
    };
  }

  // ---- Tasks ----
  Future<int> insertTask(Task t) async => (await db).insert('tasks', t.toMap());

  Future<List<Task>> getTasks(int subjectId) async {
    final res = await (await db)
        .query('tasks', where: 'subject_id = ?', whereArgs: [subjectId]);
    return res.map((e) => Task.fromMap(e)).toList();
  }

  Future<int> updateTask(Task t) async => (await db)
      .update('tasks', t.toMap(), where: 'id = ?', whereArgs: [t.id]);

  Future<int> deleteTask(int id) async =>
      (await db).delete('tasks', where: 'id = ?', whereArgs: [id]);
}