import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/local_meals.dart';
import '../models/meal.dart';
import '../services/favorites_store.dart';
import '../services/meal_plan_store.dart';
import '../widgets/meal_card.dart';
import '../widgets/mood_selector.dart';
import 'meal_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _favoritesStore = FavoritesStore();
  final _mealPlanStore = MealPlanStore();
  final _searchController = TextEditingController();

  Mood _selectedMood = Mood.energetic;
  Set<String> _favoriteIds = {};
  Map<String, String> _mealPlanIds = {};
  String _query = '';
  String _category = 'Tümü';
  int? _maxDurationMinutes;
  bool _favoritesOnly = false;

  static const _weekDays = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _loadMealPlan();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    final favoriteIds = await _favoritesStore.loadFavorites();
    if (!mounted) return;
    setState(() => _favoriteIds = favoriteIds);
  }

  Future<void> _loadMealPlan() async {
    final mealPlanIds = await _mealPlanStore.loadPlan();
    if (!mounted) return;
    setState(() => _mealPlanIds = mealPlanIds);
  }

  Future<void> _setFavorite(String mealId, bool isFavorite) async {
    final nextFavorites = {..._favoriteIds};
    if (isFavorite) {
      nextFavorites.add(mealId);
    } else {
      nextFavorites.remove(mealId);
    }

    setState(() => _favoriteIds = nextFavorites);
    await _favoritesStore.saveFavorites(nextFavorites);
  }

  Future<void> _setPlannedMeal(String day, String? mealId) async {
    final nextPlan = {..._mealPlanIds};
    if (mealId == null) {
      nextPlan.remove(day);
    } else {
      nextPlan[day] = mealId;
    }

    setState(() => _mealPlanIds = nextPlan);
    await _mealPlanStore.savePlan(nextPlan);
  }

  @override
  Widget build(BuildContext context) {
    final favoriteMeals = localMeals.where((meal) => _favoriteIds.contains(meal.id)).toList();
    final categories = ['Tümü', ...localMeals.map((meal) => meal.category).toSet().toList()..sort()];
    final meals = localMeals.where(_matchesFilters).toList();

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 980;
            if (isWide) {
              return Row(
                children: [
                  SizedBox(
                    width: 430,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFFBFF),
                        border: Border(right: BorderSide(color: Color(0xFFEFE6F4))),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
                        child: _ControlColumn(
                          favoriteMeals: favoriteMeals,
                          selectedMood: _selectedMood,
                          searchController: _searchController,
                          categories: categories,
                          selectedCategory: _category,
                          maxDurationMinutes: _maxDurationMinutes,
                          favoritesOnly: _favoritesOnly,
                          onMealTap: _openMealDetail,
                          onMoodChanged: (mood) => setState(() => _selectedMood = mood),
                          onSearchChanged: (value) => setState(() => _query = value),
                          onSearchClear: _clearSearch,
                          onCategoryChanged: (category) => setState(() => _category = category),
                          onDurationChanged: (duration) => setState(() => _maxDurationMinutes = duration),
                          onFavoritesOnlyChanged: (value) => setState(() => _favoritesOnly = value),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _ResultsWorkspace(
                      meals: meals,
                      plannedMealIds: _mealPlanIds,
                      weekDays: _weekDays,
                      favoriteCount: favoriteMeals.length,
                      selectedMood: _selectedMood,
                      isWide: true,
                      isFavorite: (meal) => _favoriteIds.contains(meal.id),
                      onMealTap: _openMealDetail,
                      onFavoriteToggle: (meal) => _setFavorite(meal.id, !_favoriteIds.contains(meal.id)),
                      onPlannedMealChanged: _setPlannedMeal,
                    ),
                  ),
                ],
              );
            }

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                    child: _ControlColumn(
                      favoriteMeals: favoriteMeals,
                      selectedMood: _selectedMood,
                      searchController: _searchController,
                      categories: categories,
                      selectedCategory: _category,
                      maxDurationMinutes: _maxDurationMinutes,
                      favoritesOnly: _favoritesOnly,
                      onMealTap: _openMealDetail,
                      onMoodChanged: (mood) => setState(() => _selectedMood = mood),
                      onSearchChanged: (value) => setState(() => _query = value),
                      onSearchClear: _clearSearch,
                      onCategoryChanged: (category) => setState(() => _category = category),
                      onDurationChanged: (duration) => setState(() => _maxDurationMinutes = duration),
                      onFavoritesOnlyChanged: (value) => setState(() => _favoritesOnly = value),
                    ),
                  ),
                ),
                ..._resultSlivers(meals: meals, isWide: false),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                    child: _PlannerPanel(
                      plannedMealIds: _mealPlanIds,
                      weekDays: _weekDays,
                      onPlannedMealChanged: _setPlannedMeal,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _resultSlivers({required List<Meal> meals, required bool isWide}) {
    if (meals.isEmpty) {
      return [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: _EmptyState(),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        sliver: SliverList.separated(
          itemCount: meals.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final meal = meals[index];
            return MealCard(
              meal: meal,
              isFavorite: _favoriteIds.contains(meal.id),
              onFavoriteToggle: () => _setFavorite(meal.id, !_favoriteIds.contains(meal.id)),
              onTap: () => _openMealDetail(meal),
            );
          },
        ),
      ),
    ];
  }

  bool _matchesFilters(Meal meal) {
    final query = _query.trim().toLowerCase();
    final searchableText = [
      meal.name,
      meal.description,
      meal.category,
      ...meal.ingredients,
    ].join(' ').toLowerCase();

    return meal.mood == _selectedMood &&
        (_category == 'Tümü' || meal.category == _category) &&
        (_maxDurationMinutes == null || meal.durationMinutes <= _maxDurationMinutes!) &&
        (!_favoritesOnly || _favoriteIds.contains(meal.id)) &&
        (query.isEmpty || searchableText.contains(query));
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _openMealDetail(Meal meal) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MealDetailScreen(
          meal: meal,
          isFavorite: _favoriteIds.contains(meal.id),
          onFavoriteChanged: (isFavorite) => _setFavorite(meal.id, isFavorite),
        ),
      ),
    );
  }
}

