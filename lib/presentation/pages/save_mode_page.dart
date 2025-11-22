// lib/presentation/pages/save_mode_page.dart
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class SaveModePage extends StatefulWidget {
  @override
  _SaveModePageState createState() => _SaveModePageState();
}

class _SaveModePageState extends State<SaveModePage> {
  final _apiService = ApiService();
  Map<String, dynamic>? _saveModeStatus;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSaveModeStatus();
  }

  Future<void> _loadSaveModeStatus() async {
    try {
      final status = await _apiService.getSaveModeStatus();
      setState(() {
        _saveModeStatus = status;
        _isLoading = false;
      });
    } catch (e) {
      print('Error: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleSaveMode(bool enable) async {
    try {
      if (enable) {
        await _apiService.enableSaveMode('manual');
      } else {
        // await _apiService.disableSaveMode();
      }
      await _loadSaveModeStatus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(enable ? 'تم تفعيل وضع التوفير' : 'تم إيقاف وضع التوفير')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل التحديث: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('وضع التوفير')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(
                      _saveModeStatus?['save_mode'] == true
                          ? Icons.energy_savings_leaf
                          : Icons.power_off,
                      size: 64,
                      color: _saveModeStatus?['save_mode'] == true
                          ? Colors.green
                          : Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      _saveModeStatus?['save_mode'] == true
                          ? 'وضع التوفير مفعل'
                          : 'وضع التوفير غير مفعل',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_saveModeStatus?['reason'] != null)
                      Text('السبب: ${_saveModeStatus?['reason']}'),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _saveModeStatus?['save_mode'] == true
                      ? null
                      : () => _toggleSaveMode(true),
                  child: Text('تفعيل التوفير'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                ),
                ElevatedButton(
                  onPressed: _saveModeStatus?['save_mode'] == false
                      ? null
                      : () => _toggleSaveMode(false),
                  child: Text('إيقاف التوفير'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}