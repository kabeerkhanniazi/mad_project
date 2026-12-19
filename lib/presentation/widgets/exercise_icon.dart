import 'package:material_ui/material_ui.dart';

import '../../domain/entities/exercise.dart';

/// The icon shown for each exercise category when there is no picture.
const categoryIcons = <String, IconData>{
  'Chest': Icons.fitness_center,
  'Back': Icons.rowing,
  'Legs': Icons.directions_walk,
  'Shoulders': Icons.accessibility_new,
  'Arms': Icons.sports_gymnastics,
  'Abs': Icons.self_improvement,
  'Cardio': Icons.directions_run,
  'Calves': Icons.directions_walk,
};

/// Icons are a screen concern, so they stay out of the domain model.
extension ExerciseIcon on Exercise {
  IconData get icon => categoryIcons[category] ?? Icons.fitness_center;
}
