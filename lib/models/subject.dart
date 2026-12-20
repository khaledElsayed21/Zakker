class Subject {
  int? id;
  String name;

  Subject({this.id, required this.name});

  factory Subject.fromMap(Map<String, dynamic> res) {
    return Subject(id: res['id'], name: res['name']);
  }

  Map<String, Object?> toMap() => {'name': name};
}