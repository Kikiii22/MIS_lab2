import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class ApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  static Future<List<Category>> loadCategories() async {
    final url = Uri.parse('$_baseUrl/categories.php');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['categories'] as List)
          .map((e) => Category.fromJson(e))
          .toList();
    } else {
      return [];
    }
  }

  static Future<List<Meal>> loadMealsByCategory(String category) async {
    final url = Uri.parse('$_baseUrl/filter.php?c=$category');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['meals'] == null) return [];
      return (data['meals'] as List)
          .map((json) => Meal.fromJson(json))
          .toList();
    } else {
      return [];
    }
  }

  static Future<List<Meal>> searchMeals(String category) async {
    final url = Uri.parse('$_baseUrl/search.php?s=$category');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['meals'] == null) return [];
        return (data['meals'] as List)
            .map((e) => Meal.fromDetailJson(e))
            .toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  static Future<Meal> loadMealDetail(String id) async {
    final url = Uri.parse('$_baseUrl/lookup.php?i=$id');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['meals'] == null || data['meals'].isEmpty) {
        throw Exception('No meal details found');
      }

      return Meal.fromDetailJson(data['meals'][0]);
    }

    throw Exception('Failed to load meal detail');
  }

  static Future<Meal> loadRandomMeal() async {
    final url = Uri.parse('$_baseUrl/random.php');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['meals'] == null || data['meals'].isEmpty) {
        throw Exception('No random meal returned');
      }
      return Meal.fromDetailJson(data['meals'][0]);
    }
    throw Exception('Failed to load random meal');
  }
}
