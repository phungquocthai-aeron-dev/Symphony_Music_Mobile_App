import '../../models/category.dart';

class CategoryManager {
  final List<Category> _categories = [
    Category(categoryId: 1, categoryName: 'Pop'),
    Category(categoryId: 2, categoryName: 'Remix'),
    Category(categoryId: 3, categoryName: 'US-UK'),
    Category(categoryId: 4, categoryName: 'Nhạc Trữ Tình'),
    Category(categoryId: 5, categoryName: 'Cổ Phong'),
    Category(categoryId: 6, categoryName: 'Ballad'),
    Category(categoryId: 7, categoryName: 'Rap'),
    Category(categoryId: 8, categoryName: 'EDM'),
    Category(categoryId: 9, categoryName: 'Rock'),
    Category(categoryId: 10, categoryName: 'Dân Ca'),
    Category(categoryId: 11, categoryName: 'Cổ Trang'),
  ];

  List<Category> get categories => [..._categories];

  Category? findById(int categoryId) {
    return _categories.firstWhere(
      (category) => category.categoryId == categoryId,
      orElse: () => throw Exception("Không tìm thấy chủ đề và thể loại"),
    );
  }
}
