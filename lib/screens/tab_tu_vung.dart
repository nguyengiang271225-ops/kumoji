import 'package:flutter/material.dart';
import '../main.dart';
import '../models/tu_hoc.dart';
import '../services/chuoi_ngay.dart';
import '../services/kho_luu_tru.dart';
import '../services/phat_am.dart';
import 'man_the_ghi_nho.dart';

class VocabularyTab extends StatefulWidget {
  const VocabularyTab({super.key});

  @override
  State<VocabularyTab> createState() => _VocabularyTabState();
}

class _VocabularyTabState extends State<VocabularyTab> {
  final TextEditingController _timKiem = TextEditingController();
  String _chuDe = 'Tất cả';
  String _tuKhoa = '';

  // Từ đến hạn ôn tập hôm nay (từ cần ôn lại và từ chưa học lần nào).
  List<TuHoc> _dsDenHan = [];
  int _soDenHan = 0;

  @override
  void initState() {
    super.initState();
    _taiDenHan();
  }

  Future<void> _taiDenHan() async {
    final onTap = await KhoLuuTru.layOnTap();
    final homNay = dinhDangNgay(DateTime.now());
    final quaHan = <TuHoc>[];
    final tuMoi = <TuHoc>[];
    for (final t in danhSachTu) {
      final r = onTap[t.kana];
      if (r == null) {
        tuMoi.add(t);
      } else if ((r['den'] as String).compareTo(homNay) <= 0) {
        quaHan.add(t);
      }
    }
    // Từ quá hạn lâu nhất ôn trước, rồi mới đến từ mới.
    quaHan.sort((a, b) =>
        (onTap[a.kana]!['den'] as String).compareTo(onTap[b.kana]!['den'] as String));
    final tatCa = [...quaHan, ...tuMoi];
    if (!mounted) return;
    setState(() {
      _dsDenHan = tatCa.take(10).toList(); // mỗi buổi ôn tối đa 10 từ
      _soDenHan = tatCa.length;
    });
  }

