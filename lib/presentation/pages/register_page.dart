// lib/presentation/pages/register_page.dart
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/local_storage.dart';
import '../../data/models/user_model.dart';

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  final _storage = LocalStorage();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _buildingTypeController = TextEditingController();
  final _meterIdController = TextEditingController();

  double _preferredTemp = 24.0;
  String? _energyGoal;
  String _selectedPlan = 'basic';
  bool _isLoading = false;

  final List<String> _buildingTypes = ['منزل', 'شقة', 'فيلا', 'مكتب', 'متجر'];
  final List<String> _energyGoals = ['توفير الطاقة', 'مراقبة الاستهلاك', 'التحكم بالأجهزة', 'جميع ما سبق'];
  Future<void> _register() async {
    print('بدء عملية التسجيل...');

    // التحقق من كل الحقول manually
    if (_nameController.text.isEmpty) {
      print('❌ حقل الاسم فارغ');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('الرجاء إدخال الاسم')),
      );
      return;
    }

    if (_emailController.text.isEmpty || !_emailController.text.contains('@')) {
      print('❌ حقل البريد الإلكتروني غير صحيح');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('البريد الإلكتروني غير صحيح')),
      );
      return;
    }

    if (_passwordController.text.length < 6) {
      print('❌ كلمة المرور أقل من 6 أحرف');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('كلمة المرور يجب أن تكون 6 أحرف على الأقل')),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      print('❌ كلمات المرور غير متطابقة');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('كلمات المرور غير متطابقة')),
      );
      return;
    }

    if (_buildingTypeController.text.isEmpty) {
      print('❌ نوع المبنى غير محدد');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('الرجاء اختيار نوع المبنى')),
      );
      return;
    }

    if (_meterIdController.text.isEmpty) {
      print('❌ رقم العداد فارغ');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('الرجاء إدخال رقم العداد')),
      );
      return;
    }

    print('✅ جميع الحقول صحيحة');
    setState(() => _isLoading = true);

    try {
      print('جاري إنشاء المستخدم...');

      final userData = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'building_type': _buildingTypeController.text,
        'preferred_temp': _preferredTemp,
        'energy_goal': _energyGoal,
        'meter_id': _meterIdController.text.trim(),
        'selected_plan': _selectedPlan,
      };

      print('بيانات المستخدم: $userData');

      // إنشاء المستخدم
      final user = await _apiService.register(userData, _passwordController.text);
      print('✅ تم إنشاء المستخدم: ${user.id}');

      // تسجيل الدخول تلقائياً بعد التسجيل
      print('جاري تسجيل الدخول...');
      final loginResponse = await _apiService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      print('✅ استجابة تسجيل الدخول: $loginResponse');

      await _storage.saveToken(loginResponse['access_token']);
      _apiService.setToken(loginResponse['access_token']);

      print('🎉 تم التسجيل بنجاح، الانتقال للصفحة الرئيسية...');
      Navigator.pushReplacementNamed(context, '/home');

    } catch (e) {
      print('🔴 حدث خطأ: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل إنشاء الحساب: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إنشاء حساب جديد'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 👤 Personal Information
              _buildSectionTitle('المعلومات الشخصية'),
              _buildTextField(
                controller: _nameController,
                label: 'الاسم بالكامل',
                icon: Icons.person,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال الاسم';
                  }
                  return null;
                },
              ),
              _buildTextField(
                controller: _emailController,
                label: 'البريد الإلكتروني',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال البريد الإلكتروني';
                  }
                  if (!value.contains('@')) {
                    return 'البريد الإلكتروني غير صحيح';
                  }
                  return null;
                },
              ),
              _buildTextField(
                controller: _passwordController,
                label: 'كلمة المرور',
                icon: Icons.lock,
                obscureText: true,
                validator: (value) {
                  if (value == null || value.length < 6) {
                    return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                  }
                  return null;
                },
              ),
              _buildTextField(
                controller: _confirmPasswordController,
                label: 'تأكيد كلمة المرور',
                icon: Icons.lock_outline,
                obscureText: true,
              ),

              // 🏠 Building Information
              _buildSectionTitle('معلومات المبنى'),
              _buildDropdown(
                label: 'نوع المبنى',
                value: _buildingTypeController.text.isEmpty ? null : _buildingTypeController.text,
                items: _buildingTypes,
                onChanged: (value) {
                  setState(() => _buildingTypeController.text = value!);
                },
                icon: Icons.home,
              ),
              _buildTextField(
                controller: _meterIdController,
                label: 'رقم العداد',
                icon: Icons.electrical_services,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال رقم العداد';
                  }
                  return null;
                },
              ),

              // 🌡️ Temperature Preference
              _buildSectionTitle('التفضيلات'),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.thermostat, color: Colors.blue),
                          SizedBox(width: 8),
                          Text('درجة الحرارة المفضلة'),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text('$_preferredTemp°C',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Slider(
                        value: _preferredTemp,
                        min: 15.0,
                        max: 30.0,
                        divisions: 15,
                        onChanged: (value) {
                          setState(() => _preferredTemp = value);
                        },
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('15°C', style: TextStyle(color: Colors.grey)),
                          Text('30°C', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // 🎯 Energy Goal
              _buildDropdown(
                label: 'الهدف من استخدام التطبيق',
                value: _energyGoal,
                items: _energyGoals,
                onChanged: (value) {
                  setState(() => _energyGoal = value);
                },
                icon: Icons.flag,
              ),

              // 📦 Subscription Plan
              _buildSectionTitle('اختيار الباقة'),
              _buildPlanSelector(),

              // ✅ Register Button
              SizedBox(height: 24),
              _isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _register,
                child: Text('إنشاء الحساب'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
              SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    required IconData icon,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(),
        ),
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'الرجاء اختيار $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildPlanSelector() {
    final List<Map<String, dynamic>> plans = [
      {'id': 'basic', 'name': 'الباقة الأساسية', 'kwh': 50, 'price': 10.0},
      {'id': 'standard', 'name': 'الباقة المتوسطة', 'kwh': 100, 'price': 18.0},
      {'id': 'premium', 'name': 'الباقة المميزة', 'kwh': 200, 'price': 30.0},
    ];

    return Column(
      children: plans.map((plan) => Card(
        margin: EdgeInsets.only(bottom: 8.0),
        color: _selectedPlan == plan['id'] ? Colors.blue[50] : null,
        child: RadioListTile<String>(
          title: Text(plan['name'] as String),
          subtitle: Text('${plan['kwh']} kWh - ${plan['price']}\$'),
          value: plan['id'] as String,
          groupValue: _selectedPlan,
          onChanged: (String? value) {
            if (value != null) {
              setState(() => _selectedPlan = value);
            }
          },
        ),
      )).toList(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _buildingTypeController.dispose();
    _meterIdController.dispose();
    super.dispose();
  }
}