class _ControlColumn extends StatelessWidget {
  const _ControlColumn({
    required this.favoriteMeals,
    required this.selectedMood,
    required this.searchController,
    required this.categories,
    required this.selectedCategory,
    required this.maxDurationMinutes,
    required this.favoritesOnly,
    required this.onMealTap,
    required this.onMoodChanged,
    required this.onSearchChanged,
    required this.onSearchClear,
    required this.onCategoryChanged,
    required this.onDurationChanged,
    required this.onFavoritesOnlyChanged,
  });

  final List<Meal> favoriteMeals;
  final Mood selectedMood;
  final TextEditingController searchController;
  final List<String> categories;
  final String selectedCategory;
  final int? maxDurationMinutes;
  final bool favoritesOnly;
  final ValueChanged<Meal> onMealTap;
  final ValueChanged<Mood> onMoodChanged;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchClear;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<int?> onDurationChanged;
  final ValueChanged<bool> onFavoritesOnlyChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Header(),
        const SizedBox(height: 18),
        const _HeroScene(),
        const SizedBox(height: 22),
        if (favoriteMeals.isNotEmpty) ...[
          _FavoriteSection(meals: favoriteMeals, onMealTap: onMealTap),
          const SizedBox(height: 22),
        ],
        Text(
          'Bugün nasıl hissediyorsun?',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: const Color(0xFF241A2F),
              ),
        ),
        const SizedBox(height: 12),
        MoodSelector(selectedMood: selectedMood, onMoodChanged: onMoodChanged),
        const SizedBox(height: 16),
        _SearchField(
          controller: searchController,
          onChanged: onSearchChanged,
          onClear: onSearchClear,
        ),
        const SizedBox(height: 12),
        _FilterPanel(
          categories: categories,
          selectedCategory: selectedCategory,
          maxDurationMinutes: maxDurationMinutes,
          favoritesOnly: favoritesOnly,
          onCategoryChanged: onCategoryChanged,
          onDurationChanged: onDurationChanged,
          onFavoritesOnlyChanged: onFavoritesOnlyChanged,
        ),
      ],
    );
  }
}

class _ResultsWorkspace extends StatelessWidget {
  const _ResultsWorkspace({
    required this.meals,
    required this.plannedMealIds,
    required this.weekDays,
    required this.favoriteCount,
    required this.selectedMood,
    required this.isWide,
    required this.isFavorite,
    required this.onMealTap,
    required this.onFavoriteToggle,
    required this.onPlannedMealChanged,
  });

