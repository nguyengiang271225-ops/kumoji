import 'package:flutter_tts/flutter_tts.dart';

/// Đọc to chữ hoặc câu tiếng Nhật bằng giọng đọc có sẵn của máy.
///
/// Cách dùng: await PhatAm.doc('あ');
/// Trả về true nếu bắt đầu đọc được, false nếu máy chưa có giọng đọc tiếng Nhật.
class PhatAm {
  static final FlutterTts _tts = FlutterTts();
  static bool _daCauHinh = false;

  static Future<void> _cauHinh() async {
    if (_daCauHinh) return;
    await _tts.setLanguage('ja-JP');
    await _tts.setPitch(1.0);
    _daCauHinh = true;
  }

  /// [toc] là tốc độ đọc, từ 0.0 (rất chậm) đến 1.0 (nhanh). Người mới nên để chậm.
  static Future<bool> doc(String noiDung, {double toc = 0.4}) async {
    try {
      await _cauHinh();

      // Kiểm tra máy có giọng tiếng Nhật không. Một số nền tảng không hỗ trợ
      // câu hỏi này, khi đó cứ thử đọc.
      try {
        final co = await _tts.isLanguageAvailable('ja-JP');
        if (co == false || co == 0) return false;
      } catch (_) {}

      await _tts.stop();
      await _tts.setSpeechRate(toc);
      await _tts.speak(noiDung);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> dung() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}