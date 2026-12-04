import 'package:flutter/material.dart';
import '../services/kho_luu_tru.dart';

// ===================== DỮ LIỆU BÀI HỌC =====================
class LuaChon {
  final String jp;
  final String romaji;
  final String vi;
  const LuaChon(this.jp, this.romaji, this.vi);
}

class CauLuyen {
  final String loiNoi; // chữ trong bong bóng của Mây
  final List<LuaChon> luaChon;
  final int dung; // vị trí đáp án đúng
  const CauLuyen(this.loiNoi, this.luaChon, this.dung);
}

// Một mẫu câu / cấu trúc để học (chỉ để đọc, không phải câu hỏi)
class CauTruc {
  final String jp;
  final String romaji;
  final String vi;
  final String ghiChu; // cách dùng, có thể để trống
  const CauTruc(this.jp, this.romaji, this.vi, [this.ghiChu = '']);
}

class BaiHoc {
  final String id;
  final String tieuDe;
  final String moTa;
  final List<CauTruc> cauTruc; // nội dung học
  final List<CauLuyen> cau; // câu luyện tập (tuỳ chọn)
  const BaiHoc({
    required this.id,
    required this.tieuDe,
    required this.moTa,
    this.cauTruc = const [],
    required this.cau,
  });
}

class Chuong {
  final String ten;
  final Color mauNen;
  final Color mauChinh;
  final List<BaiHoc> baiHoc;
  const Chuong({
    required this.ten,
    required this.mauNen,
    required this.mauChinh,
    required this.baiHoc,
  });
}

