import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';
import 'chuoi_ngay.dart';

/// Một lần làm bài luyện thi.
class KetQuaQuiz {
  final String boDe;
  final int diem;
  final int tong;
  final DateTime thoiGian;

  const KetQuaQuiz({
    required this.boDe,
    required this.diem,
    required this.tong,
    required this.thoiGian,
  });

  double get phanTram => tong == 0 ? 0 : diem * 100 / tong;

  Map<String, dynamic> toMap() => {
    'boDe': boDe,
    'diem': diem,
    'tong': tong,
    'thoiGian': thoiGian.toIso8601String(),
  };

  factory KetQuaQuiz.fromMap(Map<String, dynamic> map) => KetQuaQuiz(
    boDe: map['boDe'] as String,
    diem: map['diem'] as int,
    tong: map['tong'] as int,
    thoiGian: DateTime.parse(map['thoiGian'] as String),
  );
}

/// Lưu dữ liệu học trên máy để không mất khi đóng app.
class KhoLuuTru {
  static const _khoaYeuThich = 'kumoji_yeu_thich';
  static const _khoaKetQuaQuiz = 'kumoji_ket_qua_quiz';
  static const _khoaOnboarding = 'kumoji_onboarding';
  static const _khoaXongOnboarding = 'kumoji_xong_onboarding';
  static const _khoaNgayHoc = 'kumoji_ngay_hoc';
  static const _khoaExp = 'kumoji_exp_theo_ngay';
  static const _khoaOnTap = 'kumoji_on_tap';
  static const _khoaBaiDaXong = 'kumoji_bai_da_xong';

  /// Khoảng cách (số ngày) đến lần ôn kế tiếp, ứng với hộp 1, 2, 3, 4, 5.
  static const List<int> _soNgayCachQuang = [1, 3, 7, 14, 30];

  /// Điểm kinh nghiệm (exp) cộng mỗi lần hoàn thành một bài luyện tập, bộ đề hoặc video.
  static const int expMoiLanHoc = 10;
  static const _soKetQuaToiDa = 100;

  // ---------- Từ yêu thích ----------

