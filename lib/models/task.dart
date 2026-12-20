class Task {
  int? id;
  int subjectId;
  String title;
  bool isDone;

  Task({
    this.id,
    required this.subjectId,
    required this.title,
    this.isDone = false,
  });

  factory Task.fromMap(Map<String, dynamic> res) {
    return Task(
      id: res['id'],
      subjectId: res['subject_id'],
      title: res['title'],
      isDone: res['is_done'] == 1,
    );
  }

  Map<String, Object?> toMap() => {
        'subject_id': subjectId,
        'title': title,
        'is_done': isDone ? 1 : 0,
      };
}