import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  final String userName;
  final String userImage;

  const ChatScreen({super.key, required this.userName, required this.userImage});

  @override
  ChatScreenState createState() => ChatScreenState();
}

class ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Başlangıç mesajları
  List<Map<String, dynamic>> messages = [
    {'text': 'Selam! Dans davetini gördüm, çok mutlu oldum! 💃', 'isMe': false, 'time': '10:00'},
  ];

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      messages.add({
        'text': _controller.text,
        'isMe': true, // Bu mesajı BEN attım
        'time': '${DateTime.now().hour}:${DateTime.now().minute}'
      });
      _controller.clear();
    });

    // Otomatik aşağı kaydır
    Future.delayed(const Duration(milliseconds: 100), () {
      _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });

    // 🤖 SİMÜLASYON: Selin cevap veriyor...
    _simulateReply();
  }

  Future<void> _simulateReply() async {
    // 1.5 saniye bekle (yazıyor gibi)
    await Future.delayed(const Duration(milliseconds: 1500));
    
    setState(() {
      messages.add({
        'text': 'Harika! Cuma akşamı oradayım. Bachata sever misin? 😊', 
        'isMe': false, // Bu mesajı O attı
        'time': '${DateTime.now().hour}:${DateTime.now().minute}'
      });
    });
    
    // Tekrar kaydır
    Future.delayed(const Duration(milliseconds: 100), () {
      _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        titleSpacing: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: Row(
          children: [
            CircleAvatar(backgroundImage: NetworkImage(widget.userImage)),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.userName, style: const TextStyle(color: Colors.white, fontSize: 16)),
                const Text('Çevrimiçi', style: TextStyle(color: const Color(0xFFE0E0E0), fontSize: 12)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.video_call, color: Colors.white), onPressed: () {}),
          IconButton(icon: const Icon(Icons.call, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // MESAJ LİSTESİ
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isMe = msg['isMe'];
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe ? const Color(0xFFE0E0E0) : Colors.grey[800],
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(15),
                        topRight: const Radius.circular(15),
                        bottomLeft: isMe ? const Radius.circular(15) : const Radius.circular(0),
                        bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(15),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(msg['text'], style: const TextStyle(color: Colors.white, fontSize: 16)),
                        const SizedBox(height: 5),
                        Text(msg['time'], style: const TextStyle(color: Colors.white70, fontSize: 10)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          // YAZMA ALANI
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            color: Colors.grey[900],
            child: Row(
              children: [
                const Icon(Icons.add, color: const Color(0xFFE0E0E0)),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Mesaj yaz...',
                      hintStyle: TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: const Color(0xFFE0E0E0)),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}