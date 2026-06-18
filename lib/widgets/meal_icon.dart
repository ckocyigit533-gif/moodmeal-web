import 'package:flutter/material.dart';

class MealIcon extends StatelessWidget {
  const MealIcon({
    required this.iconName,
    this.size = 56,
    super.key,
  });

  final String iconName;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF4D9D), Color(0xFFFF8A3D)],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(_iconData(iconName), color: Colors.white, size: size * 0.46),
    );
  }

  IconData _iconData(String name) {
    return switch (name) {
      'bolt' => Icons.bolt_rounded,
      'pasta' => Icons.ramen_dining_rounded,
      'smile' => Icons.sentiment_satisfied_alt_rounded,
      'burger' => Icons.lunch_dining_rounded,
      'leaf' => Icons.eco_outlined,
      'moon' => Icons.nightlight_round,
      'soup' => Icons.soup_kitchen_rounded,
      'brain' => Icons.psychology_alt_outlined,
      _ => Icons.restaurant_rounded,
    };
  }
}
