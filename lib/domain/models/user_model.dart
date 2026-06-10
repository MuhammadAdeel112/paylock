/// Represents an authenticated user in the system.
class UserModel {
  final String id;
  final String email;
  final String name;
  final String deviceId;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.deviceId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      deviceId: json['device_id'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'device_id': deviceId,
    };
  }
}
