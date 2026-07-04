class Category {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? image;
  final String? parentCategory;
  final bool isActive;
  final int order;
  final List<String> subcategories;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.image,
    this.parentCategory,
    required this.isActive,
    required this.order,
    required this.subcategories,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id'],
      name: json['name'],
      slug: json['slug'],
      description: json['description'],
      image: json['image'],
      parentCategory: json['parentCategory'],
      isActive: json['isActive'] ?? true,
      order: json['order'] ?? 0,
      subcategories: (json['subcategories'] as List?)?.map((s) => s.toString()).toList() ?? [],
    );
  }
}