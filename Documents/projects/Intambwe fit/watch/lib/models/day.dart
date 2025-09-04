class DayItem {
  final int id;
  final int routineId;
  final String name;
  final bool isRest;
  final num order;

  DayItem({
    required this.id,
    required this.routineId,
    required this.name,
    required this.isRest,
    required this.order,
  });

  factory DayItem.fromJson(Map<String, dynamic> json) => DayItem(
        id: json['id'] as int,
        routineId: json['routine'] as int,
        name: (json['name'] ?? 'Day').toString(),
        isRest: (json['is_rest'] as bool?) ?? false,
        order: json['order'] as num? ?? 0,
      );
}

