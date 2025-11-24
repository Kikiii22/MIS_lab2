import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal.dart';
import '../services/api.dart';

class MealDetailScreen extends StatefulWidget {
  static const String routeName = '/details_by_meal';

  const MealDetailScreen({super.key});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late String idMeal;
  Meal? _meal;
  bool _isLoading = true;
  String _errorMessage = '';

  final Color _mainPink = const Color(0xFFFF6F91);
  final Color _lightPink = const Color(0xFFFFC1CC);
  final Color _bgPink = const Color(0xFFFFEEF4);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      idMeal = args;
      _fetchMealDetail();
    }
  }

  Future<void> _fetchMealDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final meal = await ApiService.loadMealDetail(idMeal);
      setState(() {
        _meal = meal;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load meal';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _launchYoutube(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not launch YouTube')));
    }
  }

  Widget _buildIngredientsList(List<String> ingredients) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: ingredients.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: _lightPink,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              const Text('🌸 ', style: TextStyle(fontSize: 18)),
              Expanded(
                child: Text(
                  ingredients[index],
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: _mainPink));
    }
    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Text(
          _errorMessage,
          style: const TextStyle(color: Colors.red),
          textAlign: TextAlign.center,
        ),
      );
    }
    if (_meal == null) return const Center(child: Text('Meal not found'));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: Image.network(
              _meal!.strMealThumb,
              width: double.infinity,
              height: 240,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 240,
                color: Colors.grey[300],
                child: const Center(
                  child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _meal!.strMeal,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: _lightPink.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Instructions',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  _meal!.strInstructions ?? '',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (_meal!.ingredients!.isNotEmpty) ...[
            const Text(
              'Ingredients',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildIngredientsList(_meal!.ingredients!),
          ],
          const SizedBox(height: 24),
          if (_meal!.strYoutube != null && _meal!.strYoutube!.trim().isNotEmpty)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _launchYoutube(_meal!.strYoutube!),
                icon: const Icon(Icons.play_circle),
                label: const Text(
                  'Watch on YouTube',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _mainPink,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPink,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_mainPink, _lightPink],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Text(
          _meal?.strMeal ?? 'Meal Detail',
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
      body: SafeArea(child: _buildContent()),
    );
  }
}
