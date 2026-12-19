/// One exercise from the catalogue.
library;

class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    required this.equipment,
    required this.muscles,
    required this.description,
    this.imageUrl,
    this.source = 'A built-in example for the CS 442 lab.',
  });

  final String id;
  final String name;
  final String category;
  final List<String> equipment;
  final List<String> muscles;
  final String description;

  /// A picture from the API, or null to show the category icon instead.
  final String? imageUrl;

  /// Where the record comes from, shown by "View source".
  final String source;

  String get subtitle =>
      equipment.isEmpty ? category : '$category | ${equipment.join(', ')}';
}

const exerciseCategories = [
  'Chest',
  'Back',
  'Legs',
  'Shoulders',
  'Arms',
  'Abs',
  'Cardio',
];

const exerciseEquipment = [
  'Barbell',
  'Dumbbell',
  'Kettlebell',
  'Bench',
  'Machine',
  'Pull-up bar',
  'Jump rope',
  'Bodyweight',
];
