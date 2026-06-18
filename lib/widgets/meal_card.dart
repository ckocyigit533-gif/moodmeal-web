import 'package:flutter/material.dart';

import '../models/meal.dart';
import 'meal_icon.dart';

class MealCard extends StatelessWidget {
  const MealCard({
    required this.meal,
    required this.onTap,
    this.isFavorite = false,
    this.onFavoriteToggle,
    super.key,
  });

  final Meal meal;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEFE6F4)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF241A2F).withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
            color: Colors.white,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MealIcon(iconName: meal.icon),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            meal.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF241A2F),
                                ),
                          ),
                        ),
                        if (onFavoriteToggle != null) ...[
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: isFavorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
                            visualDensity: VisualDensity.compact,
                            onPressed: onFavoriteToggle,
                            icon: Icon(
                              isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              color: const Color(0xFFFF4D9D),
                            ),
                          ),
                        ],
                        const Icon(Icons.chevron_right_rounded, color: Color(0xFF8A7B93)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      meal.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFF6C6175),
                            height: 1.25,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MiniMeta(icon: Icons.schedule_rounded, label: '${meal.durationMinutes} dk'),
                        _MiniMeta(icon: Icons.local_fire_department_outlined, label: meal.category),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniMeta extends StatelessWidget {
  const _MiniMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: const Color(0xFFFF8A3D)),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: const Color(0xFF6C6175),
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}
