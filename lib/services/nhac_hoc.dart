import 'chuoi_ngay.dart';

/// Mức độ của một lời nhắc, dùng để chọn màu và biểu tượng.
enum MucNhac { canhBao, nhacNho, khenNgoi }

class LoiNhac {
  final MucNhac muc;
  final String noiDung;
  const LoiNhac(this.muc, this.noiDung);
}

/// Đếm số từ đến hạn ôn tập (ngày ôn kế tiếp là hôm nay hoặc đã qua).
/// [onTap] có dạng { mã từ: {'hop': 0-5, 'den': 'yyyy-MM-dd'} }.
int demTuCanOn(Map<String, Map<String, dynamic>> onTap, DateTime homNay) {
  final hom = dinhDangNgay(homNay);
  var dem = 0;
  for (final trangThai in onTap.values) {
    final den = trangThai['den'];
    // Chuỗi 'yyyy-MM-dd' so sánh theo thứ tự chữ cũng chính là thứ tự ngày.
    if (den is String && den.compareTo(hom) <= 0) dem++;
  }
  return dem;
}

/// Tạo lời nhắc, cảnh báo, khen ngợi tự động từ dữ liệu học.
/// Không phụ thuộc Flutter nên kiểm thử được bằng test thường.
List<LoiNhac> taoLoiNhac({
  required Set<String> ngayHoc,
  required int soTuCanOn,
  required DateTime homNay,
}) {
  final ketQua = <LoiNhac>[];
  final daHocHomNay = ngayHoc.contains(dinhDangNgay(homNay));
  final chuoi = tinhChuoiNgay(ngayHoc, homNay);

  if (ngayHoc.isEmpty) {
    ketQua.add(const LoiNhac(
        MucNhac.nhacNho, 'Chào mừng bạn! Học một bài hôm nay để bắt đầu chuỗi ngày.'));
  } else if (daHocHomNay) {
    ketQua.add(LoiNhac(
        MucNhac.khenNgoi,
        chuoi >= 3
            ? 'Tuyệt vời! Bạn đã học liên tiếp $chuoi ngày.'
            : 'Hôm nay bạn đã học rồi, giữ vững nhé!'));
  } else if (chuoi > 0) {
    ketQua.add(LoiNhac(MucNhac.canhBao,
        'Chuỗi $chuoi ngày sắp bị mất! Học một bài hôm nay để giữ chuỗi.'));
  } else {
    ketQua.add(const LoiNhac(
        MucNhac.nhacNho, 'Bạn chưa học hôm nay. Bắt đầu lại chuỗi ngày nhé!'));
  }

  if (soTuCanOn > 0) {
    ketQua.add(LoiNhac(MucNhac.nhacNho, 'Có $soTuCanOn từ cần ôn tập hôm nay.'));
  }
  return ketQua;
}
