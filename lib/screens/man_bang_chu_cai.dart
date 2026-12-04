import 'package:flutter/material.dart';
import '../main.dart';
import '../services/kho_luu_tru.dart';
import '../services/phat_am.dart';

// Mỗi hàng có 5 ô theo cột a, i, u, e, o. Ô trống là '' (không có chữ).
const List<List<String>> _hiragana = [
  ['あ', 'い', 'う', 'え', 'お'],
  ['か', 'き', 'く', 'け', 'こ'],
  ['さ', 'し', 'す', 'せ', 'そ'],
  ['た', 'ち', 'つ', 'て', 'と'],
  ['な', 'に', 'ぬ', 'ね', 'の'],
  ['は', 'ひ', 'ふ', 'へ', 'ほ'],
  ['ま', 'み', 'む', 'め', 'も'],
  ['や', '', 'ゆ', '', 'よ'],
  ['ら', 'り', 'る', 'れ', 'ろ'],
  ['わ', '', '', '', 'を'],
  ['ん', '', '', '', ''],
];

const List<List<String>> _katakana = [
  ['ア', 'イ', 'ウ', 'エ', 'オ'],
  ['カ', 'キ', 'ク', 'ケ', 'コ'],
  ['サ', 'シ', 'ス', 'セ', 'ソ'],
  ['タ', 'チ', 'ツ', 'テ', 'ト'],
  ['ナ', 'ニ', 'ヌ', 'ネ', 'ノ'],
  ['ハ', 'ヒ', 'フ', 'ヘ', 'ホ'],
  ['マ', 'ミ', 'ム', 'メ', 'モ'],
  ['ヤ', '', 'ユ', '', 'ヨ'],
  ['ラ', 'リ', 'ル', 'レ', 'ロ'],
  ['ワ', '', '', '', 'ヲ'],
  ['ン', '', '', '', ''],
];

// Cách đọc (romaji), dùng chung cho cả hai bảng vì hai bảng đọc giống hệt nhau.
const List<List<String>> _romaji = [
  ['a', 'i', 'u', 'e', 'o'],
  ['ka', 'ki', 'ku', 'ke', 'ko'],
  ['sa', 'shi', 'su', 'se', 'so'],
  ['ta', 'chi', 'tsu', 'te', 'to'],
  ['na', 'ni', 'nu', 'ne', 'no'],
  ['ha', 'hi', 'fu', 'he', 'ho'],
  ['ma', 'mi', 'mu', 'me', 'mo'],
  ['ya', '', 'yu', '', 'yo'],
  ['ra', 'ri', 'ru', 're', 'ro'],
  ['wa', '', '', '', 'wo'],
  ['n', '', '', '', ''],
];

// Vài chữ có cách đọc đặc biệt, hiện thêm trong phần chi tiết.
const Map<String, String> _ghiChu = {
  'は': 'Khi làm trợ từ chỉ chủ đề, は đọc là "wa" (ví dụ: わたしは).',
  'へ': 'Khi làm trợ từ chỉ hướng, へ đọc là "e" (ví dụ: がっこうへ).',
  'を': 'Chỉ dùng làm trợ từ, đọc là "o" (ví dụ: ごはんを).',
  'ヲ': 'Rất ít gặp, đọc là "o".',
  'ん': 'Âm mũi, luôn đứng sau một âm khác, không đứng đầu từ.',
  'し': 'Đọc là "shi", không phải "si".',
  'シ': 'Đọc là "shi". Dễ nhầm với ツ (tsu) và ソ (so).',
  'ツ': 'Đọc là "tsu". Dễ nhầm với シ (shi).',
  'ソ': 'Đọc là "so". Dễ nhầm với ン (n).',
  'ン': 'Âm mũi "n", luôn đứng sau một âm khác. Dễ nhầm với ソ (so).',
};

/// Bảng chữ cái Hiragana và Katakana. Bấm vào một chữ để xem to và đánh dấu đã thuộc.
class BangChuCaiScreen extends StatefulWidget {
  const BangChuCaiScreen({super.key});

  @override
  State<BangChuCaiScreen> createState() => _BangChuCaiScreenState();
}

class _BangChuCaiScreenState extends State<BangChuCaiScreen> {
  static const String _khoaLuu = 'chu_cai_da_thuoc';

  // Các chữ đã thuộc, dạng 'hira:あ' hoặc 'kata:ア'.
  Set<String> _daThuoc = {};

  // Thông báo lỗi trong phần chi tiết (ví dụ máy chưa có giọng đọc tiếng Nhật).
  final ValueNotifier<String?> _canhBao = ValueNotifier<String?>(null);

  @override
  void initState() {
    super.initState();
    _tai();
  }

