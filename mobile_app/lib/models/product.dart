class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String currency;
  final String type;
  final String? fileUrl;
  final String? coverImageUrl;
  final bool isActive;
  final int? downloadLimit;
  final DateTime createdAt;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.currency,
    required this.type,
    this.fileUrl,
    this.coverImageUrl,
    required this.isActive,
    this.downloadLimit,
    required this.createdAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] ?? 'usd',
      type: json['type'],
      fileUrl: json['file_url'],
      coverImageUrl: json['cover_image_url'],
      isActive: json['is_active'] ?? false,
      downloadLimit: json['download_limit'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'currency': currency,
      'type': type,
      'file_url': fileUrl,
      'cover_image_url': coverImageUrl,
      'is_active': isActive,
      'download_limit': downloadLimit,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
