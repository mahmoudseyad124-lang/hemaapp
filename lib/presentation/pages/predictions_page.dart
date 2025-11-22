// lib/presentation/pages/predictions_page.dart
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class PredictionsPage extends StatefulWidget {
  @override
  _PredictionsPageState createState() => _PredictionsPageState();
}

class _PredictionsPageState extends State<PredictionsPage> {
  final ApiService _apiService = ApiService();
  List<dynamic> _predictions = [];
  bool _isLoading = true;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _loadPredictions();
  }

  Future<void> _loadPredictions() async {
    try {
      // بيانات تجريبية - في التطبيق الحقيقي بتكون من ال API
      await Future.delayed(Duration(seconds: 1));

      setState(() {
        _predictions = [
          {
            'id': '1',
            'prediction_type': 'يومي',
            'suggestions': [
              'تقليل استخدام المكيف خلال ساعات الذروة',
              'تشغيل السخان في الصباح الباكر',
              'إغلاق الأجهزة غير المستخدمة'
            ],
            'timestamp': DateTime.now().subtract(Duration(hours: 2)),
          },
          {
            'id': '2',
            'prediction_type': 'أسبوعي',
            'suggestions': [
              'متوقع زيادة الاستهلاك بنسبة 15% هذا الأسبوع',
              'تفعيل وضع التوفير يوم الخميس والجمعة'
            ],
            'timestamp': DateTime.now().subtract(Duration(days: 1)),
          },
        ];
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading predictions: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _refreshPrediction() async {
    setState(() => _isRefreshing = true);

    try {
      // محاكاة طلب تنبؤ جديد من ال AI
      await Future.delayed(Duration(seconds: 2));

      final newPrediction = {
        'id': '${_predictions.length + 1}',
        'prediction_type': 'يومي',
        'suggestions': [
          'استهلاكك أقل من المتوسط اليوم',
          'حافظ على هذا المستوى من التوفير',
          'افحص العداد للتأكد من القراءات'
        ],
        'timestamp': DateTime.now(),
      };

      setState(() {
        _predictions.insert(0, newPrediction);
        _isRefreshing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم إنشاء تنبؤ جديد بنجاح')),
      );
    } catch (e) {
      setState(() => _isRefreshing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل إنشاء التنبؤ: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('التنبؤات الذكية')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // 🔄 Refresh Button
          Padding(
            padding: EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: _isRefreshing ? null : _refreshPrediction,
              icon: _isRefreshing
                  ? CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  : Icon(Icons.autorenew),
              label: Text(_isRefreshing ? 'جاري الإنشاء...' : 'إنشاء تنبؤ جديد'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: Size(double.infinity, 50),
              ),
            ),
          ),

          // 📋 Predictions List
          Expanded(
            child: _predictions.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.psychology, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('لا توجد تنبؤات بعد'),
                  SizedBox(height: 8),
                  Text('انقر على زر "إنشاء تنبؤ جديد"'),
                ],
              ),
            )
                : ListView.builder(
              itemCount: _predictions.length,
              itemBuilder: (context, index) {
                final prediction = _predictions[index];
                return _buildPredictionCard(prediction);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionCard(Map<String, dynamic> prediction) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.psychology, color: Colors.purple),
                SizedBox(width: 8),
                Text(
                  'تنبؤ ${prediction['prediction_type']}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Spacer(),
                Text(
                  _formatDate(prediction['timestamp']),
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            SizedBox(height: 12),
            Text('التوصيات:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            ...prediction['suggestions'].map<Widget>((suggestion) => Padding(
              padding: EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 16),
                  SizedBox(width: 8),
                  Expanded(child: Text(suggestion)),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.hour}:${date.minute.toString().padLeft(2, '0')} - ${date.day}/${date.month}/${date.year}';
  }
}