  /// Danh sách mã (id) các từ đang được yêu thích.
  static Future<Set<String>> layYeuThich() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_khoaYeuThich) ?? <String>[]).toSet();
  }

  /// Ghi đè toàn bộ danh sách yêu thích xuống máy.
  static Future<void> luuYeuThich(Set<String> ds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_khoaYeuThich, ds.toList());
  }

  /// Bật hoặc tắt yêu thích. Trả về true nếu sau khi đổi thì từ đang được yêu thích.
  static Future<bool> doiYeuThich(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ds = (prefs.getStringList(_khoaYeuThich) ?? <String>[]).toSet();
    final daCo = ds.remove(id);
    if (!daCo) ds.add(id);
    await prefs.setStringList(_khoaYeuThich, ds.toList());
    return !daCo;
  }

  // ---------- Bài học đã hoàn thành ----------

  static Future<Set<String>> layBaiDaXong() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_khoaBaiDaXong) ?? <String>[]).toSet();
  }

  static Future<void> luuBaiDaXong(Set<String> ds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_khoaBaiDaXong, ds.toList());
  }

  // ---------- Kết quả luyện thi ----------

  static Future<void> luuKetQuaQuiz(KetQuaQuiz ketQua) async {
    final prefs = await SharedPreferences.getInstance();
    final ds = List<String>.from(prefs.getStringList(_khoaKetQuaQuiz) ?? <String>[]);
    ds.insert(0, jsonEncode(ketQua.toMap()));
    await prefs.setStringList(_khoaKetQuaQuiz, ds.take(_soKetQuaToiDa).toList());
    await _guiKetQuaLenMayChu(ketQua);
  }

  /// Gửi kết quả lên máy chủ (POST /quiz-results) nếu đã đăng nhập.
  /// Lỗi mạng thì bỏ qua: kết quả vẫn nằm ở bản lưu trên máy.
  static Future<void> _guiKetQuaLenMayChu(KetQuaQuiz kq) async {
    try {
      if (await ApiClient.layToken() == null) return;
      await ApiClient.goi('POST', '/quiz-results', body: {
        'quizSet': kq.boDe,
        'score': kq.diem,
        'total': kq.tong,
        'takenAt': kq.thoiGian.toUtc().toIso8601String(),
      });
    } on ApiException {
      // bỏ qua
    }
  }

  /// Lấy lịch sử làm bài của tài khoản đang đăng nhập từ máy chủ (GET /quiz-results).
  static Future<List<KetQuaQuiz>> layKetQuaQuizTuMayChu() async {
    final kq = await ApiClient.goi('GET', '/quiz-results') as List<dynamic>;
    return kq.map((e) {
      final m = e as Map<String, dynamic>;
      return KetQuaQuiz(
        boDe: m['quizSet'] as String,
        diem: m['score'] as int,
        tong: m['total'] as int,
        thoiGian: DateTime.parse(m['takenAt'] as String).toLocal(),
      );
    }).toList();
  }

  /// Các lần làm bài, mới nhất ở đầu danh sách.
  static Future<List<KetQuaQuiz>> layKetQuaQuiz() async {
    final prefs = await SharedPreferences.getInstance();
    final ds = prefs.getStringList(_khoaKetQuaQuiz) ?? <String>[];
    return ds
        .map((s) => KetQuaQuiz.fromMap(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  /// Điểm cao nhất của một bộ đề, bằng 0 nếu chưa làm lần nào.
  static Future<int> layDiemCaoNhat(String boDe) async {
    final ds = await layKetQuaQuiz();
    var cao = 0;
    for (final kq in ds) {
      if (kq.boDe == boDe && kq.diem > cao) cao = kq.diem;
    }
    return cao;
  }

  // ---------- Lựa chọn ở các màn hình làm quen (onboarding) ----------

  /// Lưu một lựa chọn, ví dụ luuLuaChon('ngon_ngu', 'Tiếng Việt').
  /// Giá trị có thể là `String`, `int`, `bool` hoặc `List<String>`.
  static Future<void> luuLuaChon(String khoa, Object giaTri) async {
    final prefs = await SharedPreferences.getInstance();
    final map = _docMap(prefs.getString(_khoaOnboarding));
    map[khoa] = giaTri;
    await prefs.setString(_khoaOnboarding, jsonEncode(map));
  }

  /// Đọc lại lựa chọn kiểu String, int hoặc bool, ví dụ `layLuaChon<String>('ngon_ngu')`.
  static Future<T?> layLuaChon<T>(String khoa) async {
    final prefs = await SharedPreferences.getInstance();
    final giaTri = _docMap(prefs.getString(_khoaOnboarding))[khoa];
    return giaTri is T ? giaTri : null;
  }

  /// Đọc lại lựa chọn kiểu danh sách, ví dụ các ngày được nhắc học.
  static Future<List<String>> layLuaChonDanhSach(String khoa) async {
    final prefs = await SharedPreferences.getInstance();
    final giaTri = _docMap(prefs.getString(_khoaOnboarding))[khoa];
    if (giaTri is List) return giaTri.map((e) => e.toString()).toList();
    return <String>[];
  }

  static Future<void> danhDauXongOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_khoaXongOnboarding, true);
  }

  static Future<bool> daXongOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_khoaXongOnboarding) ?? false;
  }

  static Map<String, dynamic> _docMap(String? chuoi) {
    if (chuoi == null || chuoi.isEmpty) return <String, dynamic>{};
    final giaiMa = jsonDecode(chuoi);
    if (giaiMa is Map<String, dynamic>) return Map<String, dynamic>.from(giaiMa);
    return <String, dynamic>{};
  }

  // ---------- Ngày đã học (cho màn hình Streak) ----------

  static Future<Set<String>> layNgayHoc() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_khoaNgayHoc) ?? <String>[]).toSet();
  }

  /// Ghi nhận hôm nay đã học (cho streak). Chỉ cộng exp khi [congExp] là true.
  static Future<void> ghiNhanHocHomNay([DateTime? luc, bool congExp = true]) async {
    final prefs = await SharedPreferences.getInstance();
    final ds = (prefs.getStringList(_khoaNgayHoc) ?? <String>[]).toSet();
    final thoiDiem = luc ?? DateTime.now();
    final khoaNgay = dinhDangNgay(thoiDiem);
    ds.add(khoaNgay);
    await prefs.setStringList(_khoaNgayHoc, ds.toList());

    if (congExp) {
      final exp = _docMap(prefs.getString(_khoaExp));
      exp[khoaNgay] = ((exp[khoaNgay] as num?)?.toInt() ?? 0) + expMoiLanHoc;
      await prefs.setString(_khoaExp, jsonEncode(exp));
    }
  }

  /// Exp theo từng ngày, khoá có dạng 'yyyy-MM-dd'. Ngày chưa học thì không có trong danh sách.
  static Future<Map<String, int>> layExpTheoNgay() async {
    final prefs = await SharedPreferences.getInstance();
    final map = _docMap(prefs.getString(_khoaExp));
    return map.map((khoa, giaTri) => MapEntry(khoa, (giaTri as num).toInt()));
  }

  // ---------- Ôn tập ngắt quãng (flashcard) ----------

  /// Trạng thái ôn tập của từng từ: { mã từ: {'hop': 0-5, 'den': 'yyyy-MM-dd'} }.
  /// 'hop' càng cao nghĩa là càng nhớ chắc. 'den' là ngày cần ôn lại.
  /// Từ chưa có trong danh sách nghĩa là chưa học lần nào.
  static Future<Map<String, Map<String, dynamic>>> layOnTap() async {
    final prefs = await SharedPreferences.getInstance();
    final map = _docMap(prefs.getString(_khoaOnTap));
    final ketQua = <String, Map<String, dynamic>>{};
    map.forEach((id, giaTri) {
      if (giaTri is Map) ketQua[id] = Map<String, dynamic>.from(giaTri);
    });
    return ketQua;
  }

  /// Ghi kết quả một lần ôn. Nhớ: lên một hộp và giãn lịch ôn.
  /// Chưa nhớ: về hộp 0, ôn lại trong lần sau.
  static Future<void> ghiKetQuaOnTap(String id, bool nho, [DateTime? luc]) async {
    final prefs = await SharedPreferences.getInstance();
    final map = _docMap(prefs.getString(_khoaOnTap));
    final cu = map[id];
    final hopCu = cu is Map ? ((cu['hop'] as num?)?.toInt() ?? 0) : 0;

    final homNay = luc ?? DateTime.now();
    final int hopMoi;
    final DateTime ngayDen;
    if (nho) {
      hopMoi = hopCu + 1 > _soNgayCachQuang.length ? _soNgayCachQuang.length : hopCu + 1;
      ngayDen = DateTime(homNay.year, homNay.month, homNay.day + _soNgayCachQuang[hopMoi - 1]);
    } else {
      hopMoi = 0;
      ngayDen = DateTime(homNay.year, homNay.month, homNay.day);
    }
    map[id] = {'hop': hopMoi, 'den': dinhDangNgay(ngayDen)};
    await prefs.setString(_khoaOnTap, jsonEncode(map));
  }

  /// Xoá dữ liệu học (không xoá tài khoản). Dùng khi muốn thử lại từ đầu.
  static Future<void> xoaDuLieuHoc() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_khoaYeuThich);
    await prefs.remove(_khoaKetQuaQuiz);
    await prefs.remove(_khoaOnboarding);
    await prefs.remove(_khoaXongOnboarding);
    await prefs.remove(_khoaNgayHoc);
    await prefs.remove(_khoaExp);
    await prefs.remove(_khoaOnTap);
    await prefs.remove(_khoaBaiDaXong);
  }
}