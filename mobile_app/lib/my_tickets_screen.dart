import 'package:flutter/material.dart';
import 'global_data.dart';
import 'services/api_client.dart';

class MyTicketsScreen extends StatelessWidget {
  const MyTicketsScreen({super.key});

  Widget _buildTicketCard(BuildContext context, Map<String, dynamic> ticket) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFFC0C0C0).withValues(alpha: 0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.1),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Stack(
        children: [
          Row(
            children: [
              // Sol Kısım (Görsel)
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(25), 
                  bottomLeft: Radius.circular(25)
                ),
                child: Image.network(
                  ApiClient.fixImageUrl(ticket['imageUrl'] ?? ''),
                  width: 100,
                  height: 120,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 100, height: 120, color: Colors.grey[900], 
                    child: const Icon(Icons.image_not_supported, color: Colors.white54)
                  ),
                ),
              ),
              // Sağ Kısım (Detaylar)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        ticket['title'],
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, overflow: TextOverflow.ellipsis),
                        maxLines: 1,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        ticket['date'],
                        style: TextStyle(color: Colors.grey[400], fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFC0C0C0), width: 0.5),
                        ),
                        child: const Text('ONAYLANDI', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          // QR İKONU (Sağ Alt Köşe)
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: () => _showQRCode(context, ticket),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0xFFC0C0C0),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    bottomRight: Radius.circular(25)
                  )
                ),
                child: const Icon(Icons.qr_code_2, color: Colors.black, size: 28),
              ),
            ),
          )
        ],
      ),
    );
  }

  void _showQRCode(BuildContext context, Map<String, dynamic> ticket) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent, // Arka plan transparan
        child: Container(
          padding: const EdgeInsets.all(25.0),
          decoration: BoxDecoration(
            color: Colors.black, // Premium siyah
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFFC0C0C0).withValues(alpha: 0.5), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.1),
                blurRadius: 30,
                spreadRadius: 5,
              )
            ]
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('GİRİŞ KARTI', style: TextStyle(color: Color(0xFFC0C0C0), fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2)),
              const SizedBox(height: 15),
              Text(ticket['title'], style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              const SizedBox(height: 5),
              Text(ticket['date'], style: TextStyle(color: Colors.grey[400], fontSize: 13), textAlign: TextAlign.center),
              const SizedBox(height: 30),
              
              // Premium Silver QR Kutusu
              Container(
                height: 220,
                width: 220,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFC0C0C0), width: 3),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFFC0C0C0).withValues(alpha: 0.4), blurRadius: 25, spreadRadius: 2)
                  ]
                ),
                child: const Icon(Icons.qr_code_2, size: 190, color: Color(0xFFC0C0C0)),
              ),
              
              const SizedBox(height: 30),
              const Text('Geçerli Kullanıcı', style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 5),
              const Text('Ercüment Akın', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: 1.5)),
              const Text('VIP • MEMBER', style: TextStyle(color: Color(0xFFC0C0C0), fontWeight: FontWeight.bold, fontSize: 10)),
              const SizedBox(height: 30),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15), 
                      side: const BorderSide(color: Colors.grey)
                    )
                  ),
                  child: const Text('Kapat', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 60),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Biletlerim 🎫', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Satın aldığınız biletleri kapıda okutun.', style: TextStyle(color: Colors.grey[500], fontSize: 14)),
          ),
          const SizedBox(height: 30),
          Expanded(
            child: myPurchasedTickets.isEmpty 
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.style, size: 80, color: Colors.grey[800]),
                    const SizedBox(height: 20),
                    Text('Henüz biletin yok.', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: myPurchasedTickets.length,
                itemBuilder: (context, index) {
                  return _buildTicketCard(context, myPurchasedTickets[index]);
                },
              ),
          ),
        ],
      ),
    );
  }
}