  final List<Meal> meals;
  final Map<String, String> plannedMealIds;
  final List<String> weekDays;
  final int favoriteCount;
  final Mood selectedMood;
  final bool isWide;
  final bool Function(Meal meal) isFavorite;
  final ValueChanged<Meal> onMealTap;
  final ValueChanged<Meal> onFavoriteToggle;
  final void Function(String day, String? mealId) onPlannedMealChanged;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${selectedMood.label} sonuçları',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF241A2F),
                      ),
                ),
                const SizedBox(height: 14),
                _InsightPanel(
                  resultCount: meals.length,
                  favoriteCount: favoriteCount,
                  fastCount: meals.where((meal) => meal.durationMinutes <= 20).length,
                ),
                const SizedBox(height: 16),
                _SmartRecommendationPanel(
                  meals: meals,
                  selectedMood: selectedMood,
                  weekDays: weekDays,
                  plannedMealIds: plannedMealIds,
                  isFavorite: isFavorite,
                  onMealTap: onMealTap,
                  onPlannedMealChanged: onPlannedMealChanged,
                ),
                const SizedBox(height: 16),
                _PlannerPanel(
                  plannedMealIds: plannedMealIds,
                  weekDays: weekDays,
                  onPlannedMealChanged: onPlannedMealChanged,
                ),
              ],
            ),
          ),
        ),
        if (meals.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(28, 12, 28, 28),
              child: _EmptyState(),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(28, 14, 28, 32),
            sliver: SliverGrid.builder(
              itemCount: meals.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 430,
                mainAxisExtent: 180,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
              ),
              itemBuilder: (context, index) {
                final meal = meals[index];
                return MealCard(
                  meal: meal,
                  isFavorite: isFavorite(meal),
                  onFavoriteToggle: () => onFavoriteToggle(meal),
                  onTap: () => onMealTap(meal),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _InsightPanel extends StatelessWidget {
  const _InsightPanel({
    required this.resultCount,
    required this.favoriteCount,
    required this.fastCount,
  });

  final int resultCount;
  final int favoriteCount;
  final int fastCount;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _InsightCard(icon: Icons.restaurant_menu_rounded, label: 'Sonuç', value: '$resultCount'),
        _InsightCard(icon: Icons.favorite_rounded, label: 'Favori', value: '$favoriteCount'),
        _InsightCard(icon: Icons.timer_outlined, label: 'Hızlı', value: '$fastCount'),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEFE6F4)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF7C3AED)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              Text(label, style: const TextStyle(color: Color(0xFF6C6175), fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmartRecommendationPanel extends StatelessWidget {
  const _SmartRecommendationPanel({
    required this.meals,
    required this.selectedMood,
    required this.weekDays,
    required this.plannedMealIds,
    required this.isFavorite,
    required this.onMealTap,
    required this.onPlannedMealChanged,
  });

  final List<Meal> meals;
  final Mood selectedMood;
  final List<String> weekDays;
  final Map<String, String> plannedMealIds;
  final bool Function(Meal meal) isFavorite;
  final ValueChanged<Meal> onMealTap;
  final void Function(String day, String? mealId) onPlannedMealChanged;

  @override
  Widget build(BuildContext context) {
    final recommendation = _bestMeal();
    final emptyDay = _firstEmptyDay();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F0FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFDCCBFF)),
      ),
      child: recommendation == null
          ? const Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: Color(0xFF7C3AED)),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Akıllı öneri için filtreleri biraz genişlet.',
                    style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF3C2B48)),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFF7C3AED),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Akıllı öneri',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF241A2F),
                                ),
                          ),
                          Text(
                            '${selectedMood.label} ruh hali, süre ve favori sinyallerine göre seçildi.',
                            style: const TextStyle(color: Color(0xFF6C6175), fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  recommendation.name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF241A2F),
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ScorePill(icon: Icons.speed_rounded, label: '${_scoreFor(recommendation)} puan'),
                    _ScorePill(icon: Icons.schedule_rounded, label: '${recommendation.durationMinutes} dk'),
                    if (isFavorite(recommendation)) const _ScorePill(icon: Icons.favorite_rounded, label: 'Favori'),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: () => onMealTap(recommendation),
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: const Text('Detayı aç'),
                    ),
                    OutlinedButton.icon(
                      onPressed: emptyDay == null ? null : () => onPlannedMealChanged(emptyDay, recommendation.id),
                      icon: const Icon(Icons.event_available_rounded),
                      label: Text(emptyDay == null ? 'Plan dolu' : '$emptyDay gününe ekle'),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Meal? _bestMeal() {
    if (meals.isEmpty) return null;
    final ranked = [...meals]..sort((a, b) => _scoreFor(b).compareTo(_scoreFor(a)));
    return ranked.first;
  }

  int _scoreFor(Meal meal) {
    var score = 70;
    if (meal.durationMinutes <= 20) score += 12;
    if (isFavorite(meal)) score += 10;
    score += (30 - meal.durationMinutes).clamp(0, 10);
    return score.clamp(0, 100);
  }

  String? _firstEmptyDay() {
    for (final day in weekDays) {
      if (!plannedMealIds.containsKey(day)) return day;
    }
    return null;
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFDCCBFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF7C3AED)),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _PlannerPanel extends StatelessWidget {
  const _PlannerPanel({
    required this.plannedMealIds,
    required this.weekDays,
    required this.onPlannedMealChanged,
  });

  final Map<String, String> plannedMealIds;
  final List<String> weekDays;
  final void Function(String day, String? mealId) onPlannedMealChanged;

  @override
  Widget build(BuildContext context) {
    final plannedMeals = [
      for (final mealId in plannedMealIds.values)
        if (_mealById(mealId) != null) _mealById(mealId)!,
    ];
    final shoppingItems = plannedMeals.expand((meal) => meal.ingredients).toSet().toList()..sort();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEFE6F4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F0FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.calendar_month_rounded, color: Color(0xFF7C3AED)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Haftalık plan',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF241A2F),
                          ),
                    ),
                    Text(
                      '${plannedMeals.length} gün planlandı',
                      style: const TextStyle(color: Color(0xFF6C6175), fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth >= 720 ? (constraints.maxWidth - 16) / 2 : constraints.maxWidth;
              return Wrap(
                spacing: 16,
                runSpacing: 12,
                children: [
                  for (final day in weekDays)
                    SizedBox(
                      width: itemWidth,
                      child: _DayPlannerRow(
                        day: day,
                        selectedMealId: plannedMealIds[day],
                        onChanged: (mealId) => onPlannedMealChanged(day, mealId),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          _ShoppingList(items: shoppingItems),
        ],
      ),
    );
  }

  Meal? _mealById(String mealId) {
    for (final meal in localMeals) {
      if (meal.id == mealId) return meal;
    }
    return null;
  }
}

class _DayPlannerRow extends StatelessWidget {
  const _DayPlannerRow({
    required this.day,
    required this.selectedMealId,
    required this.onChanged,
  });

  final String day;
  final String? selectedMealId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final value = localMeals.any((meal) => meal.id == selectedMealId) ? selectedMealId : null;

    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(
            day,
            style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF241A2F)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: value,
            isExpanded: true,
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: const Color(0xFFFFFBFF),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE9DFEF)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE9DFEF)),
              ),
            ),
            hint: const Text('Tarif seç'),
            items: [
              for (final meal in localMeals)
                DropdownMenuItem(
                  value: meal.id,
                  child: Text(meal.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: onChanged,
          ),
        ),
        if (value != null) ...[
          const SizedBox(width: 6),
          IconButton(
            tooltip: '$day planını temizle',
            onPressed: () => onChanged(null),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ],
    );
  }
}

