import '../services/kho_luu_tru.dart';

class TuHoc {
  final String kana;
  final String kanji; // để '' nếu từ không có kanji
  final String romaji;
  final String nghia;
  final String chuDe;
  final String viDu;
  final String viDuDich;

  const TuHoc(this.kana, this.kanji, this.romaji, this.nghia, this.chuDe,
      this.viDu, this.viDuDich);

  String get hienThi => kanji.isNotEmpty ? kanji : kana;
}

// Danh sách từ yêu thích. Giữ trong bộ nhớ để các màn hình đọc nhanh,
// đồng thời được lưu xuống máy nên mở lại app vẫn còn.
final Set<String> tuYeuThich = {};

/// Đọc danh sách yêu thích đã lưu trên máy. Gọi một lần khi mở app (trong main).
Future<void> taiYeuThich() async {
  final daLuu = await KhoLuuTru.layYeuThich();
  tuYeuThich
    ..clear()
    ..addAll(daLuu);
}

/// Bật/tắt yêu thích một từ, và lưu xuống máy.
void doiYeuThich(TuHoc t) {
  if (!tuYeuThich.remove(t.kana)) {
    tuYeuThich.add(t.kana);
  }
  KhoLuuTru.luuYeuThich(Set.of(tuYeuThich));
}

const List<String> dsChuDe = [
  'Chào hỏi',
  'Gia đình',
  'Đồ ăn',
  'Động vật',
  'Số đếm',
];

const List<TuHoc> danhSachTu = [
  // ----- Chào hỏi -----
  TuHoc('こんにちは', '', 'konnichiwa', 'Xin chào (ban ngày)', 'Chào hỏi',
      'こんにちは、はじめまして。', 'Xin chào, rất vui được gặp bạn.'),
  TuHoc('おはよう', '', 'ohayou', 'Chào buổi sáng', 'Chào hỏi',
      'おはようございます、たなかさん。', 'Chào buổi sáng, anh Tanaka.'),
  TuHoc('ありがとう', '', 'arigatou', 'Cảm ơn', 'Chào hỏi',
      'ほんとうに ありがとう。', 'Thật sự cảm ơn bạn.'),
  TuHoc('すみません', '', 'sumimasen', 'Xin lỗi / Xin phép', 'Chào hỏi',
      'すみません、トイレは どこですか。', 'Xin lỗi, nhà vệ sinh ở đâu ạ?'),
  TuHoc('さようなら', '', 'sayounara', 'Tạm biệt', 'Chào hỏi',
      'さようなら、また あした。', 'Tạm biệt, hẹn mai gặp lại.'),

  // ----- Gia đình -----
  TuHoc('かぞく', '家族', 'kazoku', 'Gia đình', 'Gia đình',
      'わたしの かぞくは よにんです。', 'Gia đình tôi có bốn người.'),
  TuHoc('おかあさん', 'お母さん', 'okaasan', 'Mẹ', 'Gia đình',
      'おかあさんは りょうりが じょうずです。', 'Mẹ nấu ăn giỏi.'),
  TuHoc('おとうさん', 'お父さん', 'otousan', 'Bố', 'Gia đình',
      'おとうさんは かいしゃいんです。', 'Bố tôi là nhân viên công ty.'),
  TuHoc('ともだち', '友達', 'tomodachi', 'Bạn bè', 'Gia đình',
      'ともだちと えいがを みます。', 'Tôi xem phim với bạn.'),
  TuHoc('いもうと', '妹', 'imouto', 'Em gái', 'Gia đình',
      'いもうとは ちゅうがくせいです。', 'Em gái tôi là học sinh cấp hai.'),

  // ----- Đồ ăn -----
  TuHoc('ごはん', '', 'gohan', 'Cơm / bữa ăn', 'Đồ ăn',
      'まいあさ ごはんを たべます。', 'Mỗi sáng tôi ăn cơm.'),
  TuHoc('みず', '水', 'mizu', 'Nước', 'Đồ ăn',
      'みずを ください。', 'Cho tôi xin nước.'),
  TuHoc('おちゃ', 'お茶', 'ocha', 'Trà', 'Đồ ăn',
      'おちゃを のみます。', 'Tôi uống trà.'),
  TuHoc('たまご', '卵', 'tamago', 'Trứng', 'Đồ ăn',
      'たまごが すきです。', 'Tôi thích trứng.'),
  TuHoc('パン', '', 'pan', 'Bánh mì', 'Đồ ăn',
      'あさは パンを たべます。', 'Buổi sáng tôi ăn bánh mì.'),

  // ----- Động vật -----
  TuHoc('ねこ', '猫', 'neko', 'Con mèo', 'Động vật',
      'ねこが ねています。', 'Con mèo đang ngủ.'),
  TuHoc('いぬ', '犬', 'inu', 'Con chó', 'Động vật',
      'いぬと さんぽします。', 'Tôi đi dạo với chó.'),
  TuHoc('とり', '鳥', 'tori', 'Con chim', 'Động vật',
      'とりが とんでいます。', 'Chim đang bay.'),
  TuHoc('さかな', '魚', 'sakana', 'Con cá', 'Động vật',
      'さかなが およいでいます。', 'Cá đang bơi.'),
  TuHoc('うま', '馬', 'uma', 'Con ngựa', 'Động vật',
      'うまは はやいです。', 'Ngựa chạy nhanh.'),

  // ----- Số đếm -----
  TuHoc('いち', '一', 'ichi', 'Số 1', 'Số đếm',
      'いち、に、さん。', 'Một, hai, ba.'),
  TuHoc('に', '二', 'ni', 'Số 2', 'Số đếm',
      'いまは にじです。', 'Bây giờ là hai giờ.'),
  TuHoc('さん', '三', 'san', 'Số 3', 'Số đếm',
      'さんにんで いきます。', 'Ba người cùng đi.'),
  TuHoc('ご', '五', 'go', 'Số 5', 'Số đếm',
      'ごじに あいましょう。', 'Gặp nhau lúc 5 giờ nhé.'),
  TuHoc('じゅう', '十', 'juu', 'Số 10', 'Số đếm',
      'じゅうにんが きました。', 'Mười người đã đến.'),
];