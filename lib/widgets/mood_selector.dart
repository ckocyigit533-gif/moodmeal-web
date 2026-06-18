import 'package:flutter/material.dart';

import '../models/meal.dart';

class MoodSelector extends StatelessWidget {
  const MoodSelector({
    required this.selectedMood,
    required this.onMoodChanged,
    super.key,
  });

  final Mood selectedMood;
  final ValueChanged<Mood> onMoodChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: Mood.values.map((mood) {
        final selected = mood == selectedMood;
        return SizedBox(
          width: 118,
          child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => onMoodChanged(mood),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? _colorForMood(mood) : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selected ? _colorForMood(mood) : const Color(0xFFE9DFEF),
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: _colorForMood(mood).withValues(alpha: 0.24),
                            blurRadius: 18,
                            offset: const Offset(0, 10),
                          ),
                        ]
                      : null,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _iconForMood(mood),
                        size: 18,
                        color: selected ? Colors.white : _colorForMood(mood),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        mood.label,
                        style: TextStyle(
                          color: selected ? Colors.white : const Color(0xFF241A2F),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        );
      }).toList(),
    );
  }

  Color _colorForMood(Mood mood) {
    return switch (mood) {
      Mood.energetic => const Color(0xFF7C3AED),
      Mood.happy => const Color(0xFFFF4D9D),
      Mood.calm => const Color(0xFF16A085),
      Mood.stressed => const Color(0xFFE11D48),
      Mood.focused => const Color(0xFF2563EB),
      Mood.tired => const Color(0xFF64748B),
    };
  }

  IconData _iconForMood(Mood mood) {
    return switch (mood) {
      Mood.energetic => Icons.bolt_rounded,
      Mood.happy => Icons.sentiment_satisfied_alt_rounded,
      Mood.calm => Icons.spa_outlined,
      Mood.stressed => Icons.self_improvement_rounded,
      Mood.focused => Icons.psychology_alt_outlined,
      Mood.tired => Icons.bedtime_outlined,
    };
  }
}
