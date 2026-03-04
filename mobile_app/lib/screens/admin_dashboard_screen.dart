import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import 'package:flutter/services.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService _authService = AuthService();
  
  Map<String, dynamic>? _stats;
  String? _storeSlug;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      // Get user profile for store slug
      final meResp = await ApiClient.dio.get('/auth/me');
      final store = meResp.data['store'];
      setState(() {
        _storeSlug = store != null ? store['slug'] : null;
      });

      // Get stats
      final statsResp = await ApiClient.dio.get('/dashboard/stats');
      setState(() {
        _stats = statsResp.data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = "Veriler yüklenemedi: $e";
        _isLoading = false;
      });
    }
  }

  void _copyStoreLink() {
    if (_storeSlug != null) {
      // In a real app config, this would be your frontend dynamic host
      final url = "https://creatorcommerce.app/store/$_storeSlug"; 
      Clipboard.setData(ClipboardData(text: url));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mağaza bağlantısı kopyalandı!')),
      );
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dashboard')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error!, style: const TextStyle(color: Colors.red)),
              ElevatedButton(onPressed: _loadDashboardData, child: const Text('Tekrar Dene'))
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Creator Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: _logout,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Store Link Card
              if (_storeSlug != null)
                Card(
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  child: ListTile(
                    leading: const Icon(Icons.store),
                    title: const Text('Mağaza Bağlantısı'),
                    subtitle: Text('creatorcommerce.app/store/$_storeSlug'),
                    trailing: IconButton(
                      icon: const Icon(Icons.copy),
                      onPressed: _copyStoreLink,
                    ),
                  ),
                ),
              const SizedBox(height: 24),

              // Stats Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.5,
                children: [
                  _buildStatCard('Toplam Gelir', '\$${_stats!['total_revenue'].toStringAsFixed(2)}', Icons.attach_money),
                  _buildStatCard('Bu Ay', '\$${_stats!['revenue_this_month'].toStringAsFixed(2)}', Icons.trending_up),
                  _buildStatCard('Toplam Sipariş', '${_stats!['total_orders']}', Icons.shopping_bag),
                  _buildStatCard('Ürün Sayısı', '${_stats!['total_products']}', Icons.inventory_2),
                ],
              ),
              const SizedBox(height: 32),

              // Recent Orders
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Son Siparişler', style: Theme.of(context).textTheme.titleLarge),
                  TextButton(
                    onPressed: () {
                      // Navigate to full orders page
                    },
                    child: const Text('Tümünü Gör'),
                  )
                ],
              ),
              const SizedBox(height: 8),
              _buildRecentOrders(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/products/create');
        },
        icon: const Icon(Icons.add),
        label: const Text('Yeni Ürün'),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentOrders() {
    final recentOrders = _stats!['recent_orders'] as List;
    if (recentOrders.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Center(child: Text('Henüz siparişiniz bulunmuyor.')),
        ),
      );
    }

    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: recentOrders.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final order = recentOrders[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              child: const Icon(Icons.shopping_cart, size: 20),
            ),
            title: Text(order['product_title']),
            subtitle: Text(order['buyer_email']),
            trailing: Text(
              '\$${order['amount'].toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold, color: const Color(0xFFBDBDBD)),
            ),
          );
        },
      ),
    );
  }
}
