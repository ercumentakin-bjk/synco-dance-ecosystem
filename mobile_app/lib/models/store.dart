import 'product.dart';

class StoreSettings {
  final String slug;
  final String? displayName;
  final String? bio;
  final String? avatarUrl;
  final String theme;
  final Map<String, dynamic>? socialLinks;

  StoreSettings({
    required this.slug,
    this.displayName,
    this.bio,
    this.avatarUrl,
    required this.theme,
    this.socialLinks,
  });

  factory StoreSettings.fromJson(Map<String, dynamic> json) {
    return StoreSettings(
      slug: json['slug'],
      displayName: json['display_name'],
      bio: json['bio'],
      avatarUrl: json['avatar_url'],
      theme: json['theme'] ?? 'dark',
      socialLinks: json['social_links'] != null 
          ? Map<String, dynamic>.from(json['social_links'])
          : null,
    );
  }
}

class StorePublicProfile {
  final StoreSettings store;
  final List<Product> products;

  StorePublicProfile({
    required this.store,
    required this.products,
  });

  factory StorePublicProfile.fromJson(Map<String, dynamic> json) {
    return StorePublicProfile(
      store: StoreSettings.fromJson(json['store_settings']),
      products: (json['products'] as List).map((e) => Product.fromJson(e)).toList(),
    );
  }
}
