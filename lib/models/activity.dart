class Activity {
  final String name;
  final String time;
  final double cost;

  Activity({required this.name, required this.time, required this.cost});

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      name: map['name'] ?? '',
      time: map['time'] ?? '',
      cost: (map['cost'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'time': time, 'cost': cost};
  }
}