  void _moOnTap() {
    if (_dsDenHan.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hôm nay không còn từ nào cần ôn. Hẹn bạn ngày mai nhé!'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FlashcardScreen(ds: _dsDenHan, onTapNganQuang: true),
      ),
    ).then((_) {
      if (!mounted) return;
      setState(() {});
      _taiDenHan();
    });
  }

  @override
  void dispose() {
    _timKiem.dispose();
    super.dispose();
  }

  List<TuHoc> get _dsLoc {
    final k = _tuKhoa.trim().toLowerCase();
    return danhSachTu.where((t) {
      final khopChuDe = _chuDe == 'Tất cả' ||
          (_chuDe == 'Yêu thích'
              ? tuYeuThich.contains(t.kana)
              : t.chuDe == _chuDe);
      final khopTim = k.isEmpty ||
          t.kana.contains(k) ||
          t.kanji.contains(k) ||
          t.romaji.toLowerCase().contains(k) ||
          t.nghia.toLowerCase().contains(k);
      return khopChuDe && khopTim;
    }).toList();
  }

  Color _mauChuDe(String chuDe) {
    switch (chuDe) {
      case 'Chào hỏi':
        return const Color(0xFF42A5F5);
      case 'Gia đình':
        return const Color(0xFF5C6BC0);
      case 'Đồ ăn':
        return const Color(0xFF26A69A);
      case 'Động vật':
        return const Color(0xFF29B6F6);
      default:
        return const Color(0xFF26C6DA);
    }
  }

  void _moFlashcard() {
    final ds = _dsLoc;
    if (ds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chưa có từ nào để ôn'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FlashcardScreen(ds: ds)),
    ).then((_) => setState(() {})); // cập nhật lại tim khi quay về
  }

  void _xemChiTiet(TuHoc t) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    t.hienThi,
                    style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: kXanhDam),
                  ),
                ),
                const LinhVatMay(size: 64),
              ],
            ),
            Text(
              t.kanji.isNotEmpty ? '${t.kana}  •  ${t.romaji}' : t.romaji,
              style: TextStyle(fontSize: 18, color: Colors.grey.shade700),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: kXanhBien,
                  padding: EdgeInsets.zero,
                ),
                onPressed: () => PhatAm.doc(t.kana),
                icon: const Icon(Icons.volume_up),
                label: const Text('Nghe phát âm',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 8),
            Text(t.nghia,
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: kXanhBien)),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: kXanhNhat,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ví dụ',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: kXanhBien)),
                  const SizedBox(height: 6),
                  Text(t.viDu,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(t.viDuDich,
                      style:
                      TextStyle(fontSize: 16, color: Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: kXanhBien,
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () => PhatAm.doc(t.viDu),
                    icon: const Icon(Icons.volume_up, size: 20),
                    label: const Text('Nghe câu ví dụ'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ds = _dsLoc;
    final dsChip = ['Tất cả', 'Yêu thích', ...dsChuDe];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _banner(),
            const SizedBox(height: 20),

            // Ô tìm kiếm
            TextField(
              controller: _timKiem,
              onChanged: (v) => setState(() => _tuKhoa = v),
              decoration: InputDecoration(
                hintText: 'Tìm theo chữ Nhật, romaji hoặc nghĩa...',
                prefixIcon: const Icon(Icons.search, color: kXanhBien),
                suffixIcon: _tuKhoa.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() {
                    _timKiem.clear();
                    _tuKhoa = '';
                  }),
                ),
                filled: true,
                fillColor: kXanhNhat,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Lọc theo chủ đề
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: dsChip.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final c = dsChip[i];
                  final chon = c == _chuDe;
                  return GestureDetector(
                    onTap: () => setState(() => _chuDe = c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: chon ? kXanhBien : kXanhNhat,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          if (c == 'Yêu thích')
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Icon(Icons.favorite,
                                  size: 16,
                                  color: chon
                                      ? Colors.white
                                      : Colors.pink.shade300),
                            ),
                          Text(
                            c,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: chon ? Colors.white : Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Danh sách từ
            if (ds.isEmpty) _trong() else ...ds.map(_theTu),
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
      child: Row(
        children: [
          const LinhVatMay(size: 84),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Từ vựng N5',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  '${danhSachTu.length} từ  •  ${tuYeuThich.length} yêu thích',
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: kXanhBien,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22)),
                  ),
                  onPressed: _moFlashcard,
                  icon: const Icon(Icons.style),
                  label: const Text('Ôn bằng Flashcard',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white, width: 2),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22)),
                  ),
                  onPressed: _moOnTap,
                  icon: const Icon(Icons.schedule),
                  label: Text('Ôn từ đến hạn ($_soDenHan)',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _theTu(TuHoc t) {
    final yeuThich = tuYeuThich.contains(t.kana);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: () => _xemChiTiet(t),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: kXanhNhat),
          ),
          child: Row(
            children: [
              Container(
                width: 84,
                height: 84,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _mauChuDe(t.chuDe),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      t.hienThi,
                      style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.kana,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(t.romaji,
                        style: TextStyle(
                            fontSize: 15, color: Colors.grey.shade600)),
                    const SizedBox(height: 4),
                    Text(t.nghia,
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: kXanhBien)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => setState(() => doiYeuThich(t)),
                icon: Icon(
                  yeuThich ? Icons.favorite : Icons.favorite_border,
                  color: Colors.pink.shade300,
                  size: 32,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _trong() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            const LinhVatMay(size: 90),
            const SizedBox(height: 12),
            Text(
              _chuDe == 'Yêu thích' && _tuKhoa.isEmpty
                  ? 'Chưa có từ yêu thích nào.\nBấm trái tim để lưu từ nhé!'
                  : 'Mây không tìm thấy từ nào.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }
}