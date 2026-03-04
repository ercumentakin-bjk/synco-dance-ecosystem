import 'package:flutter/material.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Yönetici Paneli 📊', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // İstatistik Kartları
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildStatCard('Toplam Ciro', '\$14,250', const Color(0xFF424242), Colors.blue),
                  const SizedBox(width: 15),
                  _buildStatCard('Satılan Bilet', '342', Colors.orange, Colors.red),
                  const SizedBox(width: 15),
                  _buildStatCard('Aktif Kullanıcı', '1.2k', const Color(0xFF757575), const Color(0xFFBDBDBD)),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Haftalık Satış Grafiği
            const Text('Haftalık Satış Grafiği', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Container(
              height: 200,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildBar('Pzt', 0.4),
                  _buildBar('Sal', 0.6),
                  _buildBar('Çar', 0.3),
                  _buildBar('Per', 0.8),
                  _buildBar('Cum', 0.9),
                  _buildBar('Cts', 1.0),
                  _buildBar('Paz', 0.7),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Son İşlemler
            const Text('Son İşlemler', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            _buildTransactionItem('Ahmet Y.', 'VIP Bilet Aldı', '\$150', const Color(0xFFBDBDBD)),
            _buildTransactionItem('Ayşe K.', 'Standart Bilet Aldı', '\$50', Colors.blue),
            _buildTransactionItem('Mehmet T.', 'İade Talebi', '-\$50', Colors.red),
            _buildTransactionItem('Zeynep B.', 'Premium Üyelik', '\$200', const Color(0xFF424242)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color startColor, Color endColor) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [startColor, endColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildBar(String day, double heightFactor) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 20,
          height: 130 * heightFactor,
          decoration: BoxDecoration(
            color: const Color(0xFFE0E0E0),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        const SizedBox(height: 10),
        Text(day, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildTransactionItem(String name, String action, String amount, Color amountColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundColor: Colors.grey[800], child: Text(name[0], style: const TextStyle(color: Colors.white))),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text(action, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ],
          ),
          Text(amount, style: TextStyle(color: amountColor, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}
