import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moodmeal/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpMoodMeal(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1200));
    await tester.pumpWidget(const MoodMealApp());
    await tester.pumpAndSettle();
  }

  testWidgets('mood selection updates meal results', (tester) async {
    await pumpMoodMeal(tester);

    expect(find.text('MoodMeal Web'), findsOneWidget);
    expect(find.textContaining('Enerjik'), findsWidgets);
    expect(find.textContaining('Biberli Enerji'), findsWidgets);

    await tester.tap(find.text('Mutlu').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Mutlu'), findsWidgets);
    expect(find.text('Muzlu Mutluluk Pancake'), findsWidgets);
  });

  testWidgets('search filters result list', (tester) async {
    await pumpMoodMeal(tester);

    await tester.enterText(find.byType(TextField), 'makarna');
    await tester.pumpAndSettle();

    expect(find.text('Sunrise Protein Makarna'), findsWidgets);
    expect(find.text('Renkli Biberli Enerji Kasesi'), findsNothing);
  });

  testWidgets('stored favorites are loaded', (tester) async {
    SharedPreferences.setMockInitialValues({
      'favorite_meal_ids': ['energy-pepper-bowl'],
    });

    await pumpMoodMeal(tester);

    expect(find.text('Favorilerin'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_rounded), findsWidgets);
  });

  testWidgets('meal card opens detail screen', (tester) async {
    await pumpMoodMeal(tester);

    await tester.tap(find.textContaining('Biberli Enerji').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Tarif'), findsOneWidget);
    expect(find.text('Malzemeler'), findsOneWidget);
    expect(find.textContaining('Haz'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
  });

  testWidgets('weekly planner creates shopping list', (tester) async {
    await pumpMoodMeal(tester);

    expect(find.text('Haftalık plan'), findsOneWidget);
    expect(find.text('Alışveriş listesi'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sunrise Protein Makarna').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Tam'), findsWidgets);
    expect(find.text('Cherry domates'), findsOneWidget);
  });

  testWidgets('smart recommendation can be added to empty day', (tester) async {
    await pumpMoodMeal(tester);

    expect(find.text('Akıllı öneri'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.event_available_rounded));
    await tester.pumpAndSettle();

    expect(find.textContaining('1'), findsWidgets);
    expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
  });
}