class _ShoppingList extends StatelessWidget {
  const _ShoppingList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EE),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFD7A8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shopping_basket_outlined, color: Color(0xFFFF8A3D)),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                'Alışveriş listesi',
                style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF241A2F)),
                ),
              ),
              if (items.isNotEmpty)
                TextButton.icon(
                  onPressed: () => _copyItems(context),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Kopyala'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (items.isEmpty)
            const Text(
              'Haftalık plana tarif eklediğinde malzemeler burada otomatik toplanır.',
              style: TextStyle(color: Color(0xFF6C6175), fontWeight: FontWeight.w700),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in items)
                  Chip(
                    label: Text(item),
                    avatar: const Icon(Icons.check_rounded, size: 18),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFFFD7A8)),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _copyItems(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: items.join('\n')));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Alışveriş listesi kopyalandı')),
    );
  }
}

class _FavoriteSection extends StatelessWidget {
  const _FavoriteSection({
    required this.meals,
    required this.onMealTap,
  });

  final List<Meal> meals;
  final ValueChanged<Meal> onMealTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Favorilerin',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: const Color(0xFF241A2F),
              ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: meals.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final meal = meals[index];
              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => onMealTap(meal),
                child: Container(
                  width: 210,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F7),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFFC2DD)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.favorite_rounded, color: Color(0xFFFF4D9D), size: 18),
                      Text(
                        meal.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF241A2F)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Yemek, malzeme veya kategori ara',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Aramayı temizle',
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE9DFEF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE9DFEF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 1.4),
        ),
      ),
    );
  }
}

