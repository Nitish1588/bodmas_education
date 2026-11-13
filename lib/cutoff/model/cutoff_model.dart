class CutoffModel {
  final int id;
  final String productName;
  final String image;
  final String file;
  final String salePrice;
  final String regularPrice;
  final String description;
  final String createdAt;

  CutoffModel({
    required this.id,
    required this.productName,
    required this.image,
    required this.file,
    required this.salePrice,
    required this.regularPrice,
    required this.description,
    required this.createdAt,
  });

  factory CutoffModel.fromJson(Map<String, dynamic> json) {
    return CutoffModel(
      id: json['id'] ?? 0,
      productName: json['product_name'] ?? '',
      image: json['images'] ?? '',
      file: json['file'] ?? '',
      salePrice: json['sale_price']?.toString() ?? '',
      regularPrice: json['ragular_price']?.toString() ?? '',
      description: json['description'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}