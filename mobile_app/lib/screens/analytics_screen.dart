import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_client.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  _AnalyticsScreenState createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedPeriod = '30d'; // 7d, 30d, 90d, 1y
  String _selectedGroup = 'day'; // day, week, month
  
  List<dynamic> _revenueData = [];
  List<dynamic> _productData = [];
  Map<String, dynamic> _trafficData = {};
  
  @override
  void initState() {
    super.initState();
    _loadAllAnalytics();
  }
  
  Future<void> _loadAllAnalytics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final responses = await Future.wait([
        ApiClient.dio.get('/analytics/revenue', queryParameters: {'period': _selectedPeriod, 'group_by': _selectedGroup}),
        ApiClient.dio.get('/analytics/products/performance'),
        ApiClient.dio.get('/analytics/traffic'),
      ]);
      
      if (mounted) {
        setState(() {
          _revenueData = responses[0].data;
          _productData = responses[1].data;
          _trafficData = responses[2].data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  Widget _buildRevenueChart() {
    if (_revenueData.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Yeterli gelir verisi yok.')));
    }
    
    // Prepare spots
    List<FlSpot> spots = [];
    double maxX = _revenueData.length.toDouble() - 1;
    double maxY = 0;
    
    for (int i = 0; i < _revenueData.length; i++) {
      double rev = double.parse(_revenueData[i]['revenue'].toString());
      if (rev > maxY) maxY = rev;
      spots.add(FlSpot(i.toDouble(), rev));
    }
    
    // Safety padding for Y axis
    maxY = maxY > 0 ? maxY * 1.2 : 100;
    
    return AspectRatio(
      aspectRatio: 1.70,
      child: Padding(
        padding: const EdgeInsets.only(right: 18, left: 12, top: 24, bottom: 12),
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: true,
              horizontalInterval: maxY / 5 > 0 ? maxY / 5 : 20,
              verticalInterval: 1,
              getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey[800], strokeWidth: 1),
              getDrawingVerticalLine: (value) => FlLine(color: Colors.grey[800], strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  interval: _revenueData.length > 7 ? (_revenueData.length / 5).ceilToDouble() : 1,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index >= 0 && index < _revenueData.length) {
                      final dateStr = _revenueData[index]['date'].toString();
                      // e.g., 2023-10-01 -> 10/01
                      final shortDate = dateStr.length >= 10 ? '${dateStr.substring(5,7)}/${dateStr.substring(8,10)}' : dateStr;
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(shortDate, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: maxY / 5 > 0 ? maxY / 5 : 20,
                  getTitlesWidget: (value, meta) {
                    return Text('\$${value.toInt()}', style: const TextStyle(color: Colors.grey, fontSize: 10), textAlign: TextAlign.right);
                  },
                  reservedSize: 42,
                ),
              ),
            ),
            borderData: FlBorderData(show: true, border: Border.all(color: const Color(0xFF424242), width: 1)),
            minX: 0,
            maxX: maxX,
            minY: 0,
            maxY: maxY,
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: Theme.of(context).colorScheme.primary,
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductPerformance() {
    if (_productData.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Henüz ürün verisi yok.')));
    }
    
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _productData.length,
      separatorBuilder: (context, index) => const Divider(),
      itemBuilder: (context, index) {
        final perf = _productData[index];
        return ListTile(
          title: Text(perf['product_title'], style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('Görüntülenme: ${perf['views']} | Satış: ${perf['sales']}'),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('%${perf['conversion_rate']}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 16)),
              const Text('Dönüşüm', style: TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrafficOverview() {
    if (_trafficData.isEmpty) return const SizedBox.shrink();
    
    final referrers = _trafficData['top_referrers'] as List? ?? [];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Card(
                color: Theme.of(context).colorScheme.surfaceVariant,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('Toplam Ziyaret', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 8),
                      Text('${_trafficData['total_views'] ?? 0}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Card(
                color: Theme.of(context).colorScheme.surfaceVariant,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('Tekil Ziyaretçi', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 8),
                      Text('${_trafficData['unique_visitors'] ?? 0}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Trafik Kaynakları', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        if (referrers.isEmpty)
          const Text('Henüz yeterli kaynak verisi yok.', style: TextStyle(color: Colors.grey))
        else
          ...referrers.map((ref) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(ref['referrer'].toString() == 'direct' ? 'Doğrudan (Direct)' : ref['referrer'].toString()),
                Text('${ref['count']} ziyaret', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          )).toList(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Gelişmiş Analizler')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 16),
              Text('Veriler yüklenirken bir hata oluştu: $_errorMessage', textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: _loadAllAnalytics, child: const Text('Tekrar Dene')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Gelişmiş Analizler')),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadAllAnalytics,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Filters
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Gelir Grafiği', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      DropdownButton<String>(
                        value: _selectedPeriod,
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(value: '7d', child: Text('Son 7 Gün')),
                          DropdownMenuItem(value: '30d', child: Text('Son 30 Gün')),
                          DropdownMenuItem(value: '90d', child: Text('Son 90 Gün')),
                          DropdownMenuItem(value: '1y', child: Text('Son 1 Yıl')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedPeriod = val;
                              if (val == '7d' || val == '30d') _selectedGroup = 'day';
                              else if (val == '90d') _selectedGroup = 'week';
                              else _selectedGroup = 'month';
                            });
                            _loadAllAnalytics();
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Graph
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: _buildRevenueChart(),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  const Text('Mağaza Trafiği', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildTrafficOverview(),
                  
                  const SizedBox(height: 32),
                  const Text('Ürün Performansı', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: _buildProductPerformance(),
                    ),
                  ),
                  
                  const SizedBox(height: 100), // Bottom padding
                ],
              ),
            ),
          ),
    );
  }
}
