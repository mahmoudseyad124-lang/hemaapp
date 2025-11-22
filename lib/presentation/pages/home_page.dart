// lib/presentation/pages/home_page.dart
import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/local_storage.dart'; // ⬅️ إضافة الاستيراد

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _apiService = ApiService();
  final _localStorage = LocalStorage(); // ⬅️ إضافة الـ localStorage
  User? _currentUser;
  Map<String, dynamic>? _subscription;
  double _todayConsumption = 0.0;
  List<dynamic> _alerts = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _initializeAndLoadData();
  }

  // ⬇️⬇️⬇️ دالة جديدة لتهيئة الـ service ثم تحميل البيانات
  Future<void> _initializeAndLoadData() async {
    try {
      print('🔄 بدء تهيئة الصفحة الرئيسية...');
      await _apiService.initializeToken(); // ⬅️ تهيئة الـ token أولاً
      await _loadData();
    } catch (e) {
      print('🔴 خطأ في تهيئة الصفحة: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'خطأ في التهيئة: $e';
      });
    }
  }

  Future<void> _loadData() async {
    try {
      print('📡 جاري تحميل بيانات الصفحة الرئيسية...');

      // ⬇️⬇️⬇️ التحقق من وجود token أولاً
      final token = await _localStorage.getToken();
      if (token == null) {
        print('🔴 لا يوجد token - إعادة التوجيه لصفحة Login');
        _redirectToLogin();
        return;
      }

      print('🔑 Token موجود، جاري جلب البيانات...');

      // تحميل البيانات بالتوازي لتحسين الأداء
      final results = await Future.wait([
        _apiService.getCurrentUser(),
        _apiService.getActiveSubscription().catchError((e) {
          print('⚠️ خطأ في جلب الاشتراك: $e');
          return null; // الاشتراك اختياري
        }),
        _apiService.getLatestAlerts().catchError((e) {
          print('⚠️ خطأ في جلب التنبيهات: $e');
          return []; // التنبيهات اختيارية
        }),
      ], eagerError: false);

      final user = results[0] as User;

      // ⬇️⬇️⬇️ جلب استهلاك اليوم باستخدام user ID
      double consumption = 0.0;
      try {
        consumption = await _apiService.getTodayConsumption(user.id);
        print('⚡ استهلاك اليوم: $consumption kWh');
      } catch (e) {
        print('⚠️ خطأ في جلب الاستهلاك: $e');
        consumption = 0.0;
      }

      setState(() {
        _currentUser = user;
        _subscription = results[1] as Map<String, dynamic>?;
        _alerts = results[2] as List<dynamic>;
        _todayConsumption = consumption;
        _isLoading = false;
        _errorMessage = '';
      });

      print('✅ تم تحميل جميع بيانات الصفحة الرئيسية بنجاح');

    } catch (e) {
      print('🔴 خطأ في تحميل البيانات: $e');

      // ⬇️⬇️⬇️ معالجة الأخطاء الخاصة بالمصادقة
      if (e.toString().contains('403') ||
          e.toString().contains('401') ||
          e.toString().contains('صلاحية') ||
          e.toString().contains('غير مصرح')) {
        print('🔴 خطأ مصادقة - إعادة التوجيه لصفحة Login');
        _redirectToLogin();
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'فشل تحميل البيانات: $e';
        });
      }
    }
  }

  // ⬇️⬇️⬇️ دالة لإعادة التوجيه لصفحة Login
  void _redirectToLogin() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.pushReplacementNamed(context, '/login');
    });
  }

  // ⬇️⬇️⬇️ دالة لتسجيل الخروج
  Future<void> _logout() async {
    try {
      await _localStorage.clearToken();
      await _apiService.clearToken();
      print('✅ تم تسجيل الخروج بنجاح');
      _redirectToLogin();
    } catch (e) {
      print('🔴 خطأ في تسجيل الخروج: $e');
    }
  }

  // ⬇️⬇️⬇️ دالة لإعادة تحميل البيانات مع إعادة المصادقة
  Future<void> _reloadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('جاري تحميل البيانات...'),
            ],
          ),
        ),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('الرئيسية - HEMS')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red),
              SizedBox(height: 16),
              Text(
                'حدث خطأ',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(
                  _errorMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _reloadData,
                child: Text('إعادة المحاولة'),
              ),
              SizedBox(height: 16),
              TextButton(
                onPressed: _logout,
                child: Text('تسجيل الدخول مرة أخرى'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('الرئيسية - HEMS'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _reloadData,
            tooltip: 'تحديث البيانات',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _logout();
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('تسجيل الخروج'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 👤 User Info Card
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مرحباً, ${_currentUser?.name ?? "زائر"}',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    if (_currentUser?.buildingType != null)
                      Text('المبنى: ${_currentUser!.buildingType}'),
                    if (_currentUser?.preferredTemp != null)
                      Text('درجة الحرارة المفضلة: ${_currentUser!.preferredTemp}°C'),
                    if (_currentUser?.email != null)
                      Text('البريد الإلكتروني: ${_currentUser!.email}'),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // ⚡ Today's Consumption
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'استهلاك اليوم',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '$_todayConsumption kWh',
                      style: TextStyle(fontSize: 24, color: Colors.blue),
                    ),
                    SizedBox(height: 8),
                    Text(
                      _getConsumptionStatus(_todayConsumption),
                      style: TextStyle(
                        color: _getConsumptionColor(_todayConsumption),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // 📦 Subscription Status
            if (_subscription != null) ...[
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الباقة الحالية',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Text('${_subscription!['plan_name']}'),
                      Text('المتبقي: ${_subscription!['remaining_kwh']} kWh'),
                      SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: _subscription!['remaining_kwh'] / _subscription!['total_kwh'],
                        backgroundColor: Colors.grey[300],
                        color: _getProgressColor(_subscription!['remaining_kwh'] / _subscription!['total_kwh']),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),
            ],

            // 🔔 Alerts
            if (_alerts.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'التنبيهات',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${_alerts.length}',
                              style: TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      ..._alerts.map((alert) => ListTile(
                        leading: Icon(
                          _getAlertIcon(alert['alert_type']),
                          color: _getAlertColor(alert['alert_type']),
                        ),
                        title: Text(alert['message'] ?? 'تنبيه'),
                        subtitle: Text(alert['alert_type'] ?? 'عام'),
                        trailing: Text(
                          _formatAlertTime(alert['timestamp']),
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      )).toList(),
                    ],
                  ),
                ),
              ),
            ],

            // 📊 Quick Stats (إضافة جديدة)
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'نظرة سريعة',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildQuickStat('الأجهزة النشطة', '5', Icons.devices),
                        _buildQuickStat('وضع التوفير', 'مفعل', Icons.energy_savings_leaf),
                        _buildQuickStat('كفاءة الطاقة', '85%', Icons.analytics),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // 🔧 Bottom Navigation
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.show_chart), label: 'الاستهلاك'),
          BottomNavigationBarItem(icon: Icon(Icons.energy_savings_leaf), label: 'وضع التوفير'),
          BottomNavigationBarItem(icon: Icon(Icons.subscriptions), label: 'الباقات'),
        ],
        onTap: (index) {
          switch (index) {
            case 1:
              Navigator.pushNamed(context, '/consumption');
              break;
            case 2:
              Navigator.pushNamed(context, '/save-mode');
              break;
            case 3:
              Navigator.pushNamed(context, '/subscriptions');
              break;
          }
        },
      ),
    );
  }

  // ⬇️⬇️⬇️ دوال مساعدة جديدة
  Widget _buildQuickStat(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 32, color: Colors.blue),
        SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(title, style: TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  String _getConsumptionStatus(double consumption) {
    if (consumption < 5) return 'استهلاك منخفض ✓';
    if (consumption < 15) return 'استهلاك متوسط';
    return 'استهلاك مرتفع ⚠️';
  }

  Color _getConsumptionColor(double consumption) {
    if (consumption < 5) return Colors.green;
    if (consumption < 15) return Colors.orange;
    return Colors.red;
  }

  Color _getProgressColor(double ratio) {
    if (ratio > 0.5) return Colors.green;
    if (ratio > 0.2) return Colors.orange;
    return Colors.red;
  }

  IconData _getAlertIcon(String alertType) {
    switch (alertType) {
      case 'high_consumption': return Icons.warning;
      case 'device_offline': return Icons.offline_bolt;
      case 'save_mode': return Icons.energy_savings_leaf;
      default: return Icons.info;
    }
  }

  Color _getAlertColor(String alertType) {
    switch (alertType) {
      case 'high_consumption': return Colors.orange;
      case 'device_offline': return Colors.red;
      case 'save_mode': return Colors.blue;
      default: return Colors.grey;
    }
  }

  String _formatAlertTime(dynamic timestamp) {
    if (timestamp == null) return 'الآن';
    try {
      final date = DateTime.parse(timestamp.toString());
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inMinutes < 1) return 'الآن';
      if (difference.inMinutes < 60) return '${difference.inMinutes} د';
      if (difference.inHours < 24) return '${difference.inHours} س';
      return '${difference.inDays} ي';
    } catch (e) {
      return 'الآن';
    }
  }
}