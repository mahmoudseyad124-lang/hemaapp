// lib/data/models/user_model.dart
class User {
  final String id;
  final String name;
  final String email;
  final String buildingType;
  final double preferredTemp;
  final String? energyGoal;
  final bool saveMode;
  final String meterId;
  final String selectedPlan;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.buildingType,
    required this.preferredTemp,
    this.energyGoal,
    required this.saveMode,
    required this.meterId,
    required this.selectedPlan,
  });

  // في lib/data/models/user_model.dart
  factory User.fromJson(Map<String, dynamic> json) {
    print('🟡 تحويل JSON إلى User: $json');

    return User(
      id: json['id']?.toString() ?? '', // ⬅️ تأكد من التحويل لـ String
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      buildingType: json['building_type']?.toString() ?? '',
      preferredTemp: (json['preferred_temp'] is num)
          ? (json['preferred_temp'] as num).toDouble()
          : 24.0,
      energyGoal: json['energy_goal']?.toString(),
      saveMode: json['save_mode'] == true,
      meterId: json['meter_id']?.toString() ?? '',
      selectedPlan: json['selected_plan']?.toString() ?? 'basic',
    );
  }
}