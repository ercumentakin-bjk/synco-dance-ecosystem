import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../models/store.dart';
import '../services/store_service.dart';
import '../widgets/store_header.dart';
import '../widgets/product_card.dart';

class PublicStoreScreen extends StatefulWidget {
  final String slug;

  const PublicStoreScreen({Key? key, required this.slug}) : super(key: key);

  @override
  State<PublicStoreScreen> createState() => _PublicStoreScreenState();
}

class _PublicStoreScreenState extends State<PublicStoreScreen> {
  final StoreService _storeService = StoreService();
  StoreData? _storeProfile;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadStore();
  }

  Future<void> _loadStore() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final profile = await _storeService.getStore(widget.slug);
      if (mounted) {
        setState(() {
          _storeProfile = profile;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    if (_storeProfile == null) {
       return const Scaffold(body: Center(child: Text('Mağaza bulunamadı')));
    }

    final store = _storeProfile!.settings;
    final products = _storeProfile!.products;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadStore,
          child: CustomScrollView(
            slivers: [
              // Use generic App Bar or leave it bare for 'bio-link' feel
              SliverToBoxAdapter(
                child: StoreHeader(store: store),
              ),
              if (products.isEmpty)
                const SliverFillRemaining(
                  child: Center(child: Text('Bu mağazada henüz ürün yok.')),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.75, // Adjust based on your card design
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final product = products[index];
                        return ProductCard(
                          product: product,
                          onTap: () {
                            context.push('/store/\${store.slug}/product/\${product.id}');
                          },
                        );
                      },
                      childCount: products.length,
                    ),
                  ),
                ),
                // Add bottom padding
                const SliverToBoxAdapter(child: SizedBox(height: 48)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 24),
              Shimmer.fromColors(
                 baseColor: const Color(0xFF424242),
                 highlightColor: Colors.grey[700]!,
                 child: Column(
                   children: [
                     const CircleAvatar(radius: 50),
                     const SizedBox(height: 16),
                     Container(width: 200, height: 24, color: Colors.white),
                     const SizedBox(height: 8),
                     Container(width: 300, height: 16, color: Colors.white),
                     const SizedBox(height: 16),
                     Row(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: List.generate(3, (i) => const Padding(
                         padding: EdgeInsets.symmetric(horizontal: 8.0),
                         child: CircleAvatar(radius: 20),
                       )),
                     ),
                   ],
                 ),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Shimmer.fromColors(
                  baseColor: const Color(0xFF424242),
                  highlightColor: Colors.grey[700]!,
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: 4,
                    itemBuilder: (_, __) => Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16)
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      )
    );
  }

  Widget _buildErrorState() {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Bir hata oluştu:\\n\$_errorMessage',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loadStore,
                child: const Text('Tekrar Dene'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
