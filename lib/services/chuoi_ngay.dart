// Logic chuỗi ngày học. Không phụ thuộc Flutter nên rất dễ viết test.

/// Định dạng ngày thành chuỗi 'yyyy-MM-dd', ví dụ 2026-03-05.
String dinhDangNgay(DateTime ngay) {
  final nam = ngay.year.toString().padLeft(4, '0');
  final thang = ngay.month.toString().padLeft(2, '0');
  final ngayTrongThang = ngay.day.toString().padLeft(2, '0');
  return '$nam-$thang-$ngayTrongThang';
}

DateTime _ngayTruoc(DateTime ngay) {
  // DateTime tự đổi ngày 0 của tháng thành ngày cuối tháng trước.
  return DateTime(ngay.year, ngay.month, ngay.day - 1);
}

/// Số ngày học liên tiếp tính đến [homNay].
///
/// Nếu hôm nay chưa học nhưng hôm qua có học thì chuỗi vẫn còn,
/// vì người học vẫn có thể học tiếp trong hôm nay.
int tinhChuoiNgay(Set<String> ngayHoc, DateTime homNay) {
  var ngay = DateTime(homNay.year, homNay.month, homNay.day);
  if (!ngayHoc.contains(dinhDangNgay(ngay))) {
    ngay = _ngayTruoc(ngay);
  }

  var chuoi = 0;
  while (ngayHoc.contains(dinhDangNgay(ngay))) {
    chuoi++;
    ngay = _ngayTruoc(ngay);
  }
  return chuoi;
}

/// Số ngày có học trong tháng của [thang].
int soNgayHocTrongThang(Set<String> ngayHoc, DateTime thang) {
  final nam = thang.year.toString().padLeft(4, '0');
  final th = thang.month.toString().padLeft(2, '0');
  final tienTo = '$nam-$th-';
  return ngayHoc.where((n) => n.startsWith(tienTo)).length;
}
