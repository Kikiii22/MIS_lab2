import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api.dart';
import '../widgets/card_meal.dart';
import 'meal_details_screen.dart';

class MealsScreen extends StatefulWidget {
  static const String routeName = '/meals';

  const MealsScreen({super.key});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  late String category;
  List<Meal> _meals = [];
  bool _isLoading = true;
  String _errorMessage = '';
  final TextEditingController _searchController = TextEditingController();

  final Color _mainPink = const Color(0xFFFF6F91);
  final Color _lightPink = const Color(0xFFFFC1CC);
  final Color _bgPink = const Color(0xFFFFEEF4);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      category = args;
      _loadMeals(category);
      _searchController.addListener(_onSearchChanged);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    _loadMeals(category, searchQuery: query.isEmpty ? null : query);
  }

  Future<void> _loadMeals(String category, {String? searchQuery}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final meals = searchQuery == null
          ? await ApiService.loadMealsByCategory(category)
          : await ApiService.searchMeals(searchQuery);
      setState(() => _meals = meals);
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load meals';
        _meals = [];
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToMealDetail(String idMeal) {
    Navigator.pushNamed(context, MealDetailScreen.routeName, arguments: idMeal);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPink,
      appBar: AppBar(
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_mainPink, _bgPink],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          centerTitle: true,
        title: Text(
          '$category Meals',
          style: TextStyle(fontWeight: FontWeight.bold, color: _bgPink),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.set_meal, color: Color(0xFFFF6F91)),
            tooltip: 'Random Recipe',
            onPressed: () async {
              try {
                final randomMeal = await ApiService.loadRandomMeal();
                if (!context.mounted) return;
                Navigator.pushNamed(
                  context,
                  MealDetailScreen.routeName,
                  arguments: randomMeal.idMeal,
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Failed to load random meal')),
                );
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 10.0,
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search meals...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: _lightPink),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: _mainPink, width: 2),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator(color: _mainPink))
                  : _errorMessage.isNotEmpty
                  ? Center(
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.red),
                      ),
                    )
                  : _meals.isEmpty
                  ? Center(
                      child: Text(
                        _searchController.text.isEmpty
                            ? 'No meals found'
                            : 'No meals for "${_searchController.text}"',
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 3 / 4,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                      itemCount: _meals.length,
                      itemBuilder: (context, index) {
                        final meal = _meals[index];
                        return InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _navigateToMealDetail(meal.idMeal),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: _lightPink.withOpacity(0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: MealCard(meal: meal),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