const List<Chuong> kChuong = [
  Chuong(
    ten: 'Chào hỏi cơ bản',
    mauNen: Color(0xFFE3F2FD),
    mauChinh: Color(0xFF1E88E5),
    baiHoc: [
      BaiHoc(
        id: 'b1',
        tieuDe: 'Konnichiwa – Xin chào',
        moTa: 'Lời chào và lời tạm biệt thường gặp\n「こんにちは」「さようなら」「ありがとう」',
        cauTruc: [
          CauTruc('こんにちは。', 'konnichiwa.', 'Xin chào.', 'Dùng vào ban ngày, từ khoảng giữa buổi sáng đến chiều tối.'),
          CauTruc('さようなら。', 'sayounara.', 'Tạm biệt.', 'Dùng khi chia tay, hơi trang trọng hoặc khi lâu mới gặp lại.'),
          CauTruc('ありがとう。', 'arigatou.', 'Cảm ơn.', 'Cách nói thân mật với bạn bè, người thân.'),
          CauTruc('じゃあ、またね。', 'jaa, mata ne.', 'Hẹn gặp lại nhé.', 'Cách tạm biệt thân mật giữa bạn bè.'),
        ],
        cau: [
          CauLuyen('Xin chào!', [
            LuaChon('おやすみ。', 'oyasumi.', 'Chúc ngủ ngon.'),
            LuaChon('こんにちは。', 'konnichiwa.', 'Xin chào.'),
            LuaChon('さようなら。', 'sayounara.', 'Tạm biệt.'),
          ], 1),
          CauLuyen('Tạm biệt nhé!', [
            LuaChon('さようなら。', 'sayounara.', 'Tạm biệt.'),
            LuaChon('こんにちは。', 'konnichiwa.', 'Xin chào.'),
            LuaChon('ありがとう。', 'arigatou.', 'Cảm ơn.'),
          ], 0),
          CauLuyen('Cảm ơn bạn!', [
            LuaChon('さようなら。', 'sayounara.', 'Tạm biệt.'),
            LuaChon('おやすみ。', 'oyasumi.', 'Chúc ngủ ngon.'),
            LuaChon('ありがとう。', 'arigatou.', 'Cảm ơn.'),
          ], 2),
        ],
      ),
      BaiHoc(
        id: 'b2',
        tieuDe: 'Ohayou – Chào buổi sáng',
        moTa: 'Chào theo thời điểm trong ngày\n「おはよう」「こんにちは」「おやすみ」',
        cauTruc: [
          CauTruc('おはよう。', 'ohayou.', 'Chào buổi sáng.', 'Thân mật, dùng với bạn bè và người thân.'),
          CauTruc('おはようございます。', 'ohayou gozaimasu.', 'Chào buổi sáng (lịch sự).', 'Dùng với người lớn tuổi, cấp trên, đồng nghiệp.'),
          CauTruc('こんにちは。', 'konnichiwa.', 'Xin chào.', 'Chào vào ban ngày.'),
          CauTruc('おやすみ。', 'oyasumi.', 'Chúc ngủ ngon.', 'Thân mật, nói trước khi đi ngủ.'),
        ],
        cau: [
          CauLuyen('Chào buổi sáng!', [
            LuaChon('おはよう。', 'ohayou.', 'Chào buổi sáng.'),
            LuaChon('おやすみ。', 'oyasumi.', 'Chúc ngủ ngon.'),
            LuaChon('ありがとう。', 'arigatou.', 'Cảm ơn.'),
          ], 0),
          CauLuyen('Chúc ngủ ngon!', [
            LuaChon('おはよう。', 'ohayou.', 'Chào buổi sáng.'),
            LuaChon('さようなら。', 'sayounara.', 'Tạm biệt.'),
            LuaChon('おやすみ。', 'oyasumi.', 'Chúc ngủ ngon.'),
          ], 2),
          CauLuyen('Chào buổi trưa!', [
            LuaChon('こんにちは。', 'konnichiwa.', 'Xin chào.'),
            LuaChon('おやすみ。', 'oyasumi.', 'Chúc ngủ ngon.'),
            LuaChon('おはよう。', 'ohayou.', 'Chào buổi sáng.'),
          ], 0),
        ],
      ),
      BaiHoc(
        id: 'b5',
        tieuDe: 'Konbanwa – Chào buổi tối',
        moTa: 'Chào và chúc vào buổi tối\n「こんばんは」「おやすみなさい」',
        cauTruc: [
          CauTruc('こんばんは。', 'konbanwa.', 'Chào buổi tối.', 'Dùng từ chiều tối trở đi.'),
          CauTruc('おやすみなさい。', 'oyasuminasai.', 'Chúc ngủ ngon (lịch sự).', 'Dùng với người lớn tuổi hoặc người mới quen.'),
          CauTruc('おやすみ。', 'oyasumi.', 'Chúc ngủ ngon.', 'Thân mật với bạn bè, người thân.'),
          CauTruc('また あした。', 'mata ashita.', 'Hẹn mai gặp lại.', 'Nói khi chia tay và sẽ gặp lại vào ngày mai.'),
        ],
        cau: [
          CauLuyen('Chào buổi tối!', [
            LuaChon('こんばんは。', 'konbanwa.', 'Chào buổi tối.'),
            LuaChon('おはよう。', 'ohayou.', 'Chào buổi sáng.'),
            LuaChon('さようなら。', 'sayounara.', 'Tạm biệt.'),
          ], 0),
          CauLuyen('Chúc ngủ ngon!', [
            LuaChon('こんばんは。', 'konbanwa.', 'Chào buổi tối.'),
            LuaChon('おやすみなさい。', 'oyasuminasai.', 'Chúc ngủ ngon.'),
            LuaChon('ありがとう。', 'arigatou.', 'Cảm ơn.'),
          ], 1),
          CauLuyen('Chào buổi sáng!', [
            LuaChon('おはよう。', 'ohayou.', 'Chào buổi sáng.'),
            LuaChon('こんばんは。', 'konbanwa.', 'Chào buổi tối.'),
            LuaChon('おやすみなさい。', 'oyasuminasai.', 'Chúc ngủ ngon.'),
          ], 0),
        ],
      ),
      BaiHoc(
        id: 'b6',
        tieuDe: 'Arigatou – Cảm ơn, xin lỗi',
        moTa: 'Lời cảm ơn và xin lỗi lịch sự\n「ありがとうございます」「すみません」「どういたしまして」',
        cauTruc: [
          CauTruc('ありがとうございます。', 'arigatou gozaimasu.', 'Xin cảm ơn.', 'Cách cảm ơn lịch sự.'),
          CauTruc('どうも ありがとうございます。', 'doumo arigatou gozaimasu.', 'Cảm ơn rất nhiều.', 'Nhấn mạnh sự biết ơn.'),
          CauTruc('すみません。', 'sumimasen.', 'Xin lỗi / Xin phép.', 'Dùng khi xin lỗi nhẹ, gọi ai đó hoặc nhờ giúp.'),
          CauTruc('ごめんなさい。', 'gomennasai.', 'Tôi xin lỗi.', 'Dùng khi mắc lỗi, thân mật hơn すみません.'),
          CauTruc('どういたしまして。', 'douitashimashite.', 'Không có chi.', 'Đáp lại lời cảm ơn.'),
        ],
        cau: [
          CauLuyen('Xin cảm ơn!', [
            LuaChon('すみません。', 'sumimasen.', 'Xin lỗi.'),
            LuaChon('ありがとうございます。', 'arigatou gozaimasu.', 'Xin cảm ơn.'),
            LuaChon('こんばんは。', 'konbanwa.', 'Chào buổi tối.'),
          ], 1),
          CauLuyen('Xin lỗi!', [
            LuaChon('すみません。', 'sumimasen.', 'Xin lỗi.'),
            LuaChon('ありがとうございます。', 'arigatou gozaimasu.', 'Xin cảm ơn.'),
            LuaChon('さようなら。', 'sayounara.', 'Tạm biệt.'),
          ], 0),
          CauLuyen('Không có chi!', [
            LuaChon('どういたしまして。', 'douitashimashite.', 'Không có chi.'),
            LuaChon('ごめんなさい。', 'gomennasai.', 'Tôi xin lỗi.'),
            LuaChon('こんにちは。', 'konnichiwa.', 'Xin chào.'),
          ], 0),
        ],
      ),
    ],
  ),
  Chuong(
    ten: 'Giới thiệu bản thân',
    mauNen: Color(0xFFE0F7FA),
    mauChinh: Color(0xFF00ACC1),
    baiHoc: [
      BaiHoc(
        id: 'b3',
        tieuDe: 'Tên của tôi là...',
        moTa: 'Mở đầu khi gặp người mới\n「はじめまして」「わたしは〜です」',
        cauTruc: [
          CauTruc('はじめまして。', 'hajimemashite.', 'Rất vui được gặp.', 'Nói khi gặp ai đó lần đầu tiên.'),
          CauTruc('わたしは 〜です。', 'watashi wa ~ desu.', 'Tôi là ~.', 'Mẫu giới thiệu tên. Ví dụ: わたしは ランです。(Tôi là Lan.)'),
          CauTruc('よろしく おねがいします。', 'yoroshiku onegaishimasu.', 'Mong được giúp đỡ.', 'Nói ở cuối phần tự giới thiệu.'),
        ],
        cau: [
          CauLuyen('Rất vui được gặp bạn!', [
            LuaChon('はじめまして。', 'hajimemashite.', 'Rất vui được gặp.'),
            LuaChon('さようなら。', 'sayounara.', 'Tạm biệt.'),
            LuaChon('おやすみ。', 'oyasumi.', 'Chúc ngủ ngon.'),
          ], 0),
          CauLuyen('Tôi là Lan.', [
            LuaChon('ありがとう。', 'arigatou.', 'Cảm ơn.'),
            LuaChon('わたしは ランです。', 'watashi wa Ran desu.', 'Tôi là Lan.'),
            LuaChon('おはよう。', 'ohayou.', 'Chào buổi sáng.'),
          ], 1),
          CauLuyen('Mong bạn giúp đỡ!', [
            LuaChon('よろしく おねがいします。', 'yoroshiku onegaishimasu.', 'Mong được giúp đỡ.'),
            LuaChon('さようなら。', 'sayounara.', 'Tạm biệt.'),
            LuaChon('こんにちは。', 'konnichiwa.', 'Xin chào.'),
          ], 0),
        ],
      ),
      BaiHoc(
        id: 'b4',
        tieuDe: 'Tôi đến từ Việt Nam',
        moTa: 'Nói về quê hương và nghề nghiệp\n「ベトナム」「にほん」「がくせい」',
        cauTruc: [
          CauTruc('わたしは ベトナムから きました。', 'watashi wa betonamu kara kimashita.', 'Tôi đến từ Việt Nam.', 'Mẫu: わたしは 〜から きました。(Tôi đến từ ~.)'),
          CauTruc('わたしは ベトナムじんです。', 'watashi wa betonamu jin desu.', 'Tôi là người Việt Nam.', 'Thêm じん sau tên nước để chỉ quốc tịch.'),
          CauTruc('わたしは がくせいです。', 'watashi wa gakusei desu.', 'Tôi là học sinh / sinh viên.', 'Mẫu: わたしは 〜です。 dùng để nói về nghề nghiệp.'),
        ],
        cau: [
          CauLuyen('Việt Nam', [
            LuaChon('ベトナム', 'betonamu', 'Việt Nam'),
            LuaChon('にほん', 'nihon', 'Nhật Bản'),
            LuaChon('がくせい', 'gakusei', 'Học sinh'),
          ], 0),
          CauLuyen('Nhật Bản', [
            LuaChon('がくせい', 'gakusei', 'Học sinh'),
            LuaChon('にほん', 'nihon', 'Nhật Bản'),
            LuaChon('ベトナム', 'betonamu', 'Việt Nam'),
          ], 1),
          CauLuyen('Tôi là học sinh.', [
            LuaChon('わたしは がくせいです。', 'watashi wa gakusei desu.', 'Tôi là học sinh.'),
            LuaChon('わたしは にほんです。', 'watashi wa nihon desu.', 'Tôi là Nhật Bản.'),
            LuaChon('ありがとう。', 'arigatou.', 'Cảm ơn.'),
          ], 0),
        ],
      ),
    ],
  ),
];

