import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../services/api_client.dart';

class DancerVideoCard extends StatefulWidget {
  final Map<String, dynamic> dancerData;

  const DancerVideoCard({super.key, required this.dancerData});

  @override
  State<DancerVideoCard> createState() => _DancerVideoCardState();
}

class _DancerVideoCardState extends State<DancerVideoCard> {
  VideoPlayerController? _controller;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  void _initVideo() {
    // If user has a videoUrl, use it. Otherwise use a placeholder or fallback to avatar.
    final videoUrl = widget.dancerData['videoUrl'];
    if (videoUrl != null && videoUrl.toString().isNotEmpty) {
      _controller = VideoPlayerController.networkUrl(Uri.parse(ApiClient.fixImageUrl(videoUrl)))
        ..initialize().then((_) {
          setState(() {
            _isVideoInitialized = true;
          });
          _controller!.setVolume(0.0); // Sessiz
          _controller!.setLooping(true); // Döngüsel
          _controller!.play();
        }).catchError((err) {
          debugPrint('Video error: $err');
        });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(25),
        boxShadow: widget.dancerData['is_partner'] == true || widget.dancerData['membership_type'] == 'Gold' 
        ? [
            const BoxShadow(
              color: Color(0x66C0C0C0), // Silver glow with opacity
              blurRadius: 30,
              spreadRadius: 8
            )
          ]
        : [
          BoxShadow(
            color: Colors.white.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 2
          )
        ],
        border: Border.all(
          color: widget.dancerData['is_partner'] == true || widget.dancerData['membership_type'] == 'Gold'
              ? const Color(0xFFC0C0C0) 
              : Colors.white24,
          width: widget.dancerData['is_partner'] == true || widget.dancerData['membership_type'] == 'Gold' ? 2.5 : 1.0,
        ), // Silver glowing border or subtle white border
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background Video or Avatar Fallback
          if (_controller != null && _isVideoInitialized)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller!.value.size.width,
                height: _controller!.value.size.height,
                child: VideoPlayer(_controller!),
              ),
            )
          else
            Image.network(
              ApiClient.fixImageUrl(widget.dancerData['avatar'] ?? 'profile_default.jpg'),
              fit: BoxFit.cover,
              colorBlendMode: BlendMode.darken,
              color: Colors.black38,
            ),
          
          // Gradient Overlay
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.transparent, Colors.black87],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.5, 1.0],
              ),
            ),
          ),

          // Info Layout
          Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFC0C0C0)),
                      ),
                      child: Text(
                        widget.dancerData['danceStyle'] ?? 'Mix',
                        style: const TextStyle(color: Color(0xFFC0C0C0), fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        widget.dancerData['level'] ?? 'Genel',
                        style: TextStyle(color: Colors.grey.shade300, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      widget.dancerData['fullName'] ?? 'Gizemli Dansçı',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        shadows: [Shadow(color: Colors.black, blurRadius: 15)],
                      ),
                    ),
                    if (widget.dancerData['isVerified'] == true) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.white54, blurRadius: 8, spreadRadius: 1)
                          ],
                        ),
                        child: const Icon(Icons.verified, color: Color(0xFFC0C0C0), size: 18),
                      ),
                    ],
                    if (widget.dancerData['tier'] != null && widget.dancerData['tier'] != 'Bronze') ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFC0C0C0), width: 1.5),
                          boxShadow: [
                            const BoxShadow(color: Color(0x99C0C0C0), blurRadius: 12, spreadRadius: 2)
                          ],
                        ),
                        child: Text(
                          widget.dancerData['tier'].toString().toUpperCase(),
                          style: const TextStyle(
                            color: Color(0xFFC0C0C0),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '"${widget.dancerData['bio'] ?? 'Dans etmeyi çok seviyorum!'}"',
                  style: TextStyle(
                    color: Colors.grey.shade400, // Silver tone
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 30), // Padding for swiper buttons
              ],
            ),
          ),
        ],
      ),
    );
  }
}
