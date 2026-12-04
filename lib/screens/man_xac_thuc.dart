import 'package:flutter/material.dart';
import '../main.dart';

class AuthScreen extends StatefulWidget {
  final bool dangKy; // true: mở thẳng tab Đăng ký

  const AuthScreen({super.key, this.dangKy = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late bool _dangKy;
  final _ten = TextEditingController();
  final _email = TextEditingController();
  final _matKhau = TextEditingController();
  final _xacNhan = TextEditingController();
  bool _anMatKhau = true;
  String? _loi;

  @override
  void initState() {
    super.initState();
    _dangKy = widget.dangKy;
  }

  @override
  void dispose() {
    _ten.dispose();
    _email.dispose();
    _matKhau.dispose();
    _xacNhan.dispose();
    super.dispose();
  }

  void _gui() {
    final email = _email.text.trim();
    final mk = _matKhau.text;
    String? loi;

    if (_dangKy && _ten.text.trim().isEmpty) {
      loi = 'Vui lòng nhập tên hiển thị';
    } else if (!email.contains('@') || !email.contains('.')) {
      loi = 'Email không hợp lệ';
    } else if (mk.length < 6) {
      loi = 'Mật khẩu cần ít nhất 6 ký tự';
    } else if (_dangKy && mk != _xacNhan.text) {
      loi = 'Mật khẩu xác nhận không khớp';
    }

    setState(() => _loi = loi);
    if (loi != null) return;

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(_dangKy
            ? 'Đăng ký thành công (bản demo)!'
            : 'Đăng nhập thành công (bản demo)!'),
      ),
    );
  }

  InputDecoration _kieuO(String nhan, IconData icon, {Widget? duoi}) {
    return InputDecoration(
      labelText: nhan,
      prefixIcon: Icon(icon, color: kXanhBien),
      suffixIcon: duoi,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: kXanhNhat),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: kXanhNhat),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: kXanhBien, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kNenTrang,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Phần đầu: nền xanh + linh vật
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [kXanhBien, Color(0xFF64B5F6)],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_back_ios_new,
                                size: 20, color: kXanhDam),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const LinhVatMay(size: 110),
                      const SizedBox(height: 12),
                      Text(
                        _dangKy ? 'Tạo tài khoản mới' : 'Chào mừng trở lại!',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _dangKy
                            ? 'Cùng Mây học tiếng Nhật mỗi ngày'
                            : 'Đăng nhập để lưu tiến độ học của bạn',
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Biểu mẫu
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      if (_dangKy) ...[
                        TextField(
                          controller: _ten,
                          decoration: _kieuO('Tên hiển thị', Icons.person),
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _kieuO('Email', Icons.email),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _matKhau,
                        obscureText: _anMatKhau,
                        decoration: _kieuO(
                          'Mật khẩu',
                          Icons.lock,
                          duoi: IconButton(
                            icon: Icon(
                              _anMatKhau
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.grey,
                            ),
                            onPressed: () =>
                                setState(() => _anMatKhau = !_anMatKhau),
                          ),
                        ),
                      ),
                      if (_dangKy) ...[
                        const SizedBox(height: 16),
                        TextField(
                          controller: _xacNhan,
                          obscureText: _anMatKhau,
                          decoration:
                          _kieuO('Xác nhận mật khẩu', Icons.lock_outline),
                        ),
                      ],
                      if (_loi != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          _loi!,
                          style: TextStyle(
                            color: Colors.red.shade600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kXanhBien,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          onPressed: _gui,
                          child: Text(
                            _dangKy ? 'Đăng ký' : 'Đăng nhập',
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => setState(() {
                          _dangKy = !_dangKy;
                          _loi = null;
                        }),
                        child: Text(
                          _dangKy
                              ? 'Đã có tài khoản? Đăng nhập'
                              : 'Chưa có tài khoản? Đăng ký',
                          style: const TextStyle(
                            color: kXanhBien,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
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
