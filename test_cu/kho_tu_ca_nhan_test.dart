import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_japan/services/kho_tu_ca_nhan.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const email = 'a@gmail.com';

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('TC08 thêm từ hợp lệ rồi đọc lại', () async {
    final loi = await KhoTuCaNhan.them(email, kanji: '猫', kana: 'ねこ', romaji: 'neko', nghia: 'Con mèo');
    expect(loi, isNull);
    final ds = await KhoTuCaNhan.layDanhSach(email);
    expect(ds.length, 1);
    expect(ds.first.kana, 'ねこ');
    expect(ds.first.nghia, 'Con mèo');
  });

  test('TC09 thiếu cách đọc hoặc nghĩa bị từ chối', () async {
    expect(await KhoTuCaNhan.them(email, kana: '', nghia: 'Con mèo'), isNotNull);
    expect(await KhoTuCaNhan.them(email, kana: 'ねこ', nghia: '  '), isNotNull);
    expect((await KhoTuCaNhan.layDanhSach(email)), isEmpty);
  });

  test('TC10 thêm từ trùng bị từ chối', () async {
    await KhoTuCaNhan.them(email, kana: 'ねこ', nghia: 'Con mèo');
    final loi = await KhoTuCaNhan.them(email, kana: 'ねこ', nghia: 'Mèo');
    expect(loi, 'Từ này đã có trong danh sách');
  });

  test('TC11 sửa từ', () async {
    await KhoTuCaNhan.them(email, kana: 'ねこ', nghia: 'Con mèo');
    final id = (await KhoTuCaNhan.layDanhSach(email)).first.id;
    final loi = await KhoTuCaNhan.sua(email, id, kana: 'ねこ', nghia: 'Mèo nhà');
    expect(loi, isNull);
    expect((await KhoTuCaNhan.layDanhSach(email)).first.nghia, 'Mèo nhà');
  });

  test('TC12 sửa từ không tồn tại', () async {
    final loi = await KhoTuCaNhan.sua(email, 'khong-co', kana: 'いぬ', nghia: 'Con chó');
    expect(loi, 'Không tìm thấy từ cần sửa');
  });

  test('TC13 xóa từ', () async {
    await KhoTuCaNhan.them(email, kana: 'ねこ', nghia: 'Con mèo');
    final id = (await KhoTuCaNhan.layDanhSach(email)).first.id;
    await KhoTuCaNhan.xoa(email, id);
    expect(await KhoTuCaNhan.layDanhSach(email), isEmpty);
  });

  test('TC14 tìm kiếm theo nghĩa, romaji, không phân biệt hoa thường', () async {
    await KhoTuCaNhan.them(email, kana: 'ねこ', romaji: 'neko', nghia: 'Con mèo');
    await KhoTuCaNhan.them(email, kana: 'いぬ', romaji: 'inu', nghia: 'Con chó');
    final ds = await KhoTuCaNhan.layDanhSach(email);
    expect(KhoTuCaNhan.loc(ds, 'MÈO').length, 1);
    expect(KhoTuCaNhan.loc(ds, 'inu').length, 1);
    expect(KhoTuCaNhan.loc(ds, 'xyz'), isEmpty);
    expect(KhoTuCaNhan.loc(ds, '').length, 2);
  });

  test('TC15 dữ liệu tách riêng theo tài khoản (chỉ thấy dữ liệu của mình)', () async {
    await KhoTuCaNhan.them('a@gmail.com', kana: 'ねこ', nghia: 'Con mèo');
    expect(await KhoTuCaNhan.layDanhSach('b@gmail.com'), isEmpty);
    expect((await KhoTuCaNhan.layDanhSach('A@Gmail.com')).length, 1);
  });
}
