import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../models/bai_hoc.dart';
import '../models/tu_hoc.dart';
import '../services/chuoi_ngay.dart';
import '../services/kho_luu_tru.dart';
import '../services/ngon_ngu.dart';
import '../services/phat_am.dart';

// ===================== DỮ LIỆU DÙNG CHUNG =====================
class _TongQuan {
  final int tongExp;
  final int chuoi;
  final int soNgayHoc;
  final int baiXong;
  final int tongBai;
  final int soTuYeuThich;
  final int soTuDaOn;
  final double tiLeQuizCao;
  final Map<String, int> expNgay;
  final Set<String> ngayHoc;
  final List<KetQuaQuiz> quiz;

  const _TongQuan({
    required this.tongExp,
    required this.chuoi,
    required this.soNgayHoc,
    required this.baiXong,
    required this.tongBai,
    required this.soTuYeuThich,
    required this.soTuDaOn,
    required this.tiLeQuizCao,
    required this.expNgay,
    required this.ngayHoc,
    required this.quiz,
  });
}

Future<_TongQuan> _taiTongQuan() async {
  final exp = await KhoLuuTru.layExpTheoNgay();
  final ngayHoc = await KhoLuuTru.layNgayHoc();
  final quiz = await KhoLuuTru.layKetQuaQuiz();
  final onTap = await KhoLuuTru.layOnTap();

  var tongBai = 0;
  for (final c in kChuong) {
    tongBai += c.baiHoc.length;
  }
  var cao = 0.0;
  for (final kq in quiz) {
    if (kq.phanTram / 100 > cao) cao = kq.phanTram / 100;
  }
  return _TongQuan(
    tongExp: exp.values.fold(0, (a, b) => a + b),
    chuoi: tinhChuoiNgay(ngayHoc, DateTime.now()),
    soNgayHoc: ngayHoc.length,
    baiXong: baiDaXong.value.length,
    tongBai: tongBai,
    soTuYeuThich: tuYeuThich.length,
    soTuDaOn: onTap.length,
    tiLeQuizCao: cao,
    expNgay: exp,
    ngayHoc: ngayHoc,
    quiz: quiz,
  );
}

double _ti(num a, num b) => b == 0 ? 0.0 : (a / b).clamp(0.0, 1.0).toDouble();

String _ngayVN(String khoa) {
  final p = khoa.split('-');
  return p.length == 3 ? '${p[2]}/${p[1]}/${p[0]}' : khoa;
}

// ===================== THÀNH PHẦN GIAO DIỆN CHUNG =====================
Widget _the({required Widget child, EdgeInsets padding = const EdgeInsets.all(18)}) {
  return Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: kXanhNhat),
    ),
    child: child,
  );
}

Widget _tieuDeMuc(String chu) => Padding(
  padding: const EdgeInsets.only(bottom: 12),
  child: Text(chu, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
);

class _ManKhung extends StatelessWidget {
  final String tieuDe;
  final List<Widget> children;
  const _ManKhung({required this.tieuDe, required this.children});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kNenTrang,
      appBar: AppBar(
        backgroundColor: kXanhBien,
        foregroundColor: Colors.white,
        title: Text(tieuDe),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: children,
          ),
        ),
      ),
    );
  }
}

// Màn cần đọc dữ liệu học: hiện vòng xoay rồi dựng nội dung.
class _CoDuLieu extends StatelessWidget {
  final String tieuDe;
  final List<Widget> Function(_TongQuan d) dung;
  const _CoDuLieu({required this.tieuDe, required this.dung});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_TongQuan>(
      future: _taiTongQuan(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return _ManKhung(tieuDe: tieuDe, children: const [
            Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            ),
          ]);
        }
        return _ManKhung(tieuDe: tieuDe, children: dung(snap.data!));
      },
    );
  }
}

