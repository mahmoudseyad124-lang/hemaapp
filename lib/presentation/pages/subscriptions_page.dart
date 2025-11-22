// lib/presentation/pages/subscriptions_page.dart
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class SubscriptionsPage extends StatefulWidget {
  @override
  _SubscriptionsPageState createState() => _SubscriptionsPageState();
}

class _SubscriptionsPageState extends State<SubscriptionsPage> {
  final ApiService _apiService = ApiService();
  List<dynamic> _plans = [];
  Map<String, dynamic>? _activeSubscription;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // بيانات تجريبية للباقات
      await Future.delayed(Duration(seconds: 1));

      setState(() {
        _plans = [
          {
            'id': 'basic',
            'name': 'الباقة الأساسية',
            'total_kwh': 50,
            'price': 10.0,
            'duration_days': 30,
            'features': [
              'تقارير استهلاك أساسية',
              'مراقبة الاستهلاك اليومي'
            ],
          },
          {
            'id': 'standard',
            'name': 'الباقة المتوسطة',
            'total_kwh': 100,
            'price': 18.0,
            'duration_days': 30,
            'features': [
              'تقارير استهلاك أساسية',
              'مراقبة الاستهلاك اليومي',
              'تنبيهات الاستهلاك',
              'وضع التوفير التلقائي'
            ],
          },
          {
            'id': 'premium',
            'name': 'الباقة المميزة',
            'total_kwh': 200,
            'price': 30.0,
            'duration_days': 30,
            'features': [
              'تقارير استهلاك أساسية',
              'مراقبة الاستهلاك اليومي',
              'تنبيهات الاستهلاك',
              'وضع التوفير التلقائي',
              'التنبؤات الذكية',
              'دعم فني مميز'
            ],
          },
        ];

        _activeSubscription = {
          'plan_id': 'basic',
          'plan_name': 'الباقة الأساسية',
          'remaining_kwh': 35.5,
          'total_kwh': 50,
          'end_date': DateTime.now().add(Duration(days: 15)),
        };

        _isLoading = false;
      });
    } catch (e) {
      print('Error loading subscriptions: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _upgradePlan(String planId) async {
    try {
      // محاكاة ترقية الباقة
      await Future.delayed(Duration(seconds: 2));

      final selectedPlan = _plans.firstWhere((plan) => plan['id'] == planId);

      setState(() {
        _activeSubscription = {
          'plan_id': planId,
          'plan_name': selectedPlan['name'],
          'remaining_kwh': selectedPlan['total_kwh'],
          'total_kwh': selectedPlan['total_kwh'],
          'end_date': DateTime.now().add(Duration(days: 30)),
        };
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم الترقية إلى ${selectedPlan['name']} بنجاح')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل الترقية: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('الباقات والاشتراكات')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📋 Current Subscription
            if (_activeSubscription != null) ...[
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الباقة الحالية',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 12),
                      Text(_activeSubscription!['plan_name'],
                          style: TextStyle(fontSize: 16)),
                      SizedBox(height: 8),
                      Text('الطاقة المتبقية: ${_activeSubscription!['remaining_kwh']} kWh / ${_activeSubscription!['total_kwh']} kWh'),
                      SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: _activeSubscription!['remaining_kwh'] / _activeSubscription!['total_kwh'],
                        backgroundColor: Colors.grey[300],
                        color: _getProgressColor(_activeSubscription!['remaining_kwh'] / _activeSubscription!['total_kwh']),
                      ),
                      SizedBox(height: 8),
                      Text('تنتهي في: ${_formatDate(_activeSubscription!['end_date'])}'),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24),
            ],

            // 🎯 Available Plans
            Text('الباقات المتاحة',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            ..._plans.map((plan) => _buildPlanCard(plan)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard(Map<String, dynamic> plan) {
    final bool isCurrentPlan = _activeSubscription?['plan_id'] == plan['id'];

    return Card(
      margin: EdgeInsets.only(bottom: 16.0),
      color: isCurrentPlan ? Colors.blue[50] : null,
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(plan['name'],
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Spacer(),
                if (isCurrentPlan)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('الحالية',
                        style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
              ],
            ),
            SizedBox(height: 8),
            Text('${plan['total_kwh']} kWh',
                style: TextStyle(fontSize: 16, color: Colors.blue)),
            SizedBox(height: 8),
            Text('${plan['price']} \$ / ${plan['duration_days']} يوم',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            ...plan['features'].map<Widget>((feature) => Padding(
              padding: EdgeInsets.symmetric(vertical: 2.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check, color: Colors.green, size: 16),
                  SizedBox(width: 8),
                  Expanded(child: Text(feature)),
                ],
              ),
            )).toList(),
            SizedBox(height: 16),
            if (!isCurrentPlan)
              ElevatedButton(
                onPressed: () => _upgradePlan(plan['id']),
                child: Text('الترقية إلى هذه الباقة'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getProgressColor(double ratio) {
    if (ratio > 0.5) return Colors.green;
    if (ratio > 0.2) return Colors.orange;
    return Colors.red;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}