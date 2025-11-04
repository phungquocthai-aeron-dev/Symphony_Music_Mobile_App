import '../models/category.dart';
import '../utils/pocketbase_client.dart';

class CategoriesService {
  Future<List<Category>> fetchCategories() async {
    final List<Category> categories = [];
    try {
      final pb = await getPocketbaseInstance();
      final records = await pb.collection('categories').getFullList();

      for (final record in records) {
        categories.add(Category.fromJson(record.toJson()));
      }

      return categories;
    } catch (error) {
      print('Error fetching categories: $error');
      return categories;
    }
  }

  Future<Category?> addCategory(Category category) async {
    try {
      final pb = await getPocketbaseInstance();
      final record = await pb
          .collection('categories')
          .create(body: category.toJson());
      return Category.fromJson(record.toJson());
    } catch (error) {
      print('Error adding category: $error');
      return null;
    }
  }

  Future<Category?> updateCategory(Category category) async {
    try {
      final pb = await getPocketbaseInstance();
      final record = await pb
          .collection('categories')
          .update(category.id!, body: category.toJson());
      return Category.fromJson(record.toJson());
    } catch (error) {
      print('Error updating category: $error');
      return null;
    }
  }

  Future<bool> deleteCategory(String id) async {
    try {
      final pb = await getPocketbaseInstance();
      await pb.collection('categories').delete(id);
      return true;
    } catch (error) {
      print('Error deleting category: $error');
      return false;
    }
  }
}
