class CategoryModel {
  final String slug;
  final String name;
  final String url;

  /// dummyjson has no category images, so we use the thumbnail
  /// of the first product that belongs to the category.
  final String imageUrl;

  CategoryModel({
    required this.slug,
    required this.name,
    required this.url,
    this.imageUrl = '',
  });

  factory CategoryModel.fromJson(
    Map<String, dynamic> json, {
    String imageUrl = '',
  }) {
    return CategoryModel(
      slug: json['slug'] ?? '',
      name: json['name'] ?? '',
      url: json['url'] ?? '',
      imageUrl: imageUrl,
    );
  }
}
