// models/user.dart
// Modelo de dados do usuário

class User {
  final String id;
  String name;
  String email;
  String phone;
  String password;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });
}
