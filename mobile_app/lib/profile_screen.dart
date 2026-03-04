import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'admin_dashboard_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  List<String> userMediaPaths = [];
  String userStyle = 'Salsa';
  String userLevel = 'Advanced';

  Future<void> _pickMedia(bool isVideo) async {
    try {
      final XFile? media = isVideo 
          ? await _picker.pickVideo(source: ImageSource.gallery, maxDuration: const Duration(seconds: 15))
          : await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
          
      if (media != null) {
        setState(() {
          userMediaPaths.add(media.path);
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Medya başarıyla yüklendi!'), backgroundColor: const Color(0xFFBDBDBD)));
        // Gerçek projede ApiClient.post('/users/$id/media') buraya gelir
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
    }
  }

  void _showEditProfileDialog() {
    String tempStyle = userStyle;
    String tempLevel = userLevel;
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.white24)),
          title: const Text('Profili Düzenle', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                dropdownColor: Colors.black,
                value: tempStyle,
                decoration: InputDecoration(labelText: 'Dans Tarzınız', labelStyle: const TextStyle(color: Colors.white54), enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.cyanAccent.withOpacity(0.5)))),
                style: const TextStyle(color: Colors.white),
                items: ['Salsa', 'Bachata', 'Kizomba', 'Hip Hop'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => tempStyle = v ?? tempStyle,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                dropdownColor: Colors.black,
                value: tempLevel,
                decoration: InputDecoration(labelText: 'Seviye', labelStyle: const TextStyle(color: Colors.white54), enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.cyanAccent.withOpacity(0.5)))),
                style: const TextStyle(color: Colors.white),
                items: ['Beginner', 'Intermediate', 'Advanced', 'Pro'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => tempLevel = v ?? tempLevel,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal', style: TextStyle(color: Colors.white54))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent, foregroundColor: Colors.black),
              onPressed: () {
                setState(() { userStyle = tempStyle; userLevel = tempLevel; });
                Navigator.pop(context);
              }, 
              child: const Text('Kaydet')
            )
          ],
        );
      }
    );
  }

  void _showMediaUploadSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Medya Yükle', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                ListTile(
                  leading: const CircleAvatar(backgroundColor: Colors.white10, child: Icon(Icons.image, color: Colors.cyanAccent)),
                  title: const Text('Fotoğraf Seç', style: TextStyle(color: Colors.white)),
                  onTap: () { Navigator.pop(context); _pickMedia(false); },
                ),
                ListTile(
                  leading: const CircleAvatar(backgroundColor: Colors.white10, child: Icon(Icons.videocam, color: const Color(0xFFE0E0E0))),
                  title: const Text('Kısa Video Seç (Max 15 sn)', style: TextStyle(color: Colors.white)),
                  onTap: () { Navigator.pop(context); _pickMedia(true); },
                ),
              ],
            ),
          ),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  height: 220,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF212121), Colors.black],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    )
                  ),
                ),
                Positioned(
                  top: 50,
                  right: 20,
                  child: IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white54),
                    onPressed: _showEditProfileDialog,
                  ),
                ),
                // Lüks Profil Avatarı
                 Positioned(
                  bottom: -60,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.cyanAccent, width: 2),
                    ),
                    child: const CircleAvatar(
                      radius: 65,
                      backgroundColor: Colors.white24,
                      child: CircleAvatar(
                        radius: 61,
                        backgroundImage: NetworkImage('https://images.unsplash.com/photo-1560250097-0b93528c311a'), 
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 70),
            const Text(
              'ERCÜMENT AKIN', 
              style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 2)
            ),
            const SizedBox(height: 5),
            const Text(
              'EXPORT MANAGER @ MASSIMO LUSSO', 
              style: TextStyle(color: Colors.white54, fontSize: 13, letterSpacing: 1.5, fontWeight: FontWeight.w500)
            ),
            const SizedBox(height: 20),
            
            // Dynamic Interests / Levels
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  _buildChip(userStyle, color: Colors.cyanAccent),
                  _buildChip(userLevel, color: const Color(0xFFE0E0E0)),
                  _buildChip('Elite Üye', color: Colors.amber),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Medya Galerisi
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Sahnelerim', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        icon: const Icon(Icons.add_a_photo, color: Colors.cyanAccent, size: 16),
                        label: const Text('Medya Ekle', style: TextStyle(color: Colors.cyanAccent)),
                        onPressed: _showMediaUploadSheet,
                      )
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 120,
                    child: userMediaPaths.isEmpty
                      ? Center(child: Text("Henüz medya yüklemediniz.", style: TextStyle(color: Colors.grey[600])))
                      : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: userMediaPaths.length,
                          itemBuilder: (context, index) {
                            return Container(
                              margin: const EdgeInsets.only(right: 15),
                              width: 100,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: Colors.white24),
                                image: DecorationImage(
                                  image: FileImage(File(userMediaPaths[index])),
                                  fit: BoxFit.cover,
                                )
                              ),
                            );
                          },
                        ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 30),
            Divider(color: Colors.grey[900], thickness: 1.5, indent: 30, endIndent: 30),
            const SizedBox(height: 10),
            
            _buildOption(
              Icons.analytics_outlined, 
              'Yönetici Paneli (Admin)', 
              color: Colors.white,
              iconColor: Colors.white70,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminDashboardScreen()));
              }
            ),
            _buildOption(Icons.notifications_none_outlined, 'Tercihler ve Bildirimler'),
            _buildOption(Icons.credit_card_outlined, 'Ödeme Yöntemleri'),
            _buildOption(Icons.security, 'Gizlilik ve Güvenlik'),
            _buildOption(Icons.logout, 'Çıkış Yap', color: Colors.redAccent, iconColor: Colors.redAccent),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label, {Color color = Colors.white70}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
        borderRadius: BorderRadius.circular(20)
      ),
      child: Text(
        label.toUpperCase(), 
        style: TextStyle(color: color, fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.bold)
      ),
    );
  }

  Widget _buildOption(IconData icon, String label, {Color color = Colors.white70, Color iconColor = Colors.white54, VoidCallback? onTap}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 30, vertical: 5),
      leading: Icon(icon, color: iconColor, size: 24),
      title: Text(label, style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 14),
      onTap: onTap ?? () {},
    );
  }
}