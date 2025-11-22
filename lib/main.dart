// lib/main.dart
import 'package:flutter/material.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/register_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/consumption_page.dart';
import 'presentation/pages/save_mode_page.dart';
import 'presentation/pages/subscriptions_page.dart';
import 'presentation/pages/alerts_page.dart';
import 'presentation/pages/predictions_page.dart';
import 'services/api_service.dart';
import 'services/local_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(HEMSApp());
}

class HEMSApp extends StatelessWidget {
  final ApiService _apiService = ApiService();
  final LocalStorage _storage = LocalStorage();

  HEMSApp() {
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      print('🚀 بدء تهيئة التطبيق...');

      // ⬇️⬇️⬇️ استخدام initializeToken الجديدة بدل setToken
      await _apiService.initializeToken();

      final token = await _storage.getToken();
      if (token != null) {
        print('✅ تم تحميل Token من التخزين المحلي');
      } else {
        print('ℹ️ لا يوجد Token محفوظ');
      }
    } catch (e) {
      print('🔴 خطأ في تهيئة التطبيق: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HEMS - Energy Management',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Tajawal', // ⬅️ إضافة خط عربي
      ),
      initialRoute: '/splash', // ⬅️ تغيير لصفحة التحميل
      routes: {
        '/splash': (context) => SplashPage(apiService: _apiService, storage: _storage),
        '/': (context) => LoginPage(apiService: _apiService, storage: _storage),
        '/register': (context) => RegisterPage(),
        '/home': (context) => HomePage(),
        '/consumption': (context) => ConsumptionPage(),
        '/save-mode': (context) => SaveModePage(),
        '/subscriptions': (context) => SubscriptionsPage(),
        '/alerts': (context) => AlertsPage(),
        '/predictions': (context) => PredictionsPage(),
      },
    );
  }
}

// ⬇️⬇️⬇️ إضافة صفحة Splash جديدة
class SplashPage extends StatefulWidget {
  final ApiService apiService;
  final LocalStorage storage;

  SplashPage({required this.apiService, required this.storage});

  @override
  _SplashPageState createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    try {
      print('🔍 التحقق من حالة المصادقة...');

      // الانتظار قليلاً لعرض شاشة التحميل
      await Future.delayed(Duration(milliseconds: 1500));

      // التحقق من وجود token
      final token = await widget.storage.getToken();
      print('🔑 حالة الـ token: ${token != null ? "موجود" : "غير موجود"}');

      if (token != null) {
        print('✅ يوجد token، التحقق من صحته...');

        try {
          // محاولة جلب بيانات المستخدم للتحقق من صحة الـ token
          await widget.apiService.getCurrentUser();
          print('✅ الـ token صالح، التوجيه للصفحة الرئيسية');

          Navigator.pushReplacementNamed(context, '/home');
        } catch (e) {
          print('🔴 الـ token غير صالح: $e');
          print('🔄 التوجيه لصفحة Login');

          // مسح الـ token الغير صالح
          await widget.storage.clearToken();
          await widget.apiService.clearToken();

          Navigator.pushReplacementNamed(context, '/');
        }
      } else {
        print('🔴 لا يوجد token، التوجيه لصفحة Login');
        Navigator.pushReplacementNamed(context, '/');
      }
    } catch (e) {
      print('🔴 خطأ في التحقق من المصادقة: $e');
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.energy_savings_leaf,
              size: 80,
              color: Colors.white,
            ),
            SizedBox(height: 20),
            Text(
              'HEMS',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'نظام إدارة الطاقة المنزلية',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            SizedBox(height: 40),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
            SizedBox(height: 20),
            Text(
              'جاري التحميل...',
              style: TextStyle(
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ⬇️⬇️⬇️ تعديل LoginPage لاستقبال الـ services
class LoginPage extends StatefulWidget {
  final ApiService apiService;
  final LocalStorage storage;

  LoginPage({required this.apiService, required this.storage});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String _errorMessage = '';

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'الرجاء ملء جميع الحقول');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      print('🔐 محاولة تسجيل الدخول...');

      final response = await widget.apiService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      print('✅ تسجيل الدخول ناجح، التوجيه للصفحة الرئيسية');

      Navigator.pushReplacementNamed(context, '/home');

    } catch (e) {
      print('🔴 فشل تسجيل الدخول: $e');
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تسجيل الدخول'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.energy_savings_leaf,
              size: 80,
              color: Colors.blue,
            ),
            SizedBox(height: 20),
            Text(
              'مرحباً بعودتك',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'سجل الدخول لمتابعة استهلاكك',
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 30),

            if (_errorMessage.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error, color: Colors.red),
                    SizedBox(width: 8),
                    Expanded(child: Text(_errorMessage)),
                  ],
                ),
              ),
              SizedBox(height: 16),
            ],

            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'البريد الإلكتروني',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: 'كلمة المرور',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            SizedBox(height: 24),

            if (_isLoading) ...[
              CircularProgressIndicator(),
              SizedBox(height: 16),
            ] else ...[
              ElevatedButton(
                onPressed: _login,
                child: Text('تسجيل الدخول'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
            ],

            SizedBox(height: 16),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/register');
              },
              child: Text('إنشاء حساب جديد'),
            ),
          ],
        ),
      ),
    );
  }
}