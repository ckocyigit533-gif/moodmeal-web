import 'package:shared_preferences/shared_preferences.dart';

class MealPlanStore {
  static const _key = 'weekly_meal_plan';

  Future<Map<String, String>> loadPlan() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = prefs.getStringList(_key) ?? const <String>[];
    return {
      for (final entry in entries)
        if (entry.contains('|')) entry.split('|').first: entry.split('|').last,
    };
  }

  Future<void> savePlan(Map<String, String> plan) async {
    final prefs = await SharedPreferences.getInstance();
    final entries = plan.entries.map((entry) => '${entry.key}|${entry.value}').toList();
    await prefs.setStringList(_key, entries);
  }
}
