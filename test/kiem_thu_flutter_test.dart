import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_japan/models/tai_khoan.dart';
import 'package:app_japan/models/tu_ca_nhan.dart';
import 'package:app_japan/services/api_client.dart';
import 'package:app_japan/services/dich_vu_tai_khoan.dart';
import 'package:app_japan/services/kho_luu_tru.dart';
import 'package:app_japan/services/kho_tu_ca_nhan.dart';
import 'package:app_japan/services/nhac_hoc.dart';
import 'gia_lap_secure_storage.dart';

/// Phản hồi JSON giả lập từ máy chủ (mã hóa UTF-8 để giữ tiếng Việt).
http.Response _json(Object body, [int ma = 200]) => http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      ma,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// Chạy [f] với máy chủ giả lập (MockClient) thay cho mạng thật.
Future<T> _voiMayChuGia<T>(
  Future<http.Response> Function(http.Request) xuLy,
  Future<T> Function() f,
) =>
    http.runWithClient(f, () => MockClient(xuLy));

const _khoaToken = 'kumoji_jwt';
const _khoaNguoiDung = 'kumoji_nguoi_dung';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    giaLapSecureStorage();
  });

  // ---------- Nhóm 1: xác thực và phiên (AuthService, ApiClient) ----------

  test('FT01 đăng nhập đúng: không lỗi, đúng đường dẫn, token được lưu', () async {
    late http.Request guiDi;
    final loi = await _voiMayChuGia(
      (req) async {
        guiDi = req;
        return _json({
          'token': 'tok123',
          'user': {'email': 'a@gmail.com', 'fullName': 'An'},
        });
      },
      () => AuthService.dangNhap(email: 'a@gmail.com', matKhau: '123456'),
    );
    expect(loi, isNull);
    expect(guiDi.method, 'POST');
    expect(guiDi.url.path, '/auth/login');
    expect(jsonDecode(guiDi.body), {'email': 'a@gmail.com', 'password': '123456'});
    expect(await ApiClient.layToken(), 'tok123');
  });

  test('FT02 sai mật khẩu: trả thông báo của máy chủ, không lưu token', () async {
    final loi = await _voiMayChuGia(
      (req) async => _json({'error': 'Email hoặc mật khẩu không đúng'}, 401),
      () => AuthService.dangNhap(email: 'a@gmail.com', matKhau: 'sai'),
    );
    expect(loi, 'Email hoặc mật khẩu không đúng');
    expect(await ApiClient.layToken(), isNull);
  });

  test('FT03 mất mạng: báo "Không kết nối được máy chủ"', () async {
    final loi = await _voiMayChuGia(
      (req) async => throw http.ClientException('không có mạng'),
      () => AuthService.dangNhap(email: 'a@gmail.com', matKhau: '123456'),
    );
    expect(loi, contains('Không kết nối được máy chủ'));
  });

  test('FT04 token hết hạn (401): trả null và xóa token', () async {
    giaLapSecureStorage({
      _khoaToken: 'het-han',
      _khoaNguoiDung: const TaiKhoan(email: 'a@gmail.com', hoTen: 'An').toJson(),
    });
    final tk = await _voiMayChuGia(
      (req) async => _json({'error': 'Phiên đăng nhập đã hết hạn'}, 401),
      () => AuthService.layTaiKhoanHienTai(),
    );
    expect(tk, isNull);
    expect(await ApiClient.layToken(), isNull);
  });

  test('FT05 tạm mất mạng khi có phiên: vẫn hiện tài khoản đã lưu', () async {
    giaLapSecureStorage({
      _khoaToken: 'tok123',
      _khoaNguoiDung: const TaiKhoan(email: 'a@gmail.com', hoTen: 'An').toJson(),
    });
    final tk = await _voiMayChuGia(
      (req) async => throw http.ClientException('không có mạng'),
      () => AuthService.layTaiKhoanHienTai(),
    );
    expect(tk?.email, 'a@gmail.com');
    expect(await ApiClient.layToken(), 'tok123'); // phiên không bị xóa
  });

  test('FT06 đăng xuất: token bị xóa', () async {
    await _voiMayChuGia(
      (req) async => _json({
        'token': 'tok123',
        'user': {'email': 'a@gmail.com', 'fullName': 'An'},
      }),
      () => AuthService.dangNhap(email: 'a@gmail.com', matKhau: '123456'),
    );
    expect(await ApiClient.layToken(), 'tok123');
    await AuthService.dangXuat();
    expect(await ApiClient.layToken(), isNull);
  });

  // ---------- Nhóm 2: Từ của tôi (KhoTuCaNhan) ----------

  test('FT07 gắn Bearer và đọc từ: meaning được ánh xạ thành nghĩa', () async {
    giaLapSecureStorage({_khoaToken: 'abc'});
    late http.Request guiDi;
    final ds = await _voiMayChuGia(
      (req) async {
        guiDi = req;
        return _json([
          {'id': 1, 'kanji': '猫', 'kana': 'ねこ', 'romaji': 'neko', 'meaning': 'Con mèo'},
        ]);
      },
      () => KhoTuCaNhan.layDanhSach('a@gmail.com'),
    );
    expect(guiDi.url.path, '/personal-words');
    expect(guiDi.headers['Authorization'], 'Bearer abc');
    expect(ds.length, 1);
    expect(ds.first.kana, 'ねこ');
    expect(ds.first.nghia, 'Con mèo');
  });

  test('FT08 thiếu kana: báo lỗi ở máy, không gọi API', () async {
    var soLanGoi = 0;
    final loi = await _voiMayChuGia(
      (req) async {
        soLanGoi++;
        return _json({});
      },
      () => KhoTuCaNhan.them('a@gmail.com', kana: '', nghia: 'Con mèo'),
    );
    expect(loi, 'Vui lòng nhập cách đọc (kana)');
    expect(soLanGoi, 0);
  });

  test('FT09 kiểm tra dữ liệu: đúng thông báo; sửa chính nó thì hợp lệ', () {
    final hienCo = [
      TuCaNhan(id: '1', kanji: '猫', kana: 'ねこ', romaji: 'neko', nghia: 'Con mèo'),
    ];
    expect(KhoTuCaNhan.kiemTra(kana: 'いぬ', nghia: '  ', hienCo: hienCo),
        'Vui lòng nhập nghĩa');
    expect(KhoTuCaNhan.kiemTra(kana: 'あ' * 41, nghia: 'x', hienCo: hienCo),
        'Cách đọc tối đa 40 ký tự');
    expect(KhoTuCaNhan.kiemTra(kana: 'ねこ', nghia: 'Mèo', hienCo: hienCo),
        'Từ này đã có trong danh sách');
    expect(KhoTuCaNhan.kiemTra(kana: 'ねこ', nghia: 'Mèo', hienCo: hienCo, boQuaId: '1'),
        isNull);
  });

  test('FT10 tìm kiếm: "MÈO", "inu", "zzz", rỗng cho 1, 1, 0, tất cả', () {
    final ds = [
      TuCaNhan(id: '1', kanji: '猫', kana: 'ねこ', romaji: 'neko', nghia: 'Con mèo'),
      TuCaNhan(id: '2', kanji: '犬', kana: 'いぬ', romaji: 'inu', nghia: 'Con chó'),
    ];
    expect(KhoTuCaNhan.loc(ds, 'MÈO').length, 1);
    expect(KhoTuCaNhan.loc(ds, 'inu').length, 1);
    expect(KhoTuCaNhan.loc(ds, 'zzz'), isEmpty);
    expect(KhoTuCaNhan.loc(ds, '').length, 2);
  });

  // ---------- Nhóm 3: kết quả quiz và dữ liệu học (KhoLuuTru) ----------

  test('FT11 quiz khi chưa đăng nhập: lưu trên máy, không gọi mạng, cao nhất 7', () async {
    var soLanGoi = 0;
    await _voiMayChuGia(
      (req) async {
        soLanGoi++;
        return _json({});
      },
      () => KhoLuuTru.luuKetQuaQuiz(
        KetQuaQuiz(boDe: 'N5', diem: 7, tong: 10, thoiGian: DateTime(2026, 11, 1)),
      ),
    );
    expect(soLanGoi, 0);
    expect(await KhoLuuTru.layDiemCaoNhat('N5'), 7);
  });

  test('FT12 quiz khi đã đăng nhập: POST /quiz-results đúng nội dung', () async {
    giaLapSecureStorage({_khoaToken: 'abc'});
    final luc = DateTime(2026, 11, 1, 9, 30);
    late http.Request guiDi;
    await _voiMayChuGia(
      (req) async {
        guiDi = req;
        return _json({'id': 1}, 201);
      },
      () => KhoLuuTru.luuKetQuaQuiz(
        KetQuaQuiz(boDe: 'N5', diem: 8, tong: 10, thoiGian: luc),
      ),
    );
    expect(guiDi.method, 'POST');
    expect(guiDi.url.path, '/quiz-results');
    expect(guiDi.headers['Authorization'], 'Bearer abc');
    expect(jsonDecode(guiDi.body), {
      'quizSet': 'N5',
      'score': 8,
      'total': 10,
      'takenAt': luc.toUtc().toIso8601String(),
    });
    expect(await KhoLuuTru.layDiemCaoNhat('N5'), 8); // vẫn lưu trên máy
  });

  test('FT13 yêu thích: bật rồi tắt cho true rồi false, lưu đúng', () async {
    expect(await KhoLuuTru.doiYeuThich('ねこ'), isTrue);
    expect(await KhoLuuTru.layYeuThich(), {'ねこ'});
    expect(await KhoLuuTru.doiYeuThich('ねこ'), isFalse);
    expect(await KhoLuuTru.layYeuThich(), isEmpty);
  });

  test('FT14 exp và ngày học: học 2 lần cùng ngày thì exp gấp đôi, 1 ngày học', () async {
    await KhoLuuTru.ghiNhanHocHomNay(DateTime(2026, 11, 1));
    await KhoLuuTru.ghiNhanHocHomNay(DateTime(2026, 11, 1));
    final exp = await KhoLuuTru.layExpTheoNgay();
    expect(exp['2026-11-01'], KhoLuuTru.expMoiLanHoc * 2);
    expect((await KhoLuuTru.layNgayHoc()).length, 1);
  });

  test('FT15 tính phần trăm: 7/10 là 70%', () {
    final kq = KetQuaQuiz(boDe: 'N5', diem: 7, tong: 10, thoiGian: DateTime(2026, 11, 1));
    expect(kq.phanTram, 70);
  });

  // ---------- Nhóm 4: nhắc học ----------

  final homNay = DateTime(2026, 12, 1);

  test('FT16 nhắc học: chuỗi 2 ngày, hôm nay chưa học thì cảnh báo sắp mất chuỗi', () {
    final ds = taoLoiNhac(
      ngayHoc: {'2026-11-29', '2026-11-30'},
      soTuCanOn: 0,
      homNay: homNay,
    );
    expect(ds.first.muc, MucNhac.canhBao);
    expect(ds.first.noiDung, contains('2 ngày'));
  });

  test('FT17 nhắc học: học 3 ngày liên tiếp, đã học hôm nay thì khen ngợi', () {
    final ds = taoLoiNhac(
      ngayHoc: {'2026-11-29', '2026-11-30', '2026-12-01'},
      soTuCanOn: 0,
      homNay: homNay,
    );
    expect(ds.first.muc, MucNhac.khenNgoi);
    expect(ds.first.noiDung, contains('3 ngày'));
  });

  test('FT18 nhắc học: 3 từ (quá hạn, hôm nay, chưa tới hạn) đếm 2 từ cần ôn', () {
    final onTap = <String, Map<String, dynamic>>{
      'a': {'hop': 1, 'den': '2026-11-30'},
      'b': {'hop': 2, 'den': '2026-12-01'},
      'c': {'hop': 3, 'den': '2026-12-10'},
    };
    final soTu = demTuCanOn(onTap, homNay);
    expect(soTu, 2);
    final ds = taoLoiNhac(ngayHoc: {'2026-12-01'}, soTuCanOn: soTu, homNay: homNay);
    expect(ds.last.noiDung, contains('2 từ'));
  });
}
