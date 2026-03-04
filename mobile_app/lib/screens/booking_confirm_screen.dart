import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models/booking.dart';
import '../services/api_client.dart';
// import '../services/checkout_service.dart'; // From previous phase for stripe init

class BookingConfirmScreen extends StatefulWidget {
  final String storeSlug;
  final AppointmentType appointmentType;
  final SlotResponse selectedSlot;

  const BookingConfirmScreen({
    Key? key,
    required this.storeSlug,
    required this.appointmentType,
    required this.selectedSlot,
  }) : super(key: key);

  @override
  _BookingConfirmScreenState createState() => _BookingConfirmScreenState();
}

class _BookingConfirmScreenState extends State<BookingConfirmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _notesController = TextEditingController();
  
  bool _isLoading = false;

  Future<void> _confirmBooking() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      // 1. Create Booking in backend
      final response = await ApiClient.dio.post(
        '/booking/${widget.storeSlug}/book',
        data: {
          'appointment_type_id': widget.appointmentType.id,
          'client_name': _nameController.text,
          'client_email': _emailController.text,
          'start_at': widget.selectedSlot.startAt.toIso8601String(),
          'end_at': widget.selectedSlot.endAt.toIso8601String(),
          'notes': _notesController.text,
        }
      );
      
      final bookingData = response.data;
      
      // 2. If free, go direct to success
      if (widget.appointmentType.price == 0 || bookingData['client_secret'] == null) {
        if (mounted) context.go('/booking/success');
        return;
      }
      
      // 3. Paid appointment -> Call Stripe
      // CheckoutService().presentPaymentSheet(bookingData['client_secret']) ...
      
      // Assuming success from Stripe:
      if (mounted) context.go('/booking/success');
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMMM yyyy', 'tr_TR').format(widget.selectedSlot.startAt);
    final timeStr = '${DateFormat('HH:mm').format(widget.selectedSlot.startAt)} - ${DateFormat('HH:mm').format(widget.selectedSlot.endAt)}';

    return Scaffold(
      appBar: AppBar(title: const Text('Randevu Onayı')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Summary Card
              Card(
                color: Theme.of(context).colorScheme.surfaceVariant,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.appointmentType.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(widget.appointmentType.description, style: TextStyle(color: Colors.grey[400])),
                      const Divider(height: 32),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 20, color: Colors.blueAccent),
                          const SizedBox(width: 12),
                          Text(dateStr, style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 20, color: Colors.blueAccent),
                          const SizedBox(width: 12),
                          Text(timeStr, style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                      const Divider(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Toplam Tutar:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(
                            '\$${widget.appointmentType.price.toStringAsFixed(2)}',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              const Text('Kişisel Bilgileriniz', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Ad Soyad', border: OutlineInputBorder()),
                validator: (val) => val == null || val.isEmpty ? 'Gerekli' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'E-Posta Adresi', border: OutlineInputBorder()),
                validator: (val) => val == null || !val.contains('@') ? 'Geçerli bir e-posta girin' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Toplantı Notu (Opsiyonel)', hintText: 'Görüşmek istediğiniz özel bir konu var mı?', border: OutlineInputBorder()),
              ),
              
              const SizedBox(height: 32),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _confirmBooking,
                  style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: _isLoading 
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Ödemeye Geç ve Onayla', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
