import 'dart:convert';

/// Thông tin tài khoản lấy từ máy chủ. Mật khẩu không còn nằm trên máy nữa:
/// máy chủ giữ bản băm bcrypt, app chỉ giữ token đăng nhập.
class TaiKhoan {
  final String email;
  final String hoTen;

  const TaiKhoan({required this.email, required this.hoTen});

  factory TaiKhoan.fromMap(Map<String, dynamic> map) => TaiKhoan(
    email: map['email'] as String,
    hoTen: (map['fullName'] as String?) ?? '',
  );

  String toJson() => jsonEncode({'email': email, 'fullName': hoTen});

  factory TaiKhoan.fromJson(String chuoi) =>
      TaiKhoan.fromMap(jsonDecode(chuoi) as Map<String, dynamic>);
}
