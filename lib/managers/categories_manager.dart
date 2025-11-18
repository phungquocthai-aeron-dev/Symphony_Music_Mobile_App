import 'package:flutter/foundation.dart' hide Category;
import '../../models/category.dart';
import '../services/categories_service.dart';

class CategoriesManager with ChangeNotifier {
  final CategoriesService _categoriesService = CategoriesService();
  List<Category> _categories = [];

  List<Category> get categories => [..._categories];
  int get categoryCount => _categories.length;

  Future<void> fetchCategories() async {
    _categories = await _categoriesService.fetchCategories();
    notifyListeners();
  }

  Future<void> addCategory(Category category) async {
    final newCategory = await _categoriesService.addCategory(category);
    if (newCategory != null) {
      _categories.add(newCategory);
      notifyListeners();
    }
  }

  Future<void> updateCategory(Category category) async {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index >= 0) {
      final updatedCategory = await _categoriesService.updateCategory(category);
      if (updatedCategory != null) {
        _categories[index] = updatedCategory;
        notifyListeners();
      }
    }
  }

  Future<void> deleteCategory(String id) async {
    final index = _categories.indexWhere((c) => c.id == id);
    if (index >= 0 && await _categoriesService.deleteCategory(id)) {
      _categories.removeAt(index);
      notifyListeners();
    }
  }

  Category? findById(int id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  String? getCategoryNameById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id).categoryName;
    } catch (e) {
      return null;
    }
  }

  List<Category> findByName(String name) {
    return _categories
        .where((c) => c.categoryName.toLowerCase().contains(name.toLowerCase()))
        .toList();
  }
}
