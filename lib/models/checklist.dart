class Checklist {
  final String title;
  bool completed;

  Checklist({required this.title, this.completed = false});

  factory Checklist.fromMap(Map<String, dynamic> map) {
    return Checklist(
      title: map['title'] ?? '',
      completed: map['completed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {'title': title, 'completed': completed};
  }
}
