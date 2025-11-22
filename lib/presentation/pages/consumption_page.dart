// lib/presentation/pages/consumption_page.dart
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../services/api_service.dart';

class ConsumptionPage extends StatefulWidget {
  @override
  _ConsumptionPageState createState() => _ConsumptionPageState();
}

class _ConsumptionPageState extends State<ConsumptionPage> {
  final ApiService _apiService = ApiService();
  List<ConsumptionData> _hourlyData = [];
  List<ConsumptionData> _dailyData = [];
  List<ConsumptionData> _monthlyData = [];
  int _selectedTab = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConsumptionData();
  }

  Future<void> _loadConsumptionData() async {
    try {
      // بيانات ساعية (24 ساعة)
      _hourlyData = List.generate(24, (index) => ConsumptionData(
        period: '$index:00',
        consumption: (1 + index * 0.5 + (index % 3) * 0.8),
        timestamp: DateTime.now().subtract(Duration(hours: 23 - index)),
      ));

      // بيانات يومية (30 يوم)
      _dailyData = List.generate(30, (index) => ConsumptionData(
        period: '${index + 1}',
        consumption: (2 + index * 0.3 + (index % 7) * 1.2),
        timestamp: DateTime.now().subtract(Duration(days: 29 - index)),
      ));

      // بيانات شهرية (12 شهر)
      _monthlyData = List.generate(12, (index) => ConsumptionData(
        period: 'شهر ${index + 1}',
        consumption: (30 + index * 5 + (index % 3) * 8),
        timestamp: DateTime(2024, index + 1),
      ));

      setState(() => _isLoading = false);
    } catch (e) {
      print('Error loading consumption data: $e');
      setState(() => _isLoading = false);
    }
  }

  List<ConsumptionData> get _currentData {
    switch (_selectedTab) {
      case 0: return _hourlyData;
      case 1: return _dailyData;
      case 2: return _monthlyData;
      default: return _hourlyData;
    }
  }

  String get _chartTitle {
    switch (_selectedTab) {
      case 0: return 'الاستهلاك الساعي (كيلوواط/ساعة)';
      case 1: return 'الاستهلاك اليومي (كيلوواط/ساعة)';
      case 2: return 'الاستهلاك الشهري (كيلوواط/ساعة)';
      default: return 'الاستهلاك';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('الاستهلاك')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // 🔘 Tabs for different time periods
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Text('ساعي'),
                    selected: _selectedTab == 0,
                    onSelected: (selected) {
                      setState(() => _selectedTab = 0);
                    },
                  ),
                ),
                Expanded(
                  child: ChoiceChip(
                    label: Text('يومي'),
                    selected: _selectedTab == 1,
                    onSelected: (selected) {
                      setState(() => _selectedTab = 1);
                    },
                  ),
                ),
                Expanded(
                  child: ChoiceChip(
                    label: Text('شهري'),
                    selected: _selectedTab == 2,
                    onSelected: (selected) {
                      setState(() => _selectedTab = 2);
                    },
                  ),
                ),
              ],
            ),
          ),

          // 📈 Chart - التصحيح هنا
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: SfCartesianChart(
                title: ChartTitle(text: _chartTitle),
                primaryXAxis: CategoryAxis(),
                series: <CartesianSeries<ConsumptionData, String>>[ // ⬅️ تم التغيير هنا
                  ColumnSeries<ConsumptionData, String>(
                    dataSource: _currentData,
                    xValueMapper: (ConsumptionData data, _) => data.period,
                    yValueMapper: (ConsumptionData data, _) => data.consumption,
                    color: Colors.blue,
                    dataLabelSettings: DataLabelSettings(isVisible: true),
                  ),
                ],
              ),
            ),
          ),

          // 📊 Statistics Card
          Card(
            margin: EdgeInsets.all(16.0),
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text('الإحصائيات',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('المتوسط',
                          '${_calculateAverage().toStringAsFixed(2)} kWh'),
                      _buildStatItem('الأعلى',
                          '${_calculateMax().toStringAsFixed(2)} kWh'),
                      _buildStatItem('الأدنى',
                          '${_calculateMin().toStringAsFixed(2)} kWh'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String title, String value) {
    return Column(
      children: [
        Text(title, style: TextStyle(color: Colors.grey)),
        SizedBox(height: 4),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  double _calculateAverage() {
    if (_currentData.isEmpty) return 0;
    return _currentData.map((e) => e.consumption).reduce((a, b) => a + b) / _currentData.length;
  }

  double _calculateMax() {
    if (_currentData.isEmpty) return 0;
    return _currentData.map((e) => e.consumption).reduce((a, b) => a > b ? a : b);
  }

  double _calculateMin() {
    if (_currentData.isEmpty) return 0;
    return _currentData.map((e) => e.consumption).reduce((a, b) => a < b ? a : b);
  }
}

class ConsumptionData {
  final String period;
  final double consumption;
  final DateTime timestamp;

  ConsumptionData({
    required this.period,
    required this.consumption,
    required this.timestamp,
  });
}