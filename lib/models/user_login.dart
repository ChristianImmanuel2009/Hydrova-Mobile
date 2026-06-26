// models/user_login.dart

class UserLogin {
  final String token;
  final String role;

  UserLogin({required this.token, required this.role});

  factory UserLogin.fromJson(Map<String, dynamic> json) {
    return UserLogin(
      token: json['token'] ?? '',
      role: json['role'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'role': role,
      };
}
