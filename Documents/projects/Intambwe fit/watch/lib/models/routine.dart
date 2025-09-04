class RoutineItem {
  final int id;
  final String name;

  RoutineItem({required this.id, required this.name});

  factory RoutineItem.fromJson(Map<String, dynamic> json) =>
      RoutineItem(id: json['id'] as int, name: (json['name'] ?? 'Routine').toString());
}

