// lib/presentation/pages/alerts_page.dart
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/api_service.dart';

class AlertsPage extends StatefulWidget {
  @override
  _AlertsPageState createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  final ApiService _apiService = ApiService();
  List<dynamic> _alerts = [];
  bool _isLoading = true;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    try {
      // بيانات تجريبية للتنبيهات
      await Future.delayed(Duration(seconds: 1));

      setState(() {
        _alerts = [
          {
            'id': '1',
            'alert_type': 'WARNING',
            'percentage': 20.0,
            'message': 'الباقة عند 20% المتبقية',
            'timestamp': DateTime.now().subtract(Duration(hours: 2)),
            'read': false,
          },
          {
            'id': '2',
            'alert_type': 'CRITICAL',
            'percentage': 10.0,
            'message': 'الباقة عند 10% - تم تفعيل وضع التوفير',
            'timestamp': DateTime.now().subtract(Duration(days: 1)),
            'read': true,
          },
          {
            'id': '3',
            'alert_type': 'FINAL',
            'percentage': 5.0,
            'message': 'الباقة عند 5% - يلزم اتخاذ إجراء فوري',
            'timestamp': DateTime.now().subtract(Duration(days: 3)),
            'read': true,
          },
        ];
        _unreadCount = _alerts.where((alert) => !alert['read']).length;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading alerts: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _markAsRead(String alertId) async {
    setState(() {
      final alert = _alerts.firstWhere((a) => a['id'] == alertId);
      alert['read'] = true;
      _unreadCount = _alerts.where((alert) => !alert['read']).length;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم تحديد التنبيه كمقروء')),
    );
  }

  Future<void> _markAllAsRead() async {
    setState(() {
      for (var alert in _alerts) {
        alert['read'] = true;
      }
      _unreadCount = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم تحديد جميع التنبيهات كمقروءة')),
    );
  }

  Color _getAlertColor(String alertType) {
    switch (alertType) {
      case 'WARNING': return Colors.orange;
      case 'CRITICAL': return Colors.red;
      case 'FINAL': return Colors.purple;
      default: return Colors.grey;
    }
  }

  IconData _getAlertIcon(String alertType) {
    switch (alertType) {
      case 'WARNING': return Icons.warning;
      case 'CRITICAL': return Icons.error;
      case 'FINAL': return Icons.notification_important;
      default: return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('التنبيهات'),
        actions: [
          if (_unreadCount > 0) ...[
            Badge(
              label: Text(_unreadCount.toString()),
              child: IconButton(
                icon: Icon(Icons.mark_email_read),
                onPressed: _markAllAsRead,
              ),
            ),
            SizedBox(width: 8),
          ],
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // 📊 Alerts Summary
          if (_alerts.isNotEmpty)
            Card(
              margin: EdgeInsets.all(16.0),
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryItem('المجموع', _alerts.length.toString()),
                    _buildSummaryItem('غير مقروء', _unreadCount.toString()),
                    _buildSummaryItem('مقروء', (_alerts.length - _unreadCount).toString()),
                  ],
                ),
              ),
            ),

          // 📋 Alerts List
          Expanded(
            child: _alerts.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('لا توجد تنبيهات'),
                ],
              ),
            )
                : ListView.builder(
              itemCount: _alerts.length,
              itemBuilder: (context, index) {
                final alert = _alerts[index];
                return _buildAlertCard(alert);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value) {
    return Column(
      children: [
        Text(title, style: TextStyle(color: Colors.grey)),
        SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildAlertCard(Map<String, dynamic> alert) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: alert['read'] ? Colors.grey[50] : Colors.blue[50],
      child: ListTile(
        leading: Icon(
          _getAlertIcon(alert['alert_type']),
          color: _getAlertColor(alert['alert_type']),
        ),
        title: Text(alert['message']),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text('النسبة: ${alert['percentage']}%'),
            Text(_formatDate(alert['timestamp']),
                style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        trailing: !alert['read']
            ? IconButton(
          icon: Icon(Icons.mark_email_read, color: Colors.blue),
          onPressed: () => _markAsRead(alert['id']),
        )
            : Icon(Icons.check_circle, color: Colors.green),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    } else {
      return 'منذ ${difference.inDays} يوم';
    }
  }
}