  @override
  void dispose() {
    PhatAm.dung();
    _canhBao.dispose();
    super.dispose();
  }

  Future<void> _tai() async {
    final ds = await KhoLuuTru.layLuaChonDanhSach(_khoaLuu);
    if (!mounted) return;
    setState(() => _daThuoc = ds.toSet());
  }

  Future<void> _doiDaThuoc(String khoa) async {
    setState(() {
      if (!_daThuoc.remove(khoa)) _daThuoc.add(khoa);
    });
    await KhoLuuTru.luuLuaChon(_khoaLuu, _daThuoc.toList());
  }

  int _tongChu(List<List<String>> bang) =>
      bang.expand((hang) => hang).where((c) => c.isNotEmpty).length;

  void _moChiTiet(String tienTo, String chu, String cachDoc) {
    final khoa = '$tienTo:$chu';
    final daThuoc = _daThuoc.contains(khoa);
    _canhBao.value = null;
    final ghiChu = _ghiChu[chu];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              chu,
              style: const TextStyle(
                fontSize: 110,
                fontWeight: FontWeight.bold,
                color: kXanhDam,
              ),
            ),
            Text(
              cachDoc,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: kXanhBien,
              ),
            ),
            if (ghiChu != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: kXanhNhat,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lightbulb_outline,
                        size: 20, color: Colors.orange.shade400),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ghiChu,
                        style: const TextStyle(fontSize: 15, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: kXanhBien,
                  side: const BorderSide(color: kXanhBien, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(27),
                  ),
                ),
                onPressed: () async {
                  final ok = await PhatAm.doc(chu);
                  if (!mounted) return;
                  _canhBao.value = ok
                      ? null
                      : 'Máy chưa có giọng đọc tiếng Nhật. Vào Cài đặt, mục Ngôn ngữ, '
                      'chọn Chuyển văn bản thành giọng nói để cài thêm.';
                },
                icon: const Icon(Icons.volume_up),
                label: const Text(
                  'Nghe phát âm',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            ValueListenableBuilder<String?>(
              valueListenable: _canhBao,
              builder: (context, loi, child) {
                if (loi == null) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    loi,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.red.shade700),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  daThuoc ? Colors.grey.shade300 : const Color(0xFF2E7D32),
                  foregroundColor: daThuoc ? Colors.black87 : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(27),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _doiDaThuoc(khoa);
                },
                icon: Icon(daThuoc ? Icons.undo : Icons.check_circle),
                label: Text(
                  daThuoc ? 'Bỏ đánh dấu' : 'Đánh dấu đã thuộc',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: kNenTrang,
        appBar: AppBar(
          backgroundColor: kXanhBien,
          foregroundColor: Colors.white,
          title: const Text('Bảng chữ cái'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            tabs: [
              Tab(text: 'Hiragana  あ'),
              Tab(text: 'Katakana  ア'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _trang('hira', _hiragana),
            _trang('kata', _katakana),
          ],
        ),
      ),
    );
  }

  Widget _trang(String tienTo, List<List<String>> bang) {
    final tong = _tongChu(bang);
    final soThuoc = _daThuoc.where((k) => k.startsWith('$tienTo:')).length;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // Thanh tiến độ
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: kXanhNhat, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Đã thuộc $soThuoc/$tong chữ',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: kXanhDam,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: tong == 0 ? 0 : soThuoc / tong,
                      minHeight: 10,
                      backgroundColor: kXanhNhat,
                      color: const Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bấm vào một chữ để xem to và đánh dấu đã thuộc.',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Bảng chữ: mỗi hàng 5 ô
            for (var h = 0; h < bang.length; h++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    for (var c = 0; c < 5; c++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: AspectRatio(
                            aspectRatio: 0.85,
                            child: bang[h][c].isEmpty
                                ? const SizedBox()
                                : _oChu(tienTo, bang[h][c], _romaji[h][c]),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _oChu(String tienTo, String chu, String cachDoc) {
    final daThuoc = _daThuoc.contains('$tienTo:$chu');
    return GestureDetector(
      onTap: () => _moChiTiet(tienTo, chu, cachDoc),
      child: Container(
        decoration: BoxDecoration(
          color: daThuoc ? const Color(0xFFE8F5E9) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: daThuoc ? const Color(0xFF2E7D32) : kXanhNhat,
            width: 2,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    chu,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: kXanhDam,
                    ),
                  ),
                  Text(
                    cachDoc,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (daThuoc)
              const Positioned(
                top: 4,
                right: 4,
                child: Icon(Icons.check_circle,
                    size: 14, color: Color(0xFF2E7D32)),
              ),
          ],
        ),
      ),
    );
  }
}