// Các bài đã hoàn thành. Giữ trong bộ nhớ để màn hình cập nhật ngay,
// đồng thời lưu xuống máy nên tắt app mở lại vẫn còn.
final ValueNotifier<Set<String>> baiDaXong = ValueNotifier<Set<String>>({});

const String _khoaBaiDaXong = 'bai_da_xong';

/// Đọc các bài đã hoàn thành từ máy. Gọi một lần khi mở app (trong main).
Future<void> taiBaiDaXong() async {
  final daLuu = await KhoLuuTru.layLuaChonDanhSach(_khoaBaiDaXong);
  baiDaXong.value = daLuu.toSet();
}

/// Đánh dấu một bài đã xong, và lưu xuống máy.
void danhDauXong(String id) {
  baiDaXong.value = {...baiDaXong.value, id};
  KhoLuuTru.luuLuaChon(_khoaBaiDaXong, baiDaXong.value.toList());
}

enum TrangThaiBai { daXong, dangMo, khoa }

/// Bài đang mở khi mọi bài đứng trước nó đã xong.
TrangThaiBai trangThaiBai(BaiHoc bai, Set<String> daXong) {
  if (daXong.contains(bai.id)) return TrangThaiBai.daXong;
  for (final c in kChuong) {
    for (final b in c.baiHoc) {
      if (b.id == bai.id) return TrangThaiBai.dangMo;
      if (!daXong.contains(b.id)) return TrangThaiBai.khoa;
    }
  }
  return TrangThaiBai.khoa;
}