import 'package:flutter_test/flutter_test.dart';

import 'package:app_japan/services/nhac_hoc.dart';

void main() {
  final homNay = DateTime(2026, 12, 1);

  test('TC20 chưa học hôm nay nhưng còn chuỗi: cảnh báo sắp mất chuỗi', () {
    final ds = taoLoiNhac(
      ngayHoc: {'2026-11-29', '2026-11-30'},
      soTuCanOn: 0,
      homNay: homNay,
    );
    expect(ds.first.muc, MucNhac.canhBao);
    expect(ds.first.noiDung, contains('2 ngày'));
  });

  test('TC21 đã học hôm nay, chuỗi từ 3 ngày: khen ngợi', () {
    final ds = taoLoiNhac(
      ngayHoc: {'2026-11-29', '2026-11-30', '2026-12-01'},
      soTuCanOn: 0,
      homNay: homNay,
    );
    expect(ds.first.muc, MucNhac.khenNgoi);
    expect(ds.first.noiDung, contains('3 ngày'));
  });

  test('TC22 đếm từ đến hạn ôn và thêm lời nhắc ôn tập', () {
    final onTap = <String, Map<String, dynamic>>{
      'a': {'hop': 1, 'den': '2026-11-30'}, // quá hạn
      'b': {'hop': 2, 'den': '2026-12-01'}, // đến hạn hôm nay
      'c': {'hop': 3, 'den': '2026-12-10'}, // chưa đến hạn
    };
    final soTu = demTuCanOn(onTap, homNay);
    expect(soTu, 2);
    final ds = taoLoiNhac(ngayHoc: {'2026-12-01'}, soTuCanOn: soTu, homNay: homNay);
    expect(ds.last.noiDung, contains('2 từ'));
  });
}
