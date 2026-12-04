import '../models/tai_khoan.dart';
import 'api_client.dart';

/// Đăng ký / đăng nhập qua RESTful API (JWT).
///
/// Các hàm dangKy và dangNhap trả về null nếu thành công,
/// ngược lại trả về thông báo lỗi để hiển thị cho người dùng.
class AuthService {
  static Future<String?> dangKy({
    required String email,
    required String matKhau,
    String hoTen = '',
  }) {
    return _xacThuc('/auth/register', {
      'email': email,
      'password': matKhau,
      'fullName': hoTen,
    });
  }

  static Future<String?> dangNhap({
    required String email,
    required String matKhau,
  }) {
    return _xacThuc('/auth/login', {'email': email, 'password': matKhau});
  }

  static Future<String?> _xacThuc(String duongDan, Map<String, dynamic> body) async {
    try {
      final kq = await ApiClient.goi('POST', duongDan, body: body, canToken: false)
          as Map<String, dynamic>;
      final tk = TaiKhoan.fromMap(kq['user'] as Map<String, dynamic>);
      await ApiClient.luuPhien(kq['token'] as String, tk.toJson());
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  /// Tài khoản đang đăng nhập, hoặc null nếu chưa đăng nhập hoặc phiên đã hết hạn.
  static Future<TaiKhoan?> layTaiKhoanHienTai() async {
    if (await ApiClient.layToken() == null) return null;
    try {
      final kq = await ApiClient.goi('GET', '/auth/me') as Map<String, dynamic>;
      final tk = TaiKhoan.fromMap(kq['user'] as Map<String, dynamic>);
      await ApiClient.luuPhien((await ApiClient.layToken())!, tk.toJson());
      return tk;
    } on ApiException catch (e) {
      if (e.statusCode != null) return null; // máy chủ từ chối token (đã bị xóa phiên)
      // Mất mạng: vẫn hiện tài khoản đã lưu từ lần đăng nhập trước.
      final daLuu = await ApiClient.layNguoiDungDaLuu();
      return daLuu == null ? null : TaiKhoan.fromJson(daLuu);
    }
  }

  static Future<void> dangXuat() => ApiClient.xoaPhien();
}
