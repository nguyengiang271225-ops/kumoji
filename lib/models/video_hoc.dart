import 'package:flutter/material.dart';

/// Một dòng thoại trong video để luyện đọc theo (lồng tiếng).
class DongThoai {
  final String kana;
  final String romaji;
  final String nghia;

  const DongThoai(this.kana, this.romaji, this.nghia);
}

/// Một video luyện nghe và lồng tiếng.
class VideoHoc {
  final String id;
  final String tieuDe;
  final String theLoai;
  final String doKho;
  final int thoiLuongGiay;
  final int luotXem;

  /// Hình bìa tạm: biểu tượng lớn trên nền chuyển màu.
  final IconData bieuTuong;
  final Color mauDau;
  final Color mauCuoi;
  final List<DongThoai> loiThoai;

  const VideoHoc({
    required this.id,
    required this.tieuDe,
    required this.theLoai,
    required this.doKho,
    required this.thoiLuongGiay,
    required this.luotXem,
    required this.bieuTuong,
    required this.mauDau,
    required this.mauCuoi,
    required this.loiThoai,
  });

  /// Thời lượng dạng mm:ss, ví dụ 00:26.
  String get thoiLuong {
    final phut = (thoiLuongGiay ~/ 60).toString().padLeft(2, '0');
    final giay = (thoiLuongGiay % 60).toString().padLeft(2, '0');
    return '$phut:$giay';
  }

  /// Lượt xem rút gọn, ví dụ 1.2k.
  String get luotXemNganGon {
    if (luotXem < 1000) return '$luotXem';
    final k = (luotXem / 1000).toStringAsFixed(1);
    return '${k.endsWith('.0') ? k.substring(0, k.length - 2) : k}k';
  }
}

const List<String> cacTheLoaiVideo = [
  'Tất cả',
  'Hoạt hình',
  'Âm nhạc',
  'Đời sống',
  'Du lịch',
];

const List<VideoHoc> danhSachVideoMau = [
  VideoHoc(
    id: 'v7',
    tieuDe: 'Chào hỏi cùng Mây',
    theLoai: 'Hoạt hình',
    doKho: 'Dễ',
    thoiLuongGiay: 16,
    luotXem: 3600,
    bieuTuong: Icons.cloud,
    mauDau: Color(0xFF42A5F5),
    mauCuoi: Color(0xFF0D47A1),
    loiThoai: [
      DongThoai('こんにちは！わたしはくもです。', 'konnichiwa! watashi wa kumo desu.', 'Xin chào! Mình là đám mây.'),
      DongThoai('いっしょにべんきょうしよう', 'issho ni benkyou shiyou', 'Cùng học nhé'),
    ],
  ),
  VideoHoc(
    id: 'v1',
    tieuDe: 'Chào buổi sáng nhé!',
    theLoai: 'Đời sống',
    doKho: 'Dễ',
    thoiLuongGiay: 18,
    luotXem: 1200,
    bieuTuong: Icons.wb_sunny,
    mauDau: Color(0xFF64B5F6),
    mauCuoi: Color(0xFF1E88E5),
    loiThoai: [
      DongThoai('おはよう！', 'ohayou!', 'Chào buổi sáng!'),
      DongThoai('きょうもがんばろう', 'kyou mo ganbarou', 'Hôm nay cũng cố gắng nhé'),
    ],
  ),
  VideoHoc(
    id: 'v2',
    tieuDe: 'Bữa sáng của mình',
    theLoai: 'Đời sống',
    doKho: 'Dễ',
    thoiLuongGiay: 14,
    luotXem: 3100,
    bieuTuong: Icons.free_breakfast,
    mauDau: Color(0xFF4DD0E1),
    mauCuoi: Color(0xFF0288D1),
    loiThoai: [
      DongThoai('いただきます', 'itadakimasu', 'Xin phép được ăn (nói trước bữa ăn)'),
      DongThoai('おいしい！', 'oishii!', 'Ngon quá!'),
      DongThoai('ごちそうさまでした', 'gochisousama deshita', 'Cảm ơn vì bữa ăn'),
    ],
  ),
  VideoHoc(
    id: 'v4',
    tieuDe: 'Tự giới thiệu ngắn',
    theLoai: 'Đời sống',
    doKho: 'Dễ',
    thoiLuongGiay: 26,
    luotXem: 1800,
    bieuTuong: Icons.person,
    mauDau: Color(0xFF4FC3F7),
    mauCuoi: Color(0xFF0277BD),
    loiThoai: [
      DongThoai('はじめまして。わたしはミンです。', 'hajimemashite. watashi wa Min desu.', 'Xin chào, tôi là Minh.'),
      DongThoai('ベトナムからきました', 'betonamu kara kimashita', 'Tôi đến từ Việt Nam'),
      DongThoai('よろしくおねがいします', 'yoroshiku onegaishimasu', 'Rất mong được giúp đỡ'),
    ],
  ),
  VideoHoc(
    id: 'v5',
    tieuDe: 'Bài hát đếm số',
    theLoai: 'Âm nhạc',
    doKho: 'Dễ',
    thoiLuongGiay: 21,
    luotXem: 2700,
    bieuTuong: Icons.music_note,
    mauDau: Color(0xFF26C6DA),
    mauCuoi: Color(0xFF00838F),
    loiThoai: [
      DongThoai('いち、に、さん', 'ichi, ni, san', 'Một, hai, ba'),
      DongThoai('し、ご、ろく', 'shi, go, roku', 'Bốn, năm, sáu'),
      DongThoai('しち、はち、きゅう', 'shichi, hachi, kyuu', 'Bảy, tám, chín'),
    ],
  ),
  VideoHoc(
    id: 'v3',
    tieuDe: 'Hỏi đường ở nhà ga',
    theLoai: 'Du lịch',
    doKho: 'Vừa',
    thoiLuongGiay: 32,
    luotXem: 2300,
    bieuTuong: Icons.train,
    mauDau: Color(0xFF7986CB),
    mauCuoi: Color(0xFF3949AB),
    loiThoai: [
      DongThoai('すみません、えきはどこですか', 'sumimasen, eki wa doko desu ka', 'Xin lỗi, nhà ga ở đâu ạ?'),
      DongThoai('まっすぐいってください', 'massugu itte kudasai', 'Hãy đi thẳng nhé'),
      DongThoai('ありがとうございます', 'arigatou gozaimasu', 'Xin cảm ơn'),
    ],
  ),
  VideoHoc(
    id: 'v6',
    tieuDe: 'Mua đồ ở cửa hàng',
    theLoai: 'Du lịch',
    doKho: 'Vừa',
    thoiLuongGiay: 29,
    luotXem: 900,
    bieuTuong: Icons.shopping_bag,
    mauDau: Color(0xFF5C9CE6),
    mauCuoi: Color(0xFF1A4FA0),
    loiThoai: [
      DongThoai('これをください', 'kore o kudasai', 'Cho tôi cái này'),
      DongThoai('いくらですか', 'ikura desu ka', 'Bao nhiêu tiền ạ?'),
    ],
  ),
];
