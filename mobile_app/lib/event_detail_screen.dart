import 'package:flutter/material.dart';
import 'global_data.dart';
import 'services/api_client.dart';
import 'event_chat_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final Map<String, dynamic> event;
  const EventDetailScreen({super.key, required this.event});
  @override
  EventDetailScreenState createState() => EventDetailScreenState();
}

class EventDetailScreenState extends State<EventDetailScreen> {
  Map<String, dynamic>? _fullEventDetails;
  bool _isLoading = true;
  bool _isJoined = false;

  @override
  void initState() {
    super.initState();
    // Direkt tıklanan event'i ilk etapta göster
    _fullEventDetails = widget.event;
    
    // Arkadan detaylı Event Data'sını çek ve sayfayı güncelle
    _fetchEventDetail();
  }

  Future<void> _fetchEventDetail() async {
    try {
      final eventId = widget.event['id'];
      if (eventId == null) {
        setState(() => _isLoading = false);
        return;
      }
      
      final response = await ApiClient.get('/events/$eventId');
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _fullEventDetails = response.data;
            _isLoading = false;
          });
        }
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _processMockPayment() async {
    // 💳 Mock Ödeme Akışı: Loading -> API İsteği -> Başarılı -> Ana Ekrana Dön
    showDialog(
      context: context, 
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.cyanAccent)),
    );

    try {
      final eventId = widget.event['id'];
      
      // 🌐 Backend'den Kontenjan Düşme İsteği (Mock/Gerçek API)
      if (eventId != null) {
        await ApiClient.post('/events/$eventId/join'); // Kontenjan azaltma EndPoint'i
      }
      
      // İzleyiciye gerçek bir işlem yapılıyormuş hissi vermek için kısa bir saniye bekle
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;
      Navigator.pop(context); // Loading'i kapat
      
      // Başarılı Mesajı Dialogu (Yeşil Konsept)
      showDialog(
        barrierDismissible: false,
        context: context, 
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF424242),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: const Color(0xFFE0E0E0), width: 2)
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min, 
            children: [
              const Icon(Icons.check_circle_outline, color: const Color(0xFFE0E0E0), size: 80), 
              const SizedBox(height: 20), 
              const Text(
                'Biletiniz Hazır!', 
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)
              ), 
              const SizedBox(height: 10),
              const Text(
                'Profilden Erişebilirsiniz.\nKontenjan başarıyla güncellendi.', 
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 15)
              ),
              const SizedBox(height: 25), 
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE0E0E0),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                  ),
                  onPressed: () { 
                    // Bilet Ekleme (Yerel State)
                    myPurchasedTickets.add(widget.event);
                    
                    // Dialogu Kapat
                    Navigator.pop(context); 
                    // Sayfayı Yenile ve Durumu Güncelle (UI Chat butonunu göstersin diye)
                    setState(() {});
                  }, 
                  child: const Text('Tamam', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))
                ),
              )
            ]
          )
        )
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Loading'i kapat
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 80),
              const SizedBox(height: 20),
              const Text(
                'İşlem Başarısız',
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 10),
              const Text(
                'Bilet alınırken bir sorun oluştu.\nLütfen tekrar deneyin.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14)
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tamam', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                ),
              )
            ]
          )
        )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_fullEventDetails == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.cyanAccent)),
      );
    }

    final event = _fullEventDetails!;
    final String category = event['category'] ?? 'Genel';
    final List<dynamic> attendees = List.from(event['attendees'] ?? []);
    final String price = event['price']?.toString() ?? '500';
    
    // Bilet Sahipliğini Kontrol Et
    final bool hasTicket = myPurchasedTickets.any((t) => t['id'] == event['id']);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Kapak Resmi
          Positioned(
            top: 0, left: 0, right: 0, height: 350, 
            child: ShaderMask(
              shaderCallback: (rect) => const LinearGradient(
                begin: Alignment.topCenter, 
                end: Alignment.bottomCenter, 
                colors: [Colors.black, Colors.transparent]
              ).createShader(Rect.fromLTRB(0, 0, rect.width, rect.height)), 
              blendMode: BlendMode.dstIn, 
              child: Image.network(
                ApiClient.fixImageUrl(event['imageUrl'] ?? ''), 
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Container(height: 350, color: Colors.grey[900]),
              )
            )
          ),
          
          // Geri Butonu
          Positioned(
            top: 40, left: 20, 
            child: CircleAvatar(
              backgroundColor: Colors.black54, 
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white), 
                onPressed: () => Navigator.pop(context)
              )
            )
          ),
          
          // Kategori Etiketi
          Positioned(
            top: 45, right: 20, 
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8), 
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0), 
                borderRadius: BorderRadius.circular(20)
              ), 
              child: Text(
                category.toUpperCase(), 
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)
              )
            )
          ),

          // İçerik Alanı
          Positioned.fill(
            top: 250, 
            bottom: 90, // Alt kısımdaki sabit buton için boşluk bırak
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 0), 
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter, 
                  end: Alignment.bottomCenter, 
                  colors: [Colors.transparent, Colors.black], 
                  stops: [0.0, 0.2]
                )
              ), 
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, 
                  children: [
                    // 🔥 Başlık ve Fiyat Kutusu Row'da Yan Yana
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            event['title'], 
                            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)
                          ),
                        ),
                        const SizedBox(width: 15),
                        // 💎 Parlayan Fiyat Kutusu VEYA Vip Rozeti
                        if (!hasTicket)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.5), width: 1.5),
                              boxShadow: [
                                BoxShadow(color: Colors.cyanAccent.withValues(alpha: 0.3), blurRadius: 15, spreadRadius: 1)
                              ]
                            ),
                            child: Text('$price ₺', style: const TextStyle(color: Colors.cyanAccent, fontSize: 22, fontWeight: FontWeight.bold, shadows: [Shadow(color: Colors.cyanAccent, blurRadius: 10)])),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.white54, width: 1.0),
                            ),
                            child: const Text('SATIN ALINDI', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          )
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, color: Colors.grey, size: 16), 
                        const SizedBox(width: 8), 
                        Text(event['date'], style: const TextStyle(color: Colors.grey, fontSize: 16))
                      ]
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.grey, size: 16), 
                        const SizedBox(width: 8), 
                        Expanded(child: Text(event['location'], style: const TextStyle(color: Colors.grey, fontSize: 16))),
                      ]
                    ),
                    const SizedBox(height: 25),
                    
                    const Text('Etkinlik Detayları', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text(
                      event['description'] ?? 'Bu etkinlik için henüz bir detay eklenmemiş.', 
                      style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5)
                    ),
                    const SizedBox(height: 30),
                    
                    Divider(color: Colors.grey[800]),
                    
                    // Katılımcılar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                      children: [
                        const Text('Katılımcılar', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)), 
                        TextButton(
                          onPressed: (){}, 
                          child: const Text('Tümünü Gör', style: TextStyle(color: Colors.cyanAccent))
                        )
                      ]
                    ),
                    const SizedBox(height: 10),
                    if (attendees.isNotEmpty) ...[
                      SizedBox(
                        height: 60, 
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal, 
                          itemCount: attendees.length, 
                          itemBuilder: (context, index) { 
                            final person = attendees[index]; 
                            return Container(
                              margin: const EdgeInsets.only(right: 15), 
                              child: CircleAvatar(
                                radius: 30, 
                                backgroundImage: NetworkImage(ApiClient.fixImageUrl(person['avatar'] ?? ''))
                              )
                            ); 
                          }
                        )
                      ),
                    ] else ...[
                      const Text('Henüz kimse katılmadı. İlk sen ol!', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                    ],
                    
                    if (_isLoading) ...[
                      const SizedBox(height: 30),
                      const Center(child: CircularProgressIndicator(color: Colors.cyanAccent, strokeWidth: 2)),
                    ],
                    
                    const SizedBox(height: 40)
                  ]
                )
              )
            )
          ),
          
          // Sabit Aksiyon Butonu (Bilet Al ya da Sohbete Katıl)
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.8), spreadRadius: 10, blurRadius: 20, offset: const Offset(0, -10))]
              ),
              child: SizedBox(
                height: 55,
                child: !hasTicket
                ? Container( // "Hemen Bilet Al" - Neon Tasarım
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      gradient: const LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFFB0BEC5)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      boxShadow: [BoxShadow(color: Colors.cyanAccent.withValues(alpha: 0.4), blurRadius: 15, offset: const Offset(0, 5))]
                    ),
                    child: MaterialButton(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      onPressed: _processMockPayment,
                      child: const Text('Hemen Bilet Al', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    ),
                  )
                : Container( // "Sohbete Katıl" - Gümüş/Siyah Tasarım
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: MaterialButton(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      onPressed: () {
                        // Sohbet ekranına yönlendir
                        Navigator.push(context, MaterialPageRoute(builder: (context) => EventChatScreen(event: event)));
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                           Icon(Icons.chat_bubble_outline, color: Colors.white),
                           SizedBox(width: 10),
                           Text('Etkinlik Sohbetine Katıl', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
                        ],
                      ),
                    ),
                  ),
              ),
            ),
          )
        ],
      ),
    );
  }
}