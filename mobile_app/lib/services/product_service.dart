import 'dart:io';
import 'package:dio/dio.dart';
import 'api_client.dart';
import '../models/product.dart';

class ProductService {

  Future<List<Product>> getProducts({bool? isActive, int page = 1, int limit = 20}) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (isActive != null) queryParams['is_active'] = isActive;

    final response = await ApiClient.dio.get('/products', queryParameters: queryParams);
    
    final items = response.data['items'] as List;
    return items.map((e) => Product.fromJson(e)).toList();
  }

  Future<Product> getProduct(String productId) async {
    final response = await ApiClient.dio.get('/products/$productId');
    return Product.fromJson(response.data);
  }

  Future<Product> createProduct(Map<String, dynamic> productData) async {
    final response = await ApiClient.dio.post('/products', data: productData);
    return Product.fromJson(response.data);
  }
  
  Future<Product> updateProduct(String productId, Map<String, dynamic> updateData) async {
    final response = await ApiClient.dio.put('/products/$productId', data: updateData);
    return Product.fromJson(response.data);
  }

  Future<void> deleteProduct(String productId) async {
    await ApiClient.dio.delete('/products/$productId');
  }

  Future<Product> uploadFile(String productId, File file, {void Function(int, int)? onSendProgress}) async {
    // 1. Get Presigned URL
    final urlResponse = await ApiClient.dio.post('/products/$productId/upload-url');
    final uploadUrl = urlResponse.data['upload_url'];
    final fileKey = urlResponse.data['file_key'];

    // 2. Upload to S3 directly via DIO
    // We use a separate DIO instance so interceptors like Auth/BaseUrl are NOT applied to S3 URL
    final s3Dio = Dio();
    
    // Attempt basic content type, but AWS handles binary stream fine if not specified
    await s3Dio.put(
      uploadUrl,
      data: file.openRead(),
      options: Options(
        headers: {
          Headers.contentLengthHeader: file.lengthSync(),
        },
      ),
      onSendProgress: onSendProgress,
    );

    // 3. Confirm upload
    final confirmResponse = await ApiClient.dio.post(
      '/products/$productId/confirm-upload', 
      data: {'file_key': fileKey}
    );

    return Product.fromJson(confirmResponse.data);
  }
}
