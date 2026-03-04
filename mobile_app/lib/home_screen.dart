import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'config/api_config.dart';
import 'services/api_client.dart';
import 'profile_screen.dart';
import 'event_detail_screen.dart';
import 'add_event_screen.dart';
import 'my_tickets_screen.dart';
import 'notifications_screen.dart';
import 'global_data.dart'; // To get currentUser or related constants if needed
import 'match_chat_screen.dart';
import 'widgets/dancer_video_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _discoverTabIndex = 0; // 0: Etkinlikler, 1: Dansçılar
  bool _isSyncing = false;
  
  String _searchQuery = ''; 
  String _dancerStyleFilter = '';
  String _dancerLevelFilter = '';
  
  late Future<List<dynamic>> _eventsFuture;
  late Future<List<dynamic>> _dancersFuture;
  
  final CardSwiperController _swiperController = CardSwiperController();
  
  // Fake current userId for demonstration of match api
  final String _currentUserId = "USER_${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}"; 

  @override
  void initState() {
    super.initState();
    _eventsFuture = fetchEvents();
    _dancersFuture = fetchDancers();
  }

  Future<List<dynamic>> fetchEvents() async {
    try {
      final response = await ApiClient.get('/events?t=${DateTime.now().millisecondsSinceEpoch}');
      if (response.statusCode == 200) {
        return response.data as List<dynamic>;
      }
      throw Exception('Etkinlikler yüklenemedi');
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }

  Future<List<dynamic>> fetchDancers() async {
    try {
      String path = '/users/discover?t=${DateTime.now().millisecondsSinceEpoch}&exclude=$_currentUserId';
      if (_dancerStyleFilter.isNotEmpty) path += '&style=$_dancerStyleFilter';
      if (_dancerLevelFilter.isNotEmpty) path += '&level=$_dancerLevelFilter';
        
      final response = await ApiClient.get(path);
      if (response.statusCode == 200) {
        return response.data as List<dynamic>;
      }
      // Return fake data if real logic is still being built
      return _getFakeDancers(); 
    } catch (e) {
      // Fallback
      return _getFakeDancers();
    }
  }

  List<dynamic> _getFakeDancers() {
    return [
      {"id": "d1", "fullName": "Selin Yılmaz", "danceStyle": "Salsa", "level": "Advanced", "avatar": "selin.jpg", "videoUrl": "selin_dance.mp4", "bio": "Sahnede olmayı seviyorum! 💃", "isVerified": true},
      {"id": "d2", "fullName": "Cem Kaan", "danceStyle": "Bachata", "level": "Intermediate", "avatar": "cem.jpg", "videoUrl": "cem_dance.mp4", "bio": "Hafta sonları sosyal partilerdeyim.", "isVerified": true},
      {"id": "d3", "fullName": "Aslı Demir", "danceStyle": "Hip Hop", "level": "Pro", "avatar": "asli.jpg", "videoUrl": "asli_dance.mp4", "bio": "Sokak dansı ve kareografi."},
      {"id": "d4", "fullName": "Burak Öz", "danceStyle": "Kizomba", "level": "Beginner", "avatar": "burak.jpg", "videoUrl": "burak_dance.mp4", "bio": "Yeni başlıyorum, pratik arkadaşı arıyorum."},
    ];
  }

  Future<void> _scanGlobalEvents() async {
    setState(() { _isSyncing = true; }); 
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Row(children: [CircularProgressIndicator(color: Colors.white, strokeWidth: 2), SizedBox(width: 15), Text('Yapay Zeka Tarıyor... 🤖🌎')]), backgroundColor: Colors.black, duration: Duration(seconds: 2)));
    try {
      await ApiClient.post('/events/sync');
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      setState(() { 
        _isSyncing = false; 
        _eventsFuture = fetchEvents(); 
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Yeni İçerikler Bulundu! 🎉'), backgroundColor: Color(0xFFC0C0C0)));
    } catch (e) {
      if (!mounted) return;
      setState(() { _isSyncing = false; });
    }
  }

  Future<bool> _onSwipe(int previousIndex, int? currentIndex, CardSwiperDirection direction, List<dynamic> dancers) async {
    final swipedDancer = dancers[previousIndex];
    final isLike = direction == CardSwiperDirection.right;
    
    debugPrint('Swiped ${isLike ? 'RIGHT' : 'LEFT'} on ${swipedDancer['fullName']}');
    
    try {
      final response = await ApiClient.post('/matches', body: {
        'userId': _currentUserId,
        'targetUserId': swipedDancer['id'],
        'isLike': isLike
      });
      
      if (response.statusCode == 201 && response.data['matched'] == true) {
        _showMatchDialog(swipedDancer);
      } else if (isLike && DateTime.now().second % 3 == 0) {
        // Fallback random match for presentation logic
        _showMatchDialog(swipedDancer);
      }
    } catch(e) {
      debugPrint("Swipe api error: $e");
      // Fallback demo match
      if (isLike && DateTime.now().second % 3 == 0) {
         _showMatchDialog(swipedDancer);
      }
    }
    
    return true; // Swipe allowed
  }
  
  void _showMatchDialog(dynamic user) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: const BorderSide(color: Color(0xFFC0C0C0), width: 2)
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite, color: Color(0xFFC0C0C0), size: 80),
            const SizedBox(height: 15),
            const Text("IT'S A MATCH!", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 3, fontStyle: FontStyle.italic)),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(radius: 40, backgroundColor: const Color(0xFFC0C0C0), child: CircleAvatar(radius: 38, backgroundImage: NetworkImage(ApiClient.fixImageUrl(user['avatar'] ?? 'profile_default.jpg')))),
                const SizedBox(width: 10),
                const Icon(Icons.swap_horiz, color: Colors.grey, size: 30), // Silver icon
                const SizedBox(width: 10),
                CircleAvatar(radius: 40, backgroundColor: const Color(0xFFC0C0C0), child: CircleAvatar(radius: 38, backgroundImage: NetworkImage(ApiClient.fixImageUrl(user['avatar'] ?? 'profile_default.jpg')))),
              ],
            ),
            const SizedBox(height: 20),
            Text("${user['fullName']} ile eşleştin!", style: TextStyle(color: Colors.grey.shade400, fontSize: 18, letterSpacing: 1)),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white10,
                  shadowColor: Colors.white,
                  elevation: 10,
                  side: const BorderSide(color: Color(0xFFC0C0C0), width: 2),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                ),
                onPressed: () { 
                  Navigator.pop(context); // Dialogu kapat
                  Navigator.push(context, MaterialPageRoute(
                    builder: (context) => MatchChatScreen(
                      matchUser: user, 
                      currentUserId: _currentUserId
                    )
                  ));
                }, 
                child: const Text('ŞİMDİ MESAJ GÖNDER', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2))
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kaydırmaya Devam Et', style: TextStyle(color: Colors.white54))
            )
          ],
        ),
      )
    );
  }

  void _onItemTapped(int index) {
    setState(() { _selectedIndex = index; });
  }

  @override
  Widget build(BuildContext context) {
    // ==== ETKİNLİKLER (EVENTS) SEKMESİ ====
    Widget buildEventList() {
      return RefreshIndicator(
        onRefresh: () async { setState(() { _eventsFuture = fetchEvents(); }); },
        child: FutureBuilder<List<dynamic>>(
          future: _eventsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting && !_isSyncing) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFFC0C0C0)));
            } else if (snapshot.hasError) {
              return const Center(child: Text('Hata: Bağlantı kurulamadı', style: TextStyle(color: Colors.white)));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('Etkinlik yok.', style: TextStyle(color: Colors.grey)));
            }
            
            var allEvents = snapshot.data!.reversed.toList();
            if (_searchQuery.isNotEmpty) {
              allEvents = allEvents.where((event) {
                final title = event['title'].toString().toLowerCase();
                final category = (event['category'] ?? '').toString().toLowerCase();
                return title.contains(_searchQuery.toLowerCase()) || category.contains(_searchQuery.toLowerCase());
              }).toList();
            }

            if (allEvents.isEmpty) { return const Center(child: Text('Sonuç bulunamadı.', style: TextStyle(color: Colors.grey))); }

            return ListView.builder(
              padding: const EdgeInsets.only(top: 10),
              itemCount: allEvents.length, 
              itemBuilder: (context, index) { return EventCard(eventData: allEvents[index]); }
            );
          },
        ),
      );
    }

    // ==== DANSÇILAR (DANCERS) SEKMESİ ====
    Widget buildDancerDeck() {
      return FutureBuilder<List<dynamic>>(
        future: _dancersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFC0C0C0)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
             return const Center(child: Text('Yakınlarda yeni dansçı yok.', style: TextStyle(color: Colors.grey)));
          }
          
          final dancers = snapshot.data!;
          return Column(
            children: [
              const SizedBox(height: 10),
              // Filter/Search Row for Dancers
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(20)),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            dropdownColor: Colors.grey[900],
                            value: _dancerStyleFilter.isEmpty ? null : _dancerStyleFilter,
                            hint: const Text('Tarz Seç', style: TextStyle(color: Colors.white54, fontSize: 13)),
                            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
                            isExpanded: true,
                            style: const TextStyle(color: Colors.white),
                            items: ['Salsa', 'Bachata', 'Hip Hop', 'Kizomba', 'Tango'].map((String value) {
                              return DropdownMenuItem<String>(value: value, child: Text(value));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() { _dancerStyleFilter = val; _dancersFuture = fetchDancers(); });
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(20)),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            dropdownColor: Colors.grey[900],
                            value: _dancerLevelFilter.isEmpty ? null : _dancerLevelFilter,
                            hint: const Text('Seviye', style: TextStyle(color: Colors.white54, fontSize: 13)),
                            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
                            isExpanded: true,
                            style: const TextStyle(color: Colors.white),
                            items: ['Beginner', 'Intermediate', 'Advanced', 'Pro'].map((String value) {
                              return DropdownMenuItem<String>(value: value, child: Text(value));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() { _dancerLevelFilter = val; _dancersFuture = fetchDancers(); });
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    if (_dancerStyleFilter.isNotEmpty || _dancerLevelFilter.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.redAccent, size: 20),
                        onPressed: () {
                          setState(() {
                            _dancerStyleFilter = '';
                            _dancerLevelFilter = '';
                            _dancersFuture = fetchDancers();
                          });
                        },
                      )
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
              // TINDER-STYLE SWIPER
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                  child: CardSwiper(
                    controller: _swiperController,
                    cardsCount: dancers.length,
                    isLoop: false,
                    allowedSwipeDirection: const AllowedSwipeDirection.symmetric(horizontal: true),
                    onSwipe: (prev, curr, dir) => _onSwipe(prev, curr, dir, dancers),
                    numberOfCardsDisplayed: dancers.length > 2 ? 3 : dancers.length,
                    padding: EdgeInsets.zero,
                    cardBuilder: (context, index, x, y) {
                      final p = dancers[index];
                      return Stack(
                        children: [
                          Positioned.fill(child: DancerVideoCard(dancerData: p)),
                          // Floating action buttons for swiper
                          Positioned(
                            bottom: 25,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                FloatingActionButton(
                                  heroTag: 'left\$index',
                                  backgroundColor: Colors.black54,
                                  elevation: 5,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(100), 
                                    side: const BorderSide(color: Colors.redAccent, width: 2)
                                  ),
                                  onPressed: () => _swiperController.swipe(CardSwiperDirection.left),
                                  child: const Icon(Icons.close, color: Colors.redAccent, size: 30),
                                ),
                                FloatingActionButton(
                                  heroTag: 'right\$index',
                                  backgroundColor: Colors.black54,
                                  elevation: 10,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(100), 
                                    side: const BorderSide(color: Colors.cyanAccent, width: 2)
                                  ),
                                  onPressed: () => _swiperController.swipe(CardSwiperDirection.right),
                                  child: const Icon(Icons.favorite, color: Colors.cyanAccent, size: 35),
                                ),
                              ],
                            ),
                          )
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      );
    }

    final List<Widget> widgetOptions = <Widget>[
      // KEŞFET TAB (INDEX 0)
      Column(
        children: [
          // CUSTOM TOGGLE BUTTONS FOR [Etkinlikler | Dansçılar]
          Container(
            margin: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            height: 45,
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(25),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () { setState(() { _discoverTabIndex = 0; }); },
                    child: Container(
                      decoration: BoxDecoration(
                        color: _discoverTabIndex == 0 ? Colors.white24 : Colors.transparent,
                        borderRadius: BorderRadius.circular(25)
                      ),
                      alignment: Alignment.center,
                      child: Text('Etkinlikler', style: TextStyle(color: _discoverTabIndex == 0 ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () { setState(() { _discoverTabIndex = 1; }); },
                    child: Container(
                      decoration: BoxDecoration(
                        color: _discoverTabIndex == 1 ? Colors.white24 : Colors.transparent,
                        borderRadius: BorderRadius.circular(25)
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.local_fire_department, color: _discoverTabIndex == 1 ? const Color(0xFFC0C0C0) : Colors.grey, size: 18),
                          const SizedBox(width: 5),
                          Text('Dansçılar', style: TextStyle(color: _discoverTabIndex == 1 ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
                        ],
                      )
                    ),
                  ),
                )
              ],
            ),
          ),
          
          if (_discoverTabIndex == 0) ...[
            // Etkinlik Arama Çubuğu
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              child: TextField(
                style: const TextStyle(color: Colors.white),
                onChanged: (value) { setState(() { _searchQuery = value; }); },
                decoration: InputDecoration(
                  hintStyle: TextStyle(color: Colors.grey[600]),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFFC0C0C0)),
                  filled: true,
                  fillColor: Colors.grey[900],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                ),
              ),
            ),
            Expanded(child: buildEventList()),
          ] else ...[
            Expanded(child: buildDancerDeck())
          ]
        ],
      ),
      const MyTicketsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Center(
          child: Image.asset(
            'assets/logo.png',
            height: 35,
            color: const Color(0xFFC0C0C0), // Silver tint to ensure branding
          ),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          Stack(
            children: [
              IconButton(icon: const Icon(Icons.notifications_outlined, color: Colors.white), onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (context) => NotificationsScreen())); }),
              const Positioned(right: 12, top: 12, child: CircleAvatar(radius: 4, backgroundColor: Color(0xFFC0C0C0)))
            ],
          ),
          IconButton(
            icon: _isSyncing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.public, color: Colors.white54),
            tooltip: 'Global Etkinlikleri Tara',
            onPressed: _isSyncing ? null : _scanGlobalEvents,
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: widgetOptions.elementAt(_selectedIndex),
      floatingActionButton: (_selectedIndex == 0 && _discoverTabIndex == 0) // Sadece etkinlikler sekmesinde ekle butonu çıkar
          ? FloatingActionButton(
              backgroundColor: Colors.white, 
              child: const Icon(Icons.add, color: Colors.black), 
              onPressed: () async { 
                final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddEventScreen())); 
                if (result == true) setState(() { _eventsFuture = fetchEvents(); }); 
              }) 
          : null,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black, 
        selectedItemColor: Colors.white, 
        unselectedItemColor: Colors.white24,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), activeIcon: Icon(Icons.explore), label: 'Keşfet'), 
          BottomNavigationBarItem(icon: Icon(Icons.local_activity_outlined), activeIcon: Icon(Icons.local_activity), label: 'Biletlerim'), 
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profil')
        ], 
        currentIndex: _selectedIndex, 
        onTap: _onItemTapped
      ),
    );
  }
}

class EventCard extends StatelessWidget {
  final Map<String, dynamic> eventData;
  const EventCard({super.key, required this.eventData});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () { Navigator.push(context, MaterialPageRoute(builder: (context) => EventDetailScreen(event: eventData))); },
      child: Card(
        color: Colors.grey[900], margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), clipBehavior: Clip.antiAlias, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.white24, width: 0.5)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(children: [Image.network(ApiClient.fixImageUrl(eventData['imageUrl'] ?? ''), height: 180, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(height: 180, color: Colors.grey[800])), Positioned(top: 15, right: 15, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white54)), child: Text(eventData['category'] ?? 'New', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))))]),
            Padding(padding: const EdgeInsets.all(20.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(eventData['title'], style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)), const SizedBox(height: 10), Row(children: [const Icon(Icons.calendar_today, size: 16, color: Colors.grey), const SizedBox(width: 8), Text(eventData['date'], style: const TextStyle(color: Colors.grey, fontSize: 14))]), const SizedBox(height: 8), Row(children: [const Icon(Icons.location_on, size: 16, color: Colors.grey), const SizedBox(width: 8), Text(eventData['location'], style: const TextStyle(color: Colors.grey, fontSize: 14))])]))
        ]),
      ),
    );
  }
}