Widget _oSo(IconData icon, Color mau, String so, String nhan) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: kXanhNhat),
    ),
    child: Row(
      children: [
        Icon(icon, color: mau, size: 30),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(so, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text(nhan, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _thanhTienDo(double v) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: LinearProgressIndicator(
      value: v,
      minHeight: 8,
      backgroundColor: Colors.grey.shade200,
      valueColor: AlwaysStoppedAnimation<Color>(
        v >= 1 ? const Color(0xFF2E7D32) : kXanhBien,
      ),
    ),
  );
}

Widget _trong(String chu) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 24),
  child: Center(
    child: Column(
      children: [
        const LinhVatMay(size: 80),
        const SizedBox(height: 10),
        Text(chu,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
      ],
    ),
  ),
);

const List<Color> _mauHuyChuong = [
  Color(0xFFFFC107),
  Color(0xFFB0BEC5),
  Color(0xFFD7A27A),
];

Widget _huyChuong(int i) {
  return CircleAvatar(
    radius: 17,
    backgroundColor: i < 3 ? _mauHuyChuong[i] : Colors.grey.shade200,
    child: Text(
      '${i + 1}',
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: i < 3 ? Colors.white : Colors.grey.shade700,
      ),
    ),
  );
}

// ===================== 1. TIẾN ĐỘ HỌC =====================
class TienDoHocScreen extends StatelessWidget {
  const TienDoHocScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _CoDuLieu(
      tieuDe: 'Tiến độ học',
      dung: (d) => [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.0,
          children: [
            _oSo(Icons.bolt, Colors.orange, '${d.tongExp}', 'Tổng exp'),
            _oSo(Icons.local_fire_department, Colors.deepOrange, '${d.chuoi}', 'Chuỗi ngày'),
            _oSo(Icons.calendar_month, kXanhBien, '${d.soNgayHoc}', 'Ngày đã học'),
            _oSo(Icons.menu_book, Colors.teal, '${d.baiXong}/${d.tongBai}', 'Bài đã xong'),
            _oSo(Icons.favorite, Colors.pink.shade300, '${d.soTuYeuThich}', 'Từ yêu thích'),
            _oSo(Icons.style, Colors.indigo, '${d.soTuDaOn}', 'Từ đã ôn'),
          ],
        ),
        const SizedBox(height: 20),
        _the(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _tieuDeMuc('Tiến độ từng chương'),
              for (final c in kChuong)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Builder(builder: (context) {
                    final xong = c.baiHoc.where((b) => baiDaXong.value.contains(b.id)).length;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(c.ten,
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.w600)),
                            ),
                            Text('$xong/${c.baiHoc.length} bài',
                                style: TextStyle(color: Colors.grey.shade700)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _thanhTienDo(_ti(xong, c.baiHoc.length)),
                      ],
                    );
                  }),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _the(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _tieuDeMuc('Bộ đề gần đây'),
              if (d.quiz.isEmpty)
                Text('Chưa làm bộ đề nào.', style: TextStyle(color: Colors.grey.shade700))
              else
                for (final kq in d.quiz.take(5))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.quiz, color: kXanhBien, size: 22),
                        const SizedBox(width: 10),
                        Expanded(child: Text(kq.boDe, style: const TextStyle(fontSize: 15))),
                        Text('${kq.diem}/${kq.tong}',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: kXanhBien)),
                        const SizedBox(width: 10),
                        Text('${kq.thoiGian.day}/${kq.thoiGian.month}',
                            style: TextStyle(color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

// ===================== 2. DANH HIỆU =====================
class _HuyHieu {
  final String ten;
  final String moTa;
  final IconData icon;
  final Color mau;
  final double tienDo;
  const _HuyHieu(this.ten, this.moTa, this.icon, this.mau, this.tienDo);
}

List<_HuyHieu> _taoHuyHieu(_TongQuan d) {
  var chuongTot = 0.0;
  for (final c in kChuong) {
    final xong = c.baiHoc.where((b) => baiDaXong.value.contains(b.id)).length;
    final v = _ti(xong, c.baiHoc.length);
    if (v > chuongTot) chuongTot = v;
  }
  return [
    _HuyHieu('Bước đầu', 'Hoàn thành 1 bài học', Icons.flag, const Color(0xFF66BB6A),
        _ti(d.baiXong, 1)),
    _HuyHieu('Mây chăm chỉ', 'Học liên tiếp 7 ngày', Icons.calendar_month,
        const Color(0xFF4DB6AC), _ti(d.chuoi, 7)),
    _HuyHieu('Vua điểm danh', 'Học liên tiếp 14 ngày', Icons.verified,
        const Color(0xFF1E88E5), _ti(d.chuoi, 14)),
    _HuyHieu('Mây con', 'Hoàn thành 1 chương cơ bản', Icons.cloud,
        const Color(0xFF64B5F6), chuongTot),
    _HuyHieu('Học giả', 'Hoàn thành mọi bài học', Icons.school, const Color(0xFF5C6BC0),
        _ti(d.baiXong, d.tongBai)),
    _HuyHieu('Người sưu tầm', 'Lưu 5 từ yêu thích', Icons.favorite,
        const Color(0xFF4DD0E1), _ti(d.soTuYeuThich, 5)),
    _HuyHieu('Chăm ôn tập', 'Ôn flashcard 10 từ', Icons.style, const Color(0xFF7E57C2),
        _ti(d.soTuDaOn, 10)),
    _HuyHieu('Người luyện thi', 'Làm 5 lượt bộ đề', Icons.quiz, const Color(0xFFFFA726),
        _ti(d.quiz.length, 5)),
    _HuyHieu('Giọt sương bạc', 'Đạt điểm tuyệt đối ở một bộ đề', Icons.military_tech,
        const Color(0xFF7986CB), d.tiLeQuizCao >= 1 ? 1.0 : d.tiLeQuizCao),
  ];
}

class DanhHieuScreen extends StatelessWidget {
  const DanhHieuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _CoDuLieu(
      tieuDe: 'Danh hiệu',
      dung: (d) {
        final ds = _taoHuyHieu(d);
        final daDat = ds.where((h) => h.tienDo >= 1).length;
        return [
          _the(
            child: Row(
              children: [
                const Icon(Icons.emoji_events, color: Color(0xFFFFC107), size: 36),
                const SizedBox(width: 12),
                Text('Đã đạt $daDat/${ds.length} danh hiệu',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final h in ds)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _the(
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: h.tienDo >= 1 ? h.mau : h.mau.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(h.icon, color: Colors.white, size: 32),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(h.ten,
                                    style: const TextStyle(
                                        fontSize: 17, fontWeight: FontWeight.bold)),
                              ),
                              if (h.tienDo >= 1)
                                const Icon(Icons.check_circle,
                                    color: Color(0xFF2E7D32), size: 20),
                            ],
                          ),
                          Text(h.moTa,
                              style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
                          const SizedBox(height: 8),
                          _thanhTienDo(h.tienDo),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ];
      },
    );
  }
}

// ===================== 3. SỔ TAY =====================
class SoTayScreen extends StatefulWidget {
  const SoTayScreen({super.key});

  @override
  State<SoTayScreen> createState() => _SoTayScreenState();
}

class _SoTayScreenState extends State<SoTayScreen> {
  @override
  void dispose() {
    PhatAm.dung();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dsTu = danhSachTu.where((t) => tuYeuThich.contains(t.kana)).toList();
    final widgets = <Widget>[];

    if (dsTu.isEmpty) {
      widgets.add(_trong('Sổ tay đang trống.\nVào tab Từ vựng và bấm trái tim để lưu từ nhé!'));
    } else {
      widgets.add(Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Text('${dsTu.length} từ đã lưu',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
      ));
      for (final chuDe in dsChuDe) {
        final nhom = dsTu.where((t) => t.chuDe == chuDe).toList();
        if (nhom.isEmpty) continue;
        widgets.add(_tieuDeMuc(chuDe));
        for (final t in nhom) {
          widgets.add(Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _the(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.hienThi,
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: kXanhDam)),
                        Text(
                          t.kanji.isNotEmpty ? '${t.kana}  •  ${t.romaji}' : t.romaji,
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                        const SizedBox(height: 2),
                        Text(t.nghia,
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: kXanhBien)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Nghe phát âm',
                    onPressed: () => PhatAm.doc(t.kana),
                    icon: const Icon(Icons.volume_up, color: kXanhBien),
                  ),
                  IconButton(
                    tooltip: 'Bỏ khỏi sổ tay',
                    onPressed: () => setState(() => doiYeuThich(t)),
                    icon: Icon(Icons.favorite, color: Colors.pink.shade300),
                  ),
                ],
              ),
            ),
          ));
        }
      }
    }
    return _ManKhung(tieuDe: 'Sổ tay', children: widgets);
  }
}

