import 'package:flutter/material.dart';
import '../main.dart';
import '../models/cau_hoi.dart';
import '../services/kho_luu_tru.dart';
import 'man_lam_bai_thi.dart';

class _BoDe {
  final String ten;
  final String moTa;
  final IconData icon;
  final Color mau;
  final List<CauHoi> cauHoi;
  const _BoDe(this.ten, this.moTa, this.icon, this.mau, this.cauHoi);
}

class QuizTab extends StatefulWidget {
  const QuizTab({super.key});

  @override
  State<QuizTab> createState() => _QuizTabState();
}

class _QuizTabState extends State<QuizTab> {
  static const List<String> _capDo = ['N5', 'N4', 'N3', 'N2', 'N1'];
  String _capDoChon = 'N5';

  // Lần làm bài điểm cao nhất của từng bộ đề (khoá là tên bộ đề, ví dụ "Từ vựng N5").
  Map<String, KetQuaQuiz> _diemCao = {};

  static const List<_BoDe> _boDe = [
    _BoDe('Từ vựng', 'Nghĩa và cách dùng từ cơ bản', Icons.translate,
        Color(0xFF42A5F5), tuVungN5),
    _BoDe('Kanji', 'Cách đọc và nghĩa của chữ Hán', Icons.draw,
        Color(0xFF26C6DA), kanjiN5),
    _BoDe('Ngữ pháp', 'Trợ từ và cấu trúc câu', Icons.edit_note,
        Color(0xFF5C6BC0), nguPhapN5),
  ];

  @override
  void initState() {
    super.initState();
    _taiDiem();
  }

  String get _tenThiThu => 'Thi thử tổng hợp $_capDoChon';

  // Đọc các lần làm bài đã lưu, giữ lại lần điểm cao nhất của mỗi bộ đề.
  Future<void> _taiDiem() async {
    final ds = await KhoLuuTru.layKetQuaQuiz();
    final cao = <String, KetQuaQuiz>{};
    for (final kq in ds) {
      final cu = cao[kq.boDe];
      if (cu == null || kq.diem > cu.diem) cao[kq.boDe] = kq;
    }
    if (!mounted) return;
    setState(() => _diemCao = cao);
  }

  String _chuDiemCao(String boDe) {
    final kq = _diemCao[boDe];
    if (kq == null) return 'Chưa làm bài';
    return 'Điểm cao nhất: ${kq.diem}/${kq.tong}';
  }

  void _chonCapDo(String c) {
    if (c != 'N5') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đề $c sắp ra mắt'),
          duration: const Duration(seconds: 1),
        ),
      );
      return;
    }
    setState(() => _capDoChon = c);
  }

  void _lamBai(String tieuDe, List<CauHoi> ds) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(tieuDe: tieuDe, cauHoi: ds),
      ),
    ).then((_) => _taiDiem()); // quay về thì cập nhật lại điểm cao nhất
  }

  // Mỗi lần làm lấy ngẫu nhiên tối đa 10 câu trong ngân hàng câu hỏi của bộ đề.
  List<CauHoi> _chon10Cau(List<CauHoi> ds) =>
      ([...ds]..shuffle()).take(10).toList();

  void _thiThu() {
    final tatCa = [...tuVungN5, ...kanjiN5, ...nguPhapN5]..shuffle();
    _lamBai(_tenThiThu, tatCa.take(10).toList());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _banner(),
            const SizedBox(height: 24),
            const Text('Chọn cấp độ',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: _capDo.map((c) {
                final chon = c == _capDoChon;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => _chonCapDo(c),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: chon ? kXanhBien : kXanhNhat,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          Text(
                            c,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: chon ? Colors.white : Colors.grey.shade600,
                            ),
                          ),
                          if (c != 'N5')
                            Icon(Icons.lock,
                                size: 14, color: Colors.grey.shade500),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            const Text('Bộ đề luyện tập',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ..._boDe.map(_theBoDe),
            const SizedBox(height: 12),
            _theThiThu(),
          ],
        ),
      ),
    );
  }

  Widget _banner() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kXanhBien, Color(0xFF64B5F6)],
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Row(
        children: [
          LinhVatMay(size: 84),
          SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Luyện thi JLPT',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('Cùng Mây ôn tập mỗi ngày nhé!',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _theBoDe(_BoDe b) {
    final tenBoDe = '${b.ten} $_capDoChon';
    final daLam = _diemCao.containsKey(tenBoDe);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: () => _lamBai(tenBoDe, _chon10Cau(b.cauHoi)),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: kXanhNhat),
          ),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: b.mau,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(b.icon, color: Colors.white, size: 38),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.ten,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(b.moTa,
                        style: TextStyle(
                            fontSize: 15, color: Colors.grey.shade700)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text('${b.cauHoi.length < 10 ? b.cauHoi.length : 10} câu / lần',
                            style: const TextStyle(
                                fontSize: 14,
                                color: kXanhBien,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.emoji_events,
                          size: 16,
                          color: daLam
                              ? Colors.orange.shade400
                              : Colors.grey.shade400,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            _chuDiemCao(tenBoDe),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: daLam
                                  ? Colors.orange.shade700
                                  : Colors.grey.shade500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _theThiThu() {
    return GestureDetector(
      onTap: _thiThu,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [kXanhDam, kXanhBien]),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          children: [
            const Icon(Icons.quiz, color: Colors.white, size: 44),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Thi thử tổng hợp',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('10 câu ngẫu nhiên từ tất cả bộ đề',
                      style: TextStyle(color: Colors.white, fontSize: 15)),
                  const SizedBox(height: 6),
                  Text(_chuDiemCao(_tenThiThu),
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const Icon(Icons.play_circle_fill, color: Colors.white, size: 40),
          ],
        ),
      ),
    );
  }
}