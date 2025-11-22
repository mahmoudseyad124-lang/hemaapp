// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../data/models/user_model.dart';
import 'local_storage.dart'; // ⬅️ إضافة الاستيراد

class ApiService {
  static const String baseUrl = "http://192.168.0.31:8000/api/v1";
  final LocalStorage _localStorage = LocalStorage(); // ⬅️ إضافة الـ dependency
  String? _token;

  // ⬇️⬇️⬇️ دالة جديدة لتهيئة الـ token من التخزين المحلي
  Future<void> initializeToken() async {
    try {
      _token = await _localStorage.getToken();
      print('🔑 Token المسترجع: ${_token != null ? "موجود" : "غير موجود"}');
      if (_token != null) {
        print('📝 Token: ${_token!.substring(0, 20)}...');
      }
    } catch (e) {
      print('🔴 خطأ في استرجاع Token: $e');
    }
  }

  // ⬇️⬇️⬇️ تعديل دالة setToken لحفظ الـ token في التخزين المحلي
  Future<void> setToken(String token) async {
    _token = token;
    await _localStorage.saveToken(token);
    print('💾 تم حفظ Token في التخزين المحلي');
    print('📝 Token الجديد: ${token.substring(0, 20)}...');
  }

  // ⬇️⬇️⬇️ إضافة دالة لمسح الـ token
  Future<void> clearToken() async {
    _token = null;
    await _localStorage.clearToken();
    print('🗑️ تم مسح Token');
  }

  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
    };

    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
      print('🔐 إضافة Authorization header');
    } else {
      print('⚠️ لا يوجد Token متاح للطلب');
    }

    return headers;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print('🌐 إرسال طلب تسجيل الدخول إلى: $baseUrl/auth/login');

      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: 'username=${Uri.encodeComponent(email)}&password=${Uri.encodeComponent(password)}',
      );

      print('🔵 كود استجابة الدخول: ${response.statusCode}');
      print('🔵 محتوى استجابة الدخول: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // ⬇️⬇️⬇️ التأكد من وجود token في الاستجابة
        final token = responseData['access_token'];
        if (token != null) {
          await setToken(token); // ⬅️ استخدام الدالة المعدلة
          print('✅ تم تسجيل الدخول وحفظ Token بنجاح!');
        } else {
          print('🔴 لم يتم استلام Token من الخادم');
          throw Exception('لم يتم استلام Token من الخادم');
        }

        return responseData;
      } else if (response.statusCode == 401) {
        print('🔴 خطأ 401 - غير مصرح');
        throw Exception('البريد الإلكتروني أو كلمة المرور غير صحيحة');
      } else {
        print('🔴 خطأ غير متوقع: ${response.statusCode}');
        final errorBody = response.body;
        print('🔴 تفاصيل الخطأ: $errorBody');
        throw Exception('خطأ في الخادم: ${response.statusCode}');
      }
    } catch (e) {
      print('🔴 خطأ في الاتصال: $e');
      throw Exception('فشل في الاتصال بالخادم: $e');
    }
  }

  Future<User> register(Map<String, dynamic> userData, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/register'),
      headers: _headers,
      body: jsonEncode({
        'name': userData['name'],
        'email': userData['email'],
        'password': password,
        'building_type': userData['building_type'],
        'preferred_temp': userData['preferred_temp'],
        'energy_goal': userData['energy_goal'],
        'meter_id': userData['meter_id'],
        'selected_plan': userData['selected_plan'],
      }),
    );

    print('🔵 استجابة التسجيل: ${response.statusCode}');
    print('🔵 محتوى الاستجابة: ${response.body}');

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      print('🔵 بيانات المستخدم المستلمة: $responseData');
      return User.fromJson(responseData);
    } else {
      final error = jsonDecode(response.body);
      print('🔴 خطأ في التسجيل: $error');
      throw Exception(error['detail'] ?? 'فشل إنشاء الحساب');
    }
  }

  // ⬇️⬇️⬇️ تحسين دالة getCurrentUser بإضافة معالجة أخطاء أفضل
  Future<User> getCurrentUser() async {
    try {
      print('👤 جاري جلب بيانات المستخدم...');
      print('🔐 الـ headers المرسلة: $_headers');

      final response = await http.get(
        Uri.parse('$baseUrl/users/me'),
        headers: _headers,
      );

      print('🔵 كود استجابة بيانات المستخدم: ${response.statusCode}');

      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        print('✅ تم جلب بيانات المستخدم بنجاح: ${userData['name']}');
        return User.fromJson(userData);
      } else if (response.statusCode == 403) {
        print('🔴 خطأ 403 - صلاحية منتهية أو غير مصرح');
        throw Exception('صلاحية الدخول منتهية، يرجى تسجيل الدخول مرة أخرى');
      } else if (response.statusCode == 401) {
        print('🔴 خطأ 401 - غير مصرح');
        throw Exception('غير مصرح بالدخول، يرجى تسجيل الدخول');
      } else {
        print('🔴 خطأ في جلب بيانات المستخدم: ${response.statusCode}');
        print('🔴 تفاصيل الخطأ: ${response.body}');
        throw Exception('فشل جلب بيانات المستخدم: ${response.statusCode}');
      }
    } catch (e) {
      print('🔴 خطأ في الاتصال بجلب بيانات المستخدم: $e');
      throw Exception('فشل في الاتصال بالخادم: $e');
    }
  }

  // باقي الدوال تبقى كما هي...
  Future<List<dynamic>> getAvailablePlans() async {
    final response = await http.get(
      Uri.parse('$baseUrl/subscriptions/plans'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('فشل جلب الباقات');
    }
  }

  Future<Map<String, dynamic>> getActiveSubscription() async {
    final response = await http.get(
      Uri.parse('$baseUrl/subscriptions/active'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('فشل جلب بيانات الاشتراك');
    }
  }

  Future<double> getTodayConsumption(String userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/consumptions/user/$userId/today'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['total_consumption_kwh'].toDouble();
    } else {
      throw Exception('فشل جلب استهلاك اليوم');
    }
  }

  Future<List<dynamic>> getLatestAlerts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/alerts/latest'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body)['alerts'];
    } else {
      throw Exception('فشل جلب التنبيهات');
    }
  }

  Future<Map<String, dynamic>> getSaveModeStatus() async {
    final response = await http.get(
      Uri.parse('$baseUrl/devices/save_mode/status'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('فشل جلب حالة وضع التوفير');
    }
  }

  Future<void> enableSaveMode(String reason) async {
    final response = await http.post(
      Uri.parse('$baseUrl/devices/save_mode'),
      headers: _headers,
      body: jsonEncode({'reason': reason}),
    );

    if (response.statusCode != 200) {
      throw Exception('فشل تفعيل وضع التوفير');
    }
  }

  // ⬇️⬇️⬇️ إضافة دالة disableSaveMode المفقودة
  Future<void> disableSaveMode() async {
    final response = await http.delete(
      Uri.parse('$baseUrl/devices/save_mode'),
      headers: _headers,
    );

    if (response.statusCode != 200) {
      throw Exception('فشل إيقاف وضع التوفير');
    }
  }
}