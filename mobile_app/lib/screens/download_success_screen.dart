import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class DownloadSuccessScreen extends StatelessWidget {
  final String? downloadUrl;

  const DownloadSuccessScreen({Key? key, this.downloadUrl}) : super(key: key);

  Future<void> _downloadFile(BuildContext context) async {
    if (downloadUrl == null) return;
    
    final uri = Uri.parse(downloadUrl!);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('İndirme bağlantısı açılamadı.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              
              // Success Icon
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFBDBDBD).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_outline, color: const Color(0xFFBDBDBD), size: 100),
              ),
              const SizedBox(height: 32),
              
              // Text
              const Text(
                'Ödemeniz Alındı!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Siparişiniz başarıyla tamamlandı. İndirme bağlantınız kayıtlı e-posta adresinize de gönderildi.',
                style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
                textAlign: TextAlign.center,
              ),
              
              const Spacer(),
              
              // Buttons
              if (downloadUrl != null) ...[
                ElevatedButton.icon(
                  onPressed: () => _downloadFile(context),
                  icon: const Icon(Icons.download),
                  label: const Text('Hemen İndir', style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFFBDBDBD),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              OutlinedButton(
                onPressed: () {
                  // Assuming we want to pop all the way back or go to a known good state. 
                  // In a real app we might pass the slug to go back to the exact store
                  // For now, simple router pop if we can, else just go home.
                  context.go('/'); 
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Mağazaya Dön', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
