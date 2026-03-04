import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/store.dart';

class StoreHeader extends StatelessWidget {
  final StoreSettings store;

  const StoreHeader({Key? key, required this.store}) : super(key: key);

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 24),
        // Avatar
        CircleAvatar(
          radius: 50,
          backgroundColor: Colors.grey[800],
          backgroundImage: store.avatarUrl != null ? CachedNetworkImageProvider(store.avatarUrl!) : null,
          child: store.avatarUrl == null
              ? const Icon(Icons.person, size: 50, color: Colors.white54)
              : null,
        ),
        const SizedBox(height: 16),
        
        // Display Name
        Text(
          store.displayName ?? '@\${store.slug}',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        
        // Bio
        if (store.bio != null && store.bio!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              store.bio!,
              style: TextStyle(fontSize: 16, color: Colors.grey[400]),
              textAlign: TextAlign.center,
            ),
          ),
        ],

        // Social Links
        if (store.socialLinks != null && store.socialLinks!.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: store.socialLinks!.entries.map((entry) {
              IconData iconData = Icons.link;
              if (entry.key.toLowerCase().contains('instagram')) iconData = Icons.camera_alt;
              if (entry.key.toLowerCase().contains('twitter') || entry.key.toLowerCase().contains('x')) iconData = Icons.alternate_email;
              if (entry.key.toLowerCase().contains('youtube')) iconData = Icons.play_circle_fill;
              
              return IconButton(
                icon: Icon(iconData),
                onPressed: () => _launchURL(entry.value),
                color: Theme.of(context).primaryColor,
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}
