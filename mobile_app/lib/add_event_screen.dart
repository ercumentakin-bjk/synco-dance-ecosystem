import 'package:flutter/material.dart';
import 'services/api_client.dart';

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key});

  @override
  AddEventScreenState createState() => AddEventScreenState();
}

class AddEventScreenState extends State<AddEventScreen> {
  // Form verilerini tutacak kumandalar
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  bool _isLoading = false;

  Future<void> _saveEvent() async {
    setState(() {
      _isLoading = true;
    });

    final newEvent = {
      'title': _titleController.text,
      'date': _dateController.text,
      'location': _locationController.text,
      'description': _descController.text,
      'imageUrl': _imageUrlController.text.isEmpty 
          ? 'https://images.unsplash.com/photo-1492684223066-81342ee5ff30' // Boşsa varsayılan resim
          : _imageUrlController.text,
    };

    try {
      final response = await ApiClient.post('/events', body: newEvent);

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Etkinlik Eklendi! 🎉'), backgroundColor: const Color(0xFFBDBDBD)));
        Navigator.pop(context, true); // Geri dön ve sayfayı yenilemesini söyle
      } else {
        throw Exception('Kaydedilemedi');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata oluştu: $e'), backgroundColor: Colors.red));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Yeni Etkinlik Ekle'),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildTextField(_titleController, 'Etkinlik Adı (Örn: Jazz Night)', Icons.title),
            _buildTextField(_dateController, 'Tarih (Örn: Cuma, 22:00)', Icons.calendar_today),
            _buildTextField(_locationController, 'Konum (Örn: Kadıköy)', Icons.location_on),
            _buildTextField(_descController, 'Açıklama', Icons.description, maxLines: 3),
            _buildTextField(_imageUrlController, 'Resim Linki (Opsiyonel)', Icons.image),
            const SizedBox(height: 30),
            _isLoading 
            ? const CircularProgressIndicator()
            : SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE0E0E0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: _saveEvent,
                  child: const Text('KAYDET', style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          prefixIcon: Icon(icon, color: const Color(0xFFE0E0E0)),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: const Color(0xFF424242)),
            borderRadius: BorderRadius.circular(10),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: const Color(0xFFE0E0E0)),
            borderRadius: BorderRadius.circular(10),
          ),
          filled: true,
          fillColor: Colors.grey[900],
        ),
      ),
    );
  }
}