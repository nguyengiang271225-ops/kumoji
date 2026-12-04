import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_japan/services/kho_luu_tru.dart';
import 'gia_lap_secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    giaLapSecureStorage(); // chưa có token: không gọi API, chỉ lưu trên máy
  });

  test('TC16 bật/tắt yêu thích và lưu lại', () async {
    expect(await KhoLuuTru.doiYeuThich('ねこ'), isTrue);
    expect(await KhoLuuTru.layYeuThich(), {'ねこ'});
    expect(await KhoLuuTru.doiYeuThich('ねこ'), isFalse);
    expect(await KhoLuuTru.layYeuThich(), isEmpty);
  });

  test('TC17 lưu kết quả quiz và lấy điểm cao nhất', () async {
    await KhoLuuTru.luuKetQuaQuiz(
      KetQuaQuiz(boDe: 'N5', diem: 6, tong: 10, thoiGian: DateTime(2026, 11, 1)),
    );
    await KhoLuuTru.luuKetQuaQuiz(
      KetQuaQuiz(boDe: 'N5', diem: 9, tong: 10, thoiGian: DateTime(2026, 11, 2)),
    );
    final ds = await KhoLuuTru.layKetQuaQuiz();
    expect(ds.length, 2);
    expect(ds.first.diem, 9); // mới nhất ở đầu
    expect(await KhoLuuTru.layDiemCaoNhat('N5'), 9);
    expect(await KhoLuuTru.layDiemCaoNhat('N4'), 0);
  });

  test('TC18 phần trăm điểm quiz', () {
    final kq = KetQuaQuiz(boDe: 'N5', diem: 7, tong: 10, thoiGian: DateTime(2026, 11, 1));
    expect(kq.phanTram, 70);
  });

  test('TC19 ghi nhận học hôm nay cộng exp', () async {
    await KhoLuuTru.ghiNhanHocHomNay(DateTime(2026, 11, 1));
    await KhoLuuTru.ghiNhanHocHomNay(DateTime(2026, 11, 1));
    final exp = await KhoLuuTru.layExpTheoNgay();
    expect(exp['2026-11-01'], KhoLuuTru.expMoiLanHoc * 2);
    expect((await KhoLuuTru.layNgayHoc()).length, 1);
  });
}