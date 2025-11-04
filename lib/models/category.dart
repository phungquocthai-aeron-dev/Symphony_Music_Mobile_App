class Category {
  final String? id;
  final String categoryName;

  Category({this.id, required this.categoryName});

  Map<String, dynamic> toJson() => {'category_name': categoryName};

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(id: json['id'], categoryName: json['category_name'] ?? '');
  }
}