class _FilterPanel extends StatelessWidget {
  const _FilterPanel({
    required this.categories,
    required this.selectedCategory,
    required this.maxDurationMinutes,
    required this.favoritesOnly,
    required this.onCategoryChanged,
    required this.onDurationChanged,
    required this.onFavoritesOnlyChanged,
  });

  final List<String> categories;
  final String selectedCategory;
  final int? maxDurationMinutes;
  final bool favoritesOnly;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<int?> onDurationChanged;
  final ValueChanged<bool> onFavoritesOnlyChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              label: const Text('Favoriler'),
              avatar: const Icon(Icons.favorite_rounded, size: 18),
              selected: favoritesOnly,
              onSelected: onFavoritesOnlyChanged,
            ),
            FilterChip(
              label: const Text('20 dk altı'),
              avatar: const Icon(Icons.timer_outlined, size: 18),
              selected: maxDurationMinutes == 20,
              onSelected: (selected) => onDurationChanged(selected ? 20 : null),
            ),
            FilterChip(
              label: const Text('30 dk altı'),
              avatar: const Icon(Icons.schedule_rounded, size: 18),
              selected: maxDurationMinutes == 30,
              onSelected: (selected) => onDurationChanged(selected ? 30 : null),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              return ChoiceChip(
                label: Text(category),
                selected: selectedCategory == category,
                onSelected: (_) => onCategoryChanged(category),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEFE6F4)),
      ),
      child: const Row(
        children: [
          Icon(Icons.manage_search_rounded, color: Color(0xFF7C3AED)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Bu filtrelerle eşleşen tarif yok. Aramayı veya filtreleri biraz gevşet.',
              style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF6C6175)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF7C3AED),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.restaurant_menu_rounded, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MoodMeal Web',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF241A2F),
                    ),
              ),
              Text(
                'Ruh haline göre akıllı yemek paneli',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF6C6175),
                    ),
              ),
            ],
          ),
        ),
        const Icon(Icons.emoji_events_outlined, color: Color(0xFFFF8A3D)),
      ],
    );
  }
}

class _HeroScene extends StatelessWidget {
  const _HeroScene();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 230,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.18),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/moodmeal_hero.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const _GeneratedHeroFallback(),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.black.withValues(alpha: 0.08),
                  Colors.black.withValues(alpha: 0.34),
                ],
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 18,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    'Web panelinden\nsofranı planla.',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          height: 1.05,
                        ),
                  ),
                ),
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                  ),
                  child: const Icon(Icons.dashboard_customize_rounded, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GeneratedHeroFallback extends StatelessWidget {
  const _GeneratedHeroFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF6D28D9),
            Color(0xFFFF4D9D),
            Color(0xFFFF8A3D),
          ],
        ),
      ),
      child: Stack(
        children: [
          const Positioned(top: 18, right: 20, child: _ShelfAward()),
          Positioned(
            left: 22,
            bottom: 28,
            right: 20,
            child: Container(
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF8B5A2B),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const Positioned(left: 40, bottom: 76, child: _IngredientBubble(label: 'Biber', icon: Icons.eco_outlined)),
          const Positioned(left: 122, bottom: 86, child: _IngredientBubble(label: 'Muz', icon: Icons.local_dining_rounded)),
          const Positioned(right: 72, bottom: 82, child: _SteamPot()),
          const Positioned(left: 28, top: 28, child: _FloatingMood(label: 'Enerjik', icon: Icons.bolt_rounded)),
          const Positioned(left: 128, top: 52, child: _FloatingMood(label: 'Mutlu', icon: Icons.sentiment_satisfied_alt_rounded)),
          const Positioned(right: 26, top: 86, child: _FloatingMood(label: 'Sakin', icon: Icons.spa_outlined)),
        ],
      ),
    );
  }
}

class _ShelfAward extends StatelessWidget {
  const _ShelfAward();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD166), size: 32),
    );
  }
}

class _IngredientBubble extends StatelessWidget {
  const _IngredientBubble({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF7C3AED)),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _FloatingMood extends StatelessWidget {
  const _FloatingMood({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _SteamPot extends StatelessWidget {
  const _SteamPot();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      height: 88,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            top: 0,
            child: Icon(Icons.air_rounded, size: 42, color: Colors.white.withValues(alpha: 0.78)),
          ),
          Container(
            width: 70,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFF241A2F),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: const Icon(Icons.soup_kitchen_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
