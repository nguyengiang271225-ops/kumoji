import '../models/tu_ca_nhan.dart';
import 'api_client.dart';

/// Thêm, xem, sửa, xóa, tìm kiếm từ vựng cá nhân qua RESTful API.
///
/// Máy chủ xác định chủ sở hữu từ JWT, nên mỗi người chỉ thấy và chỉ sửa được
/// từ của chính mình. Tham số [email] được giữ lại để các màn hình cũ không phải sửa,
/// nhưng không còn được dùng. Các hàm thêm/sửa trả về null nếu thành công,
/// ngược lại trả về thông báo lỗi để hiển thị.
class KhoTuCaNhan {
  static const _soKyTuToiDa = 40;

  static TuCaNhan _tuJson(Map<String, dynamic> m) => TuCaNhan(
    id: m['id'].toString(),
    kanji: (m['kanji'] as String?) ?? '',
    kana: m['kana'] as String,
    romaji: (m['romaji'] as String?) ?? '',
    nghia: m['meaning'] as String,
  );

  /// Ném [ApiException] nếu chưa đăng nhập hoặc không kết nối được máy chủ.
  static Future<List<TuCaNhan>> layDanhSach(String email) async {
    final kq = await ApiClient.goi('GET', '/personal-words') as List<dynamic>;
    return kq.map((e) => _tuJson(e as Map<String, dynamic>)).toList();
  }

  /// Kiểm tra nhanh dữ liệu nhập ở máy trước khi gửi. Trả về null nếu hợp lệ.
  /// Máy chủ vẫn kiểm tra lại (kể cả trùng từ), vì không được tin dữ liệu từ client.
  static String? kiemTra({
    required String kana,
    required String nghia,
    required List<TuCaNhan> hienCo,
    String? boQuaId,
  }) {
    final k = kana.trim();
    final n = nghia.trim();
    if (k.isEmpty) return 'Vui lòng nhập cách đọc (kana)';
    if (n.isEmpty) return 'Vui lòng nhập nghĩa';
    if (k.length > _soKyTuToiDa) return 'Cách đọc tối đa $_soKyTuToiDa ký tự';
    if (n.length > _soKyTuToiDa * 2) return 'Nghĩa quá dài';
    final trung = hienCo.any((t) => t.id != boQuaId && t.kana == k);
    if (trung) return 'Từ này đã có trong danh sách';
    return null;
  }

  static Map<String, dynamic> _body(String kanji, String kana, String romaji, String nghia) => {
    'kanji': kanji.trim(),
    'kana': kana.trim(),
    'romaji': romaji.trim(),
    'meaning': nghia.trim(),
  };

  static Future<String?> them(
    String email, {
    String kanji = '',
    required String kana,
    String romaji = '',
    required String nghia,
  }) async {
    final loi = kiemTra(kana: kana, nghia: nghia, hienCo: const []);
    if (loi != null) return loi;
    try {
      await ApiClient.goi('POST', '/personal-words', body: _body(kanji, kana, romaji, nghia));
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  static Future<String?> sua(
    String email,
    String id, {
    String kanji = '',
    required String kana,
    String romaji = '',
    required String nghia,
  }) async {
    final loi = kiemTra(kana: kana, nghia: nghia, hienCo: const []);
    if (loi != null) return loi;
    try {
      await ApiClient.goi('PUT', '/personal-words/$id', body: _body(kanji, kana, romaji, nghia));
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  static Future<void> xoa(String email, String id) async {
    try {
      await ApiClient.goi('DELETE', '/personal-words/$id');
    } on ApiException {
      // Màn hình sẽ tải lại danh sách ngay sau đó và hiện lỗi nếu có.
    }
  }

  /// Lọc theo từ khóa (kanji, kana, romaji hoặc nghĩa), không phân biệt hoa thường.
  static List<TuCaNhan> loc(List<TuCaNhan> ds, String tuKhoa) {
    final q = tuKhoa.trim().toLowerCase();
    if (q.isEmpty) return ds;
    return ds.where((t) {
      return t.kanji.toLowerCase().contains(q) ||
          t.kana.toLowerCase().contains(q) ||
          t.romaji.toLowerCase().contains(q) ||
          t.nghia.toLowerCase().contains(q);
    }).toList();
  }
}
