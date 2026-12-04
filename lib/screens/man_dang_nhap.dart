import 'package:flutter/material.dart';
import '../main.dart';
import '../services/dich_vu_tai_khoan.dart';
import '../services/kho_luu_tru.dart';
import '../widgets/linh_vat_kumoji.dart';

// Màn hình đăng nhập + đăng ký gộp chung: bấm link ở cuối để chuyển qua lại
class LoginScreen extends StatefulWidget {
  final bool dangKy; // true: mở thẳng ở chế độ Đăng ký
  final bool tuTaiKhoan; // true: mở từ tab Tài khoản, xong chỉ quay lại

  const LoginScreen({super.key, this.dangKy = false, this.tuTaiKhoan = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const Color _xanh = Color(0xFF1E88E5);
  static const Color _xanhNhat = Color(0xFF64B5F6);
  static const Color _nen = Color(0xFFF4FAFF);

  late bool _laDangKy;
  bool _anMatKhau = true;
  bool _anNhapLai = true;
  bool _dangXuLy = false; // true trong lúc đang kiểm tra, chặn bấm nhiều lần

  final _tenCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _matKhauCtrl = TextEditingController();
  final _nhapLaiCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _laDangKy = widget.dangKy;
  }

  @override
  void dispose() {
    _tenCtrl.dispose();
    _emailCtrl.dispose();
    _matKhauCtrl.dispose();
    _nhapLaiCtrl.dispose();
    super.dispose();
  }

  void _doiCheDo() {
    setState(() {
      _laDangKy = !_laDangKy;
      _matKhauCtrl.clear();
      _nhapLaiCtrl.clear();
    });
  }

  void _thongBao(String noiDung) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(noiDung)));
  }

  Future<void> _gui() async {
    if (_dangXuLy) return;

    final email = _emailCtrl.text.trim();
    final matKhau = _matKhauCtrl.text;

    // Kiểm tra dữ liệu nhập vào
    if (_laDangKy && _tenCtrl.text.trim().isEmpty) {
      _thongBao('Vui lòng nhập họ tên');
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      _thongBao('Email không hợp lệ');
      return;
    }
    if (matKhau.length < 6) {
      _thongBao('Mật khẩu phải có ít nhất 6 ký tự');
      return;
    }
    if (_laDangKy && matKhau != _nhapLaiCtrl.text) {
      _thongBao('Mật khẩu nhập lại không khớp');
      return;
    }

    // Đăng ký hoặc đăng nhập thật. Trả về null nếu thành công,
    // ngược lại là thông báo lỗi (ví dụ "Sai mật khẩu").
    setState(() => _dangXuLy = true);
    final loi = _laDangKy
        ? await AuthService.dangKy(
      email: email,
      matKhau: matKhau,
      hoTen: _tenCtrl.text,
    )
        : await AuthService.dangNhap(email: email, matKhau: matKhau);

    if (!mounted) return;
    setState(() => _dangXuLy = false);

    if (loi != null) {
      _thongBao(loi);
      return;
    }

    // Thành công: coi như đã làm quen xong, lần sau vào thẳng trang chủ
    await KhoLuuTru.danhDauXongOnboarding();
    if (!mounted) return;

    // Mở từ tab Tài khoản: chỉ quay lại tab đó
    if (widget.tuTaiKhoan) {
      Navigator.pop(context);
      return;
    }

    // Vào ứng dụng và xoá các màn trước đó
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MainScreen()),
          (route) => false,
    );
  }

  Widget _oNhap({
    required TextEditingController controller,
    required String goiY,
    required IconData icon,
    bool laMatKhau = false,
    bool dangAn = false,
    VoidCallback? onDoiAn,
    TextInputType? kieu,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3F2FD)),
      ),
      child: TextField(
        controller: controller,
        obscureText: laMatKhau && dangAn,
        keyboardType: kieu,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: goiY,
          hintStyle: TextStyle(color: Colors.grey.shade600),
          prefixIcon: Icon(icon, color: _xanh),
          suffixIcon: laMatKhau
              ? IconButton(
            icon: Icon(
              dangAn ? Icons.visibility_off : Icons.visibility,
              color: Colors.grey.shade600,
            ),
            onPressed: onDoiAn,
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _nen,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Phần đầu xanh có linh vật
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 32),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_xanh, _xanhNhat],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 0, 0),
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 26,
                          child: IconButton(
                            icon: const Icon(Icons.chevron_left, color: _xanh, size: 30),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const CloudMascot(size: 100),
                    const SizedBox(height: 20),
                    Text(
                      _laDangKy ? 'Tạo tài khoản mới!' : 'Chào mừng trở lại!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _laDangKy
                          ? 'Đăng ký để bắt đầu học và lưu tiến độ'
                          : 'Đăng nhập để lưu tiến độ học của bạn',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

            // Form
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
                  child: Column(
                    children: [
                      if (_laDangKy) ...[
                        _oNhap(
                          controller: _tenCtrl,
                          goiY: 'Họ tên',
                          icon: Icons.person,
                        ),
                        const SizedBox(height: 16),
                      ],
                      _oNhap(
                        controller: _emailCtrl,
                        goiY: 'Email',
                        icon: Icons.email,
                        kieu: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      _oNhap(
                        controller: _matKhauCtrl,
                        goiY: 'Mật khẩu',
                        icon: Icons.lock,
                        laMatKhau: true,
                        dangAn: _anMatKhau,
                        onDoiAn: () => setState(() => _anMatKhau = !_anMatKhau),
                      ),
                      if (_laDangKy) ...[
                        const SizedBox(height: 16),
                        _oNhap(
                          controller: _nhapLaiCtrl,
                          goiY: 'Nhập lại mật khẩu',
                          icon: Icons.lock_outline,
                          laMatKhau: true,
                          dangAn: _anNhapLai,
                          onDoiAn: () => setState(() => _anNhapLai = !_anNhapLai),
                        ),
                      ],
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 64,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _xanh,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32),
                            ),
                          ),
                          onPressed: _dangXuLy ? null : _gui,
                          child: _dangXuLy
                              ? const SizedBox(
                            width: 26,
                            height: 26,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Colors.white,
                            ),
                          )
                              : Text(
                            _laDangKy ? 'Đăng ký' : 'Đăng nhập',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: _dangXuLy ? null : _doiCheDo,
                        child: Text(
                          _laDangKy
                              ? 'Đã có tài khoản? Đăng nhập'
                              : 'Chưa có tài khoản? Đăng ký',
                          style: const TextStyle(
                            color: _xanh,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}