// ===================== 4. MẸO HỌC =====================
class MeoHocScreen extends StatefulWidget {
  const MeoHocScreen({super.key});

  @override
  State<MeoHocScreen> createState() => _MeoHocScreenState();
}

class _MeoHocScreenState extends State<MeoHocScreen> {
  static const String _khoa = 'meo_yeu_thich';
  static const List<String> _dsMeo = [
    'Học trợ từ は và が bằng câu ví dụ ngắn, đừng cố học thuộc quy tắc khô khan.',
    'Luyện viết Hiragana 10 phút mỗi ngày sẽ nhớ lâu hơn học dồn một buổi.',
    'Đọc to từng từ và nghe phát âm, miệng quen âm thì tai cũng quen.',
    'Ôn lại từ cũ ngay trước khi ngủ, não sẽ củng cố trí nhớ trong giấc ngủ.',
    'Học từ theo chủ đề (gia đình, đồ ăn...) dễ nhớ hơn học từ rời rạc.',
    'Đừng bỏ qua romaji lúc đầu, nhưng hãy tập đọc kana ngay khi có thể.',
    'Mỗi ngày học ít nhưng đều còn hơn một tuần học dồn rồi nghỉ.',
    'Tự đặt một câu ví dụ với mỗi từ mới, câu của chính bạn dễ nhớ nhất.',
  ];

