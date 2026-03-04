import 'api_client.dart';
import '../models/store.dart';
import '../models/product.dart';

class StoreData {
  final StoreSettings settings;
  final List<Product> products;

  StoreData({required this.settings, required this.products});
}

class StoreService {

  Future<StoreData> getStore(String slug) async {
    // Note: Depends on backend endpoint GET /store/{slug} which returns {store_settings: {...}, products: [...]}
    final response = await ApiClient.dio.get('/store/$slug');
    
    final settings = StoreSettings.fromJson(response.data['store_settings']);
    final products = (response.data['products'] as List)
        .map((p) => Product.fromJson(p))
        .toList();
        
    return StoreData(settings: settings, products: products);
  }
}
