class ExercisePlanItem {
  final int exerciseId;
  final String name;
  final List<String> setTexts;
  final List<int?> restSeconds;

  ExercisePlanItem({
    required this.exerciseId,
    required this.name,
    required this.setTexts,
    required this.restSeconds,
  });
}