  Set<String> _luu = {};
  bool _chiDaLuu = false;

  @override
  void initState() {
    super.initState();
    _tai();
  }

  Future<void> _tai() async {
    final ds = await KhoLuuTru.layLuaChonDanhSach(_khoa);
    if (!mounted) return;
    setState(() => _luu = ds.toSet());
  }

  Future<void> _doi(int i) async {
    final khoa = '$i';
    setState(() {
      if (!_luu.remove(khoa)) _luu.add(khoa);
    });
    await KhoLuuTru.luuLuaChon(_khoa, _luu.toList());
  }

  Widget _chip(String chu, bool chon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: chon ? kXanhBien : kXanhNhat,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(chu,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                color: chon ? Colors.white : Colors.grey.shade700)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chiSo = [
      for (var i = 0; i < _dsMeo.length; i++)
        if (!_chiDaLuu || _luu.contains('$i')) i
    ];
    return _ManKhung(
      tieuDe: 'Mẹo học',
      children: [
        Row(
          children: [
            _chip('Tất cả', !_chiDaLuu, () => setState(() => _chiDaLuu = false)),
            const SizedBox(width: 10),
            _chip('Đã lưu (${_luu.length})', _chiDaLuu, () => setState(() => _chiDaLuu = true)),
          ],
        ),
        const SizedBox(height: 16),
        if (chiSo.isEmpty)
          _trong('Bạn chưa lưu mẹo nào.\nBấm trái tim ở mẹo bạn thích nhé!')
        else
          for (final i in chiSo)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _the(
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb, color: Color(0xFFFFB300)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(_dsMeo[i], style: const TextStyle(fontSize: 16, height: 1.4)),
                    ),
                    IconButton(
                      onPressed: () => _doi(i),
                      icon: Icon(
                        _luu.contains('$i') ? Icons.favorite : Icons.favorite_border,
                        color: Colors.pink.shade300,
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

// ===================== 5. NÂNG CẤP =====================
class NangCapScreen extends StatelessWidget {
  const NangCapScreen({super.key});

  Widget _dong(String chu, bool co) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(co ? Icons.check_circle : Icons.remove_circle_outline,
              size: 20, color: co ? const Color(0xFF2E7D32) : Colors.grey),
          const SizedBox(width: 10),
          Expanded(child: Text(chu, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _ManKhung(
      tieuDe: 'Nâng cấp',
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [kXanhDam, kXanhBien]),
            borderRadius: BorderRadius.circular(28),
          ),
          child: const Row(
            children: [
              LinhVatMay(size: 72),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Premium',
                        style: TextStyle(
                            color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Học không giới hạn cùng Mây',
                        style: TextStyle(color: Colors.white, fontSize: 15)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _the(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _tieuDeMuc('Gói Miễn phí (đang dùng)'),
              _dong('Bài học các chương cơ bản', true),
              _dong('Từ vựng và flashcard', true),
              _dong('Bộ đề luyện thi N5', true),
              _dong('Cấp độ N4 đến N1', false),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _the(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _tieuDeMuc('Gói Premium'),
              _dong('Tất cả quyền lợi gói Miễn phí', true),
              _dong('Cấp độ N4 đến N1 (khi ra mắt)', true),
              _dong('Nhiều bộ đề và bài học hơn', true),
              _dong('Không giới hạn lượt luyện tập', true),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 54,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kXanhBien,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
            ),
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Chưa mở thanh toán'),
                  content: const Text(
                      'Ứng dụng hiện chưa tích hợp thanh toán nên chưa thể đăng ký Premium. '
                          'Mọi tính năng hiện có đều đang dùng miễn phí.'),
                  actions: [
                    FilledButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Đã hiểu'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('Đăng ký Premium',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

// ===================== 6. CÀI ĐẶT =====================
class CaiDatScreen extends StatefulWidget {
  const CaiDatScreen({super.key});

  @override
  State<CaiDatScreen> createState() => _CaiDatScreenState();
}

class _CaiDatScreenState extends State<CaiDatScreen> {
  int _phut = 30;
  bool _nhac = true;

  @override
  void initState() {
    super.initState();
    _tai();
  }

  Future<void> _tai() async {
    final p = await KhoLuuTru.layLuaChon<int>('phut_hoc_moi_ngay');
    final n = await KhoLuuTru.layLuaChon<bool>('nhac_nho_bat');
    if (!mounted) return;
    setState(() {
      _phut = p ?? 30;
      _nhac = n ?? true;
    });
  }

  Future<void> _xoaDuLieu() async {
    final dongY = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xoá dữ liệu học?'),
        content: const Text(
            'Toàn bộ tiến độ, exp, chuỗi ngày, từ yêu thích, kết quả bộ đề và lựa chọn '
                'làm quen sẽ bị xoá. Tài khoản không bị xoá. Không thể hoàn tác.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xoá'),
          ),
        ],
      ),
    );
    if (dongY != true) return;

    await KhoLuuTru.xoaDuLieuHoc();
    tuYeuThich.clear();
    baiDaXong.value = <String>{};
    if (!mounted) return;
    setState(() {
      _phut = 30;
      _nhac = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã xoá dữ liệu học')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cacPhut = {10, 15, 20, 30, 45, 60, _phut}.toList()..sort();
    return _ManKhung(
      tieuDe: 'Cài đặt',
      children: [
        _the(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _tieuDeMuc('Ngôn ngữ'),
              ValueListenableBuilder<String>(
                valueListenable: maNgonNgu,
                builder: (context, ma, _) => Column(
                  children: [
                    for (final e in kMaNgonNgu.entries)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(e.key),
                        trailing: Icon(
                          ma == e.value ? Icons.check_circle : Icons.circle_outlined,
                          color: ma == e.value ? kXanhBien : Colors.grey,
                        ),
                        onTap: () => doiNgonNgu(e.value),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _the(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _tieuDeMuc('Mục tiêu học mỗi ngày'),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final p in cacPhut)
                    ChoiceChip(
                      label: Text('$p phút'),
                      selected: _phut == p,
                      onSelected: (_) {
                        setState(() => _phut = p);
                        KhoLuuTru.luuLuaChon('phut_hoc_moi_ngay', p);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _the(
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Nhắc nhở học bài',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            subtitle: const Text('Mới lưu lựa chọn, chưa gửi thông báo thật.'),
            value: _nhac,
            onChanged: (v) {
              setState(() => _nhac = v);
              KhoLuuTru.luuLuaChon('nhac_nho_bat', v);
            },
          ),
        ),
        const SizedBox(height: 14),
        _the(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _tieuDeMuc('Dữ liệu'),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                    side: BorderSide(color: Colors.red.shade300),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _xoaDuLieu,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Xoá toàn bộ dữ liệu học'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Text('Học Từ Vựng Tiếng Nhật • Kumoji',
              style: TextStyle(color: Colors.grey.shade600)),
        ),
      ],
    );
  }
}

// ===================== 7. CỘNG ĐỒNG (thử thách tuần) =====================
class CongDongScreen extends StatelessWidget {
  const CongDongScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _CoDuLieu(
      tieuDe: 'Cộng đồng',
      dung: (d) {
        final hn = DateTime.now();
        final dauTuan = DateTime(hn.year, hn.month, hn.day - (hn.weekday - 1));
        var ngayTuanNay = 0;
        var expTuan = 0;
        for (var i = 0; i < 7; i++) {
          final k = dinhDangNgay(DateTime(dauTuan.year, dauTuan.month, dauTuan.day + i));
          if (d.ngayHoc.contains(k)) ngayTuanNay++;
          expTuan += d.expNgay[k] ?? 0;
        }
        final deTuanNay = d.quiz.where((kq) => !kq.thoiGian.isBefore(dauTuan)).length;

        Widget thuThach(IconData icon, String ten, num hienTai, num muc) {
          final v = _ti(hienTai, muc);
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _the(
              child: Row(
                children: [
                  Icon(icon, color: v >= 1 ? const Color(0xFF2E7D32) : kXanhBien, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ten,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text('${hienTai > muc ? muc : hienTai}/$muc',
                            style: TextStyle(color: Colors.grey.shade700)),
                        const SizedBox(height: 8),
                        _thanhTienDo(v),
                      ],
                    ),
                  ),
                  if (v >= 1)
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(Icons.check_circle, color: Color(0xFF2E7D32)),
                    ),
                ],
              ),
            ),
          );
        }

        return [
          _the(
            child: Row(
              children: [
                const Icon(Icons.groups, color: kXanhBien, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Diễn đàn và trò chuyện cần máy chủ nên chưa có. '
                        'Trong lúc chờ, hãy cùng Mây hoàn thành thử thách tuần này!',
                    style: TextStyle(fontSize: 15, height: 1.4, color: Colors.grey.shade800),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _tieuDeMuc('Thử thách tuần này'),
          thuThach(Icons.calendar_today, 'Học đủ 3 ngày', ngayTuanNay, 3),
          thuThach(Icons.bolt, 'Đạt 30 exp', expTuan, 30),
          thuThach(Icons.quiz, 'Làm 1 bộ đề luyện thi', deTuanNay, 1),
          thuThach(Icons.favorite, 'Lưu 5 từ yêu thích', d.soTuYeuThich, 5),
          const SizedBox(height: 10),
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: kXanhBien,
                side: const BorderSide(color: kXanhBien, width: 2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
              ),
              onPressed: () async {
                await Clipboard.setData(const ClipboardData(
                    text: 'Mình đang học tiếng Nhật cùng Mây trong app Kumoji. Học cùng mình nhé!'));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã sao chép lời mời, dán để gửi bạn bè')),
                );
              },
              icon: const Icon(Icons.share),
              label: const Text('Mời bạn bè (sao chép lời mời)'),
            ),
          ),
        ];
      },
    );
  }
}

// ===================== 8. BẢNG XẾP HẠNG (kỷ lục của bạn) =====================
class XepHangScreen extends StatelessWidget {
  const XepHangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _CoDuLieu(
      tieuDe: 'Bảng xếp hạng',
      dung: (d) {
        final ngay = d.expNgay.entries.where((e) => e.value > 0).toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        final tot = <String, KetQuaQuiz>{};
        for (final kq in d.quiz) {
          final cu = tot[kq.boDe];
          if (cu == null || kq.phanTram > cu.phanTram) tot[kq.boDe] = kq;
        }
        final dsDe = tot.values.toList()
          ..sort((a, b) => b.phanTram.compareTo(a.phanTram));

        return [
          _the(
            child: Text(
              'Bảng xếp hạng với người chơi khác cần máy chủ nên chưa có. '
                  'Đây là kỷ lục của chính bạn, hãy phá kỷ lục nhé!',
              style: TextStyle(fontSize: 15, height: 1.4, color: Colors.grey.shade800),
            ),
          ),
          const SizedBox(height: 20),
          _the(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _tieuDeMuc('Ngày nhiều exp nhất'),
                if (ngay.isEmpty)
                  Text('Chưa có ngày nào có exp.',
                      style: TextStyle(color: Colors.grey.shade700))
                else
                  for (var i = 0; i < ngay.take(5).length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          _huyChuong(i),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(_ngayVN(ngay[i].key),
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600)),
                          ),
                          Text('${ngay[i].value} exp',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, color: kXanhBien)),
                        ],
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _the(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _tieuDeMuc('Điểm cao theo bộ đề'),
                if (dsDe.isEmpty)
                  Text('Chưa làm bộ đề nào.', style: TextStyle(color: Colors.grey.shade700))
                else
                  for (var i = 0; i < dsDe.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          _huyChuong(i),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(dsDe[i].boDe,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600)),
                          ),
                          Text('${dsDe[i].diem}/${dsDe[i].tong}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, color: kXanhBien)),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ];
      },
    );
  }
}