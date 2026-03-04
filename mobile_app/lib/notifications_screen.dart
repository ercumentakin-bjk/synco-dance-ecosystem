import 'package:flutter/material.dart';
import 'chat_screen.dart';
import 'services/api_client.dart'; // Sohbet ekranını dahil ettik

class NotificationsScreen extends StatelessWidget {
  // Simüle edilmiş bildirim verileri
  final List<Map<String, dynamic>> notifications = [
    {
      'title': 'Davet Kabul Edildi! 💘',
      'message': 'Selin Yılmaz dans davetini kabul etti. Ona hemen mesaj at!',
      'time': 'Az önce',
      'isNew': true,
      'icon': Icons.favorite,
      'color': const Color(0xFFC0C0C0),
    },
    {
      'title': 'Biletin Hazır 🎫',
      'message': 'İstanbul Tango Gecesi biletin cüzdanına eklendi.',
      'time': '15 dk önce',
      'isNew': true,
      'icon': Icons.confirmation_number,
      'color': Colors.white,
    },
    {
      'title': 'Erken Rezervasyon Fırsatı 🔥',
      'message': 'Dubai Latin Fest için son indirimli biletler!',
      'time': '2 saat önce',
      'isNew': false,
      'icon': Icons.local_fire_department,
      'color': const Color(0xFFC0C0C0),
    },
    {
      'title': 'Hoş Geldin Patron 😎',
      'message': 'Synco dünyasına giriş yaptın. İyi eğlenceler!',
      'time': 'Dün',
      'isNew': false,
      'icon': Icons.waving_hand,
      'color': Colors.white,
    },
  ];

  NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Bildirimler', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all, color: Colors.grey),
            onPressed: () {},
            tooltip: 'Tümünü Okundu İşaretle',
          )
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notif = notifications[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            decoration: BoxDecoration(
              color: notif['isNew'] ? Colors.white.withValues(alpha: 0.1) : Colors.grey[900],
              borderRadius: BorderRadius.circular(15),
              border: notif['isNew'] ? Border.all(color: const Color(0xFFC0C0C0).withValues(alpha: 0.5)) : null,
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              leading: CircleAvatar(
                radius: 25,
                backgroundColor: (notif['color'] as Color).withValues(alpha: 0.2),
                child: Icon(notif['icon'], color: notif['color']),
              ),
              title: Row(
                children: [
                  Expanded(child: Text(notif['title'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
                  if (notif['isNew'])
                    Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: const Color(0xFFC0C0C0), borderRadius: BorderRadius.circular(5)), child: const Text('YENİ', style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)))
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(notif['message'], style: TextStyle(color: Colors.grey[400], height: 1.3)),
                  const SizedBox(height: 8),
                  Text(notif['time'], style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                ],
              ),
              onTap: () {
                // EĞER BU BİR DAVET BİLDİRİMİ İSE SOHBETE GİT 🚀
                if (notif['title'].contains('Davet')) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        userName: 'Selin Yılmaz',
                        userImage: ApiClient.fixImageUrl('selin.jpg'), // Selin'in fotosu
                      ),
                    ),
                  );
                } else {
                  // Diğer bildirimler için sadece uyarı göster
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Detay: ${notif['title']}")));
                }
              },
            ),
          );
        },
      ),
    );
  }
}