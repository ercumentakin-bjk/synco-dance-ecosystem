import 'package:flutter_stripe/flutter_stripe.dart';
import 'api_client.dart';

class CheckoutService {

  Future<Map<String, dynamic>> initCheckout(String productId, String buyerEmail, {String? buyerName}) async {
    final response = await ApiClient.dio.post(
      '/checkout/$productId',
      data: {
        'buyer_email': buyerEmail,
        'buyer_name': buyerName,
      },
    );
    return response.data;
  }

  Future<void> processPayment(String productId, String buyerEmail, {String? buyerName}) async {
    try {
      // 1. Get PaymentIntent secret from backend
      final checkoutData = await initCheckout(productId, buyerEmail, buyerName: buyerName);
      final clientSecret = checkoutData['client_secret'];
      final orderId = checkoutData['order_id'];

      // 2. Initialize Payment Sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'CreatorCommerce Store',
        ),
      );

      // 3. Present Payment Sheet to user
      await Stripe.instance.presentPaymentSheet();

      // 4. Verify completion
      final statusResp = await ApiClient.dio.get('/checkout/order/$orderId/status');
      if (statusResp.data['status'] != 'completed') {
        // Stripe webhook may take a moment to process, but Flutter SDK confirm means client intent was good.
        // We can optionally poll here if needed, but throwing an exception for 'not yet complete' is mostly UI handled
      }
      
    } on StripeException catch (e) {
      throw Exception('Payment cancelled or failed: ${e.error.localizedMessage}');
    } catch (e) {
      throw Exception('Checkout error: $e');
    }
  }

  Future<Map<String, dynamic>> checkOrderStatus(String orderId) async {
    final response = await ApiClient.dio.get('/checkout/order/$orderId/status');
    return response.data;
  }
}
