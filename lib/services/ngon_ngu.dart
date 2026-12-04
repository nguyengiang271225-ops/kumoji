import 'package:flutter/foundation.dart';
import 'kho_luu_tru.dart';

/// Tên hiển thị của từng ngôn ngữ -> mã ngôn ngữ.
const Map<String, String> kMaNgonNgu = {
  'Tiếng Việt': 'vi',
  'English': 'en',
  '한국어': 'ko',
  '简体中文': 'zh',
};

/// Ngôn ngữ đang dùng. Màn hình nào bọc trong ValueListenableBuilder sẽ đổi ngay.
final ValueNotifier<String> maNgonNgu = ValueNotifier<String>('vi');

/// Đọc ngôn ngữ đã lưu. Gọi một lần khi mở app (trong main).
Future<void> taiNgonNgu() async {
  final ma = await KhoLuuTru.layLuaChon<String>('ma_ngon_ngu');
  if (ma != null && _banDich.containsKey(ma)) maNgonNgu.value = ma;
}

/// Đổi ngôn ngữ và lưu xuống máy.
Future<void> doiNgonNgu(String ma) async {
  maNgonNgu.value = ma;
  await KhoLuuTru.luuLuaChon('ma_ngon_ngu', ma);
}

/// Lấy chữ theo khoá. Thiếu bản dịch thì dùng tiếng Việt.
String t(String khoa) =>
    _banDich[maNgonNgu.value]?[khoa] ?? _banDich['vi']![khoa] ?? khoa;

const Map<String, Map<String, String>> _banDich = {
  'vi': {
    'lang_nhan': 'NGÔN NGỮ HIỆN TẠI',
    'lang_hoi': 'Bạn học tiếng Nhật\nbằng ngôn ngữ nào?',
    'tiep_tuc': 'Tiếp tục',
    'nav_home': 'Trang chủ',
    'nav_vocab': 'Từ vựng',
    'nav_quiz': 'Luyện thi',
    'nav_video': 'Video',
    'nav_account': 'Tài khoản',
  },
  'en': {
    'lang_nhan': 'CURRENT LANGUAGE',
    'lang_hoi': 'Which language do you\nlearn Japanese in?',
    'tiep_tuc': 'Continue',
    'nav_home': 'Home',
    'nav_vocab': 'Vocabulary',
    'nav_quiz': 'Practice',
    'nav_video': 'Video',
    'nav_account': 'Account',
  },
  'ko': {
    'lang_nhan': '현재 언어',
    'lang_hoi': '어떤 언어로\n일본어를 배우시겠어요?',
    'tiep_tuc': '계속',
    'nav_home': '홈',
    'nav_vocab': '단어',
    'nav_quiz': '시험',
    'nav_video': '비디오',
    'nav_account': '계정',
  },
  'zh': {
    'lang_nhan': '当前语言',
    'lang_hoi': '你想用哪种语言\n学习日语？',
    'tiep_tuc': '继续',
    'nav_home': '首页',
    'nav_vocab': '词汇',
    'nav_quiz': '考试',
    'nav_video': '视频',
    'nav_account': '账户',
  },
};