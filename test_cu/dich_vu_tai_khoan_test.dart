import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_japan/models/tai_khoan.dart';
import 'package:app_japan/services/dich_vu_tai_khoan.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('TC01 đăng ký thành công và tự đăng nhập', () async {
    final loi = await AuthService.dangKy(email: 'a@gmail.com', matKhau: '123456', hoTen: 'An');
    expect(loi, isNull);
    final tk = await AuthService.layTaiKhoanHienTai();
    expect(tk?.email, 'a@gmail.com');
  });

  test('TC02 đăng ký trùng email bị từ chối (không phân biệt hoa thường)', () async {
    await AuthService.dangKy(email: 'a@gmail.com', matKhau: '123456');
    final loi = await AuthService.dangKy(email: ' A@Gmail.com ', matKhau: 'abcdef');
    expect(loi, 'Email này đã được đăng ký');
  });

  test('TC03 đăng nhập đúng mật khẩu', () async {
    await AuthService.dangKy(email: 'a@gmail.com', matKhau: '123456');
    await AuthService.dangXuat();
    final loi = await AuthService.dangNhap(email: 'a@gmail.com', matKhau: '123456');
    expect(loi, isNull);
    expect((await AuthService.layTaiKhoanHienTai())?.email, 'a@gmail.com');
  });

  test('TC04 đăng nhập sai mật khẩu', () async {
    await AuthService.dangKy(email: 'a@gmail.com', matKhau: '123456');
    await AuthService.dangXuat();
    final loi = await AuthService.dangNhap(email: 'a@gmail.com', matKhau: 'sai');
    expect(loi, 'Sai mật khẩu');
    expect(await AuthService.layTaiKhoanHienTai(), isNull);
  });

  test('TC05 đăng nhập email chưa đăng ký', () async {
    final loi = await AuthService.dangNhap(email: 'khong@co.com', matKhau: '123456');
    expect(loi, 'Email chưa được đăng ký');
  });

  test('TC06 đăng xuất xóa phiên', () async {
    await AuthService.dangKy(email: 'a@gmail.com', matKhau: '123456');
    await AuthService.dangXuat();
    expect(await AuthService.layTaiKhoanHienTai(), isNull);
  });

  test('TC07 mật khẩu không lưu dạng chữ thường (băm SHA-256 + muối)', () {
    final tk = TaiKhoan.moi(email: 'a@gmail.com', matKhau: '123456');
    expect(tk.bamMatKhau, isNot('123456'));
    expect(tk.bamMatKhau.length, 64);
    expect(tk.khopMatKhau('123456'), isTrue);
    expect(tk.khopMatKhau('654321'), isFalse);
  });
}
