enum Mood {
  energetic('Enerjik'),
  happy('Mutlu'),
  calm('Sakin'),
  stressed('Stresli'),
  focused('Odaklı'),
  tired('Yorgun');

  const Mood(this.label);

  final String label;
}

class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.mood,
    required this.category,
    required this.description,
    required this.ingredients,
    required this.steps,
    required this.durationMinutes,
    required this.icon,
    required this.moodReason,
  });

  final String id;
  final String name;
  final Mood mood;
  final String category;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  final int durationMinutes;
  final String icon;
  final String moodReason;
}
