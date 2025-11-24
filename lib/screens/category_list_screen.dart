import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/api.dart';
import '../widgets/card_category.dart';
import '../screens/meal_list_screen.dart';
import 'meal_details_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<Category> _categories = [];
  List<Category> _filteredCategories = [];
  bool _isLoading = true;
  String _errorMessage = '';
  final TextEditingController _searchController = TextEditingController();

  final Color _mainPink = const Color(0xFFFF6F91);
  final Color _bgPink = const Color(0xFFFFEEF4);

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _searchController.addListener(_filterCategories);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterCategories() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCategories = _categories
          .where((c) => c.strCategory.toLowerCase().contains(query))
          .toList();
    });
  }

  Future<void> _fetchCategories() async {
    try {
      final categories = await ApiService.loadCategories();
      setState(() {
        _categories = categories;
        _filteredCategories = categories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load categories';
        _isLoading = false;
      });
    }
  }

  void _navigateToMeals(String category) {
    Navigator.pushNamed(context, MealsScreen.routeName, arguments: category);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        title: Text(
         'Meal App',
          style: TextStyle(fontWeight: FontWeight.bold, color: _bgPink),
        ),
        centerTitle: true,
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
      body: Column(
        children: [
          // SEARCH
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search category...',
                prefixIcon: Icon(Icons.search, color: _mainPink),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),

          // CONTENT
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: _mainPink))
                : _errorMessage.isNotEmpty
                ? Center(child: Text(_errorMessage))
                : _filteredCategories.isEmpty
                ? const Center(child: Text('No categories found'))
                : ListView.builder(
                    itemCount: _filteredCategories.length,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemBuilder: (context, index) {
                      final category = _filteredCategories[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: GestureDetector(
                          onTap: () => _navigateToMeals(category.strCategory),
                          child: CategoryCard(category: category),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
