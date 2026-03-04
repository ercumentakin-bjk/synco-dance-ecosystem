import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
// Mevcut Ekranlar
import 'splash_screen.dart';
import 'home_screen.dart';
// F1-5 Yeni Ekranlar
import 'screens/public_store_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/download_success_screen.dart';
// F1-6 Dashboard / Creator Ekranları
import 'screens/creator_shell_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/product_list_screen.dart';
import 'screens/product_create_screen.dart';
import 'screens/store_settings_screen.dart';

void main() {
  debugPrint('MAIN LOADED');
  runApp(const MyApp());
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/store/:slug',
      builder: (context, state) {
        final slug = state.pathParameters['slug']!;
        return PublicStoreScreen(slug: slug);
      },
      routes: [
        GoRoute(
          path: 'product/:id',
          builder: (context, state) {
             final productId = state.pathParameters['id']!;
             return ProductDetailScreen(productId: productId);
          },
        ),
      ]
    ),
    GoRoute(
      path: '/checkout/:id',
      builder: (context, state) {
        final productId = state.pathParameters['id']!;
        return CheckoutScreen(productId: productId);
      },
    ),
    GoRoute(
      path: '/download-success',
      builder: (context, state) {
        final downloadUrl = state.extra as String?;
        return DownloadSuccessScreen(downloadUrl: downloadUrl);
      },
    ),
    // Creator flow with Bottom Navigation Bar Shell
    ShellRoute(
      builder: (context, state, child) {
         return CreatorShellScreen(child: child);
      },
      routes: [
         GoRoute(
           path: '/dashboard',
           builder: (context, state) => const DashboardScreen(),
         ),
         GoRoute(
           path: '/products',
           builder: (context, state) => const ProductListScreen(),
           routes: [
             GoRoute(
               path: 'create',
               builder: (context, state) => const ProductCreateScreen(),
             ),
             // Assuming edit screen exists or will be tied to create screen. 
             // We can map edit back to create or a separate edit screen if needed.
           ]
         ),
         GoRoute(
           path: '/settings',
           builder: (context, state) => const StoreSettingsScreen(),
         )
      ]
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('ROOT BUILD');
    return MaterialApp.router(
      debugShowCheckedModeBanner: false, 
      title: 'CreatorCommerce', 
      
      // 🎨 GENEL TEMA AYARLARI 
      theme: ThemeData(
        brightness: Brightness.dark, 
        primaryColor: const Color(0xFFC0C0C0),
        scaffoldBackgroundColor: Colors.black, 
        canvasColor: Colors.black,
        
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
          bodyLarge: TextStyle(color: Colors.white),
        ),
        
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          elevation: 0, 
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFC0C0C0),
          secondary: Colors.white,
          surface: Colors.black,
          background: Colors.black,
        ),
      ),
      
      // GoRouter Configuration
      routerConfig: _router,
    );
  }
}
