import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'config/api_config.dart';

class MatchChatScreen extends StatefulWidget {
  final Map<String, dynamic> matchUser; 
  final String currentUserId;

  const MatchChatScreen({super.key, required this.matchUser, required this.currentUserId});

  @override
  MatchChatScreenState createState() => MatchChatScreenState();
}

class MatchChatScreenState extends State<MatchChatScreen> {
  late IO.Socket socket;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  late String matchRoomId;

  @override
  void initState() {
    super.initState();
    // Unique room ID based on both user IDs to ensure they always join the same room
    final ids = [widget.currentUserId, widget.matchUser['id']];
    ids.sort();
    matchRoomId = 'match_${ids[0]}_${ids[1]}';
    _initSocket();
  }

  void _initSocket() {
    socket = IO.io(ApiConfig.baseUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    socket.connect();

    socket.onConnect((_) {
      debugPrint('MATCH CHAT: Connected to Socket.IO');
      socket.emit('joinRoom', {'roomId': matchRoomId, 'userId': widget.currentUserId});
    });

    socket.on('newMessage', (data) {
      if (mounted) {
        setState(() {
          _messages.add(Map<String, dynamic>.from(data));
        });
        _scrollToBottom();
      }
    });

    socket.onDisconnect((_) => debugPrint('MATCH CHAT: Disconnected from Socket.IO'));
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final messageData = {
      'roomId': matchRoomId,
      'senderId': widget.currentUserId,
      'text': _messageController.text.trim(),
      'timestamp': DateTime.now().toIso8601String(),
    };

    socket.emit('sendMessage', messageData);
    _messageController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    socket.disconnect();
    socket.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: NetworkImage(widget.matchUser['avatar'] != null && widget.matchUser['avatar'].toString().isNotEmpty && !widget.matchUser['avatar'].toString().contains('pravatar.cc') ? widget.matchUser['avatar'] : '${ApiConfig.baseUrl}/uploads/massimo_lusso_portrait_1.jpg'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.matchUser['fullName'] ?? 'Kullanıcı', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const Text('Matched \u2022 Online', style: TextStyle(color: Colors.cyanAccent, fontSize: 11)),
                ],
              ),
            )
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.more_vert, color: Colors.white54), onPressed: () {})
        ],
      ),
      body: Column(
        children: [
          // Sohbet Başlangıç Uygunluk Metni
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Text('${widget.matchUser['fullName']} ile eşleştin. İlk mesajı sen gönder!', style: const TextStyle(color: Colors.white38, fontSize: 12, fontStyle: FontStyle.italic)),
          ),
          
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg['senderId'] == widget.currentUserId;

                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.cyanAccent.withOpacity(0.15) : Colors.grey[900],
                      border: Border.all(color: isMe ? Colors.cyanAccent.withOpacity(0.5) : Colors.transparent),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(5),
                        bottomRight: isMe ? const Radius.circular(5) : const Radius.circular(20),
                      ),
                    ),
                    child: Text(
                      msg['text'] ?? '',
                      style: TextStyle(color: isMe ? Colors.cyanAccent : Colors.white, fontSize: 15),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Mesaj Gönderme Kutusu
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              border: const Border(top: BorderSide(color: Colors.white10)),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: Colors.white54),
                    onPressed: () {},
                  ),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Bir mesaj yaz...',
                        hintStyle: TextStyle(color: Colors.grey[600]),
                        filled: true,
                        fillColor: Colors.black,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.cyanAccent),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.black, size: 20),
                      onPressed: _sendMessage,
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
