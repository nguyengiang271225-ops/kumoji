import 'package:flutter/material.dart';
import '../main.dart';
import '../models/bai_hoc.dart';
import '../models/tai_khoan.dart';
import '../models/tu_hoc.dart';
import '../services/chuoi_ngay.dart';
import '../services/dich_vu_tai_khoan.dart';
import '../services/kho_luu_tru.dart';
import 'man_dang_nhap.dart';
import 'man_chuc_nang.dart';
import 'man_tu_ca_nhan.dart';

class _ChucNang {
  final IconData icon;
  final String ten;
  const _ChucNang(this.icon, this.ten);
}

class _DanhHieu {
  final String ten;
  final String moTa;
  final IconData icon;
  final Color mau;
  final double tienDo;
  const _DanhHieu(this.ten, this.moTa, this.icon, this.mau, this.tienDo);
}

class AccountTab extends StatefulWidget {
  const AccountTab({super.key});

  @override
  State<AccountTab> createState() => _AccountTabState();
}

class _AccountTabState extends State<AccountTab> {
  // Exp theo từng ngày ('yyyy-MM-dd' -> số exp), đọc từ bộ nhớ máy.
  Map<String, int> _expTheoNgay = {};
  int _chuoi = 0; // số ngày học liên tiếp
  double _tiLeQuizCao = 0; // tỉ lệ đúng cao nhất ở một bộ đề (0.0 đến 1.0)

  int get _tongExp => _expTheoNgay.values.fold(0, (a, b) => a + b);

  @override
  void initState() {
    super.initState();
    _taiExp();
  }

  Future<void> _taiExp() async {
    final exp = await KhoLuuTru.layExpTheoNgay();
    final ngayHoc = await KhoLuuTru.layNgayHoc();
    final ketQua = await KhoLuuTru.layKetQuaQuiz();
    var tiLe = 0.0;
    for (final kq in ketQua) {
      if (kq.phanTram / 100 > tiLe) tiLe = kq.phanTram / 100;
    }
    if (!mounted) return;
    setState(() {
      _expTheoNgay = exp;
      _chuoi = tinhChuoiNgay(ngayHoc, DateTime.now());
      _tiLeQuizCao = tiLe;
    });
  }

  static const List<_ChucNang> _hang1 = [
    _ChucNang(Icons.trending_up, 'Tiến độ học'),
    _ChucNang(Icons.emoji_events, 'Danh hiệu'),
    _ChucNang(Icons.menu_book, 'Sổ tay'),
    _ChucNang(Icons.lightbulb, 'Mẹo học'),
  ];

  static const List<_ChucNang> _hang2 = [
    _ChucNang(Icons.rocket_launch, 'Nâng cấp'),
    _ChucNang(Icons.settings, 'Cài đặt'),
    _ChucNang(Icons.edit_note, 'Từ của tôi'),
    _ChucNang(Icons.leaderboard, 'Bảng xếp hạng'),
  ];

  // Danh hiệu: tiến độ tính từ việc học thật của bạn.
  List<_DanhHieu> _dsDanhHieu() {
    // Tiến độ chương: tỉ lệ bài đã xong của chương làm tốt nhất (đủ chương thì là 1.0).
    var tienDoChuong = 0.0;
    for (final c in kChuong) {
      final xong = c.baiHoc.where((b) => baiDaXong.value.contains(b.id)).length;
      final tiLe = c.baiHoc.isEmpty ? 0.0 : xong / c.baiHoc.length;
      if (tiLe > tienDoChuong) tienDoChuong = tiLe;
    }
    return [
      _DanhHieu('Mây chăm chỉ', 'Học liên tiếp 7 ngày', Icons.calendar_month,
          const Color(0xFF4DB6AC), (_chuoi / 7).clamp(0.0, 1.0).toDouble()),
      _DanhHieu('Mây con', 'Hoàn thành 1 trong 2 chương cơ bản', Icons.cloud,
          const Color(0xFF64B5F6), tienDoChuong),
      _DanhHieu('Giọt sương bạc', 'Đạt điểm tuyệt đối ở một bộ đề luyện thi',
          Icons.military_tech, const Color(0xFF7986CB), _tiLeQuizCao),
      _DanhHieu('Người sưu tầm', 'Lưu 5 từ vào mục yêu thích', Icons.favorite,
          const Color(0xFF4DD0E1), (tuYeuThich.length / 5).clamp(0.0, 1.0).toDouble()),
      _DanhHieu('Vua điểm danh', 'Học liên tiếp 14 ngày', Icons.verified,
          const Color(0xFF1E88E5), (_chuoi / 14).clamp(0.0, 1.0).toDouble()),
    ];
  }

  // Số exp cần có để đạt từng cấp bậc (cùng thứ tự với _capBac).
  static const List<int> _nguongCapBac = [0, 100, 300, 600, 1000, 1500];

  static const List<String> _capBac = [
    'Tân binh',
    'Binh nhất',
    'Thượng sĩ',
    'Đại uý',
    'Đại tá',
    'Đại tướng',
  ];

  // Mở màn hình chức năng theo tên. Quay về thì tải lại exp, danh hiệu.
  void _moChucNang(BuildContext context, String ten) {
    final Widget? man = switch (ten) {
      'Tiến độ học' => const TienDoHocScreen(),
      'Danh hiệu' => const DanhHieuScreen(),
      'Sổ tay' => const SoTayScreen(),
      'Mẹo học' => const MeoHocScreen(),
      'Nâng cấp' => const NangCapScreen(),
      'Cài đặt' => const CaiDatScreen(),
      'Từ của tôi' => const TuCaNhanScreen(),
      'Bảng xếp hạng' => const XepHangScreen(),
      _ => null,
    };
    if (man == null) {
      _thongBao(context, ten);
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => man))
        .then((_) => _taiExp());
  }

  void _thongBao(BuildContext context, [String nd = 'Tính năng sắp ra mắt']) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(nd), duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TheTaiKhoan(tongExp: _tongExp),
            const SizedBox(height: 28),
            _hangChucNang(context, _hang1),
            const SizedBox(height: 20),
            _hangChucNang(context, _hang2),
            const SizedBox(height: 24),
            _bannerNangCap(context),
            const SizedBox(height: 20),
            _tienTrinhTuan(),
            const SizedBox(height: 20),
            _theCapBac(),
            const SizedBox(height: 20),
            _theDanhHieu(context),
            const SizedBox(height: 20),
            _theSoTay(context),
            const SizedBox(height: 28),
            const Text(
              'Mẹo học tiếng Nhật',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            const _TheMeo(
              'Học trợ từ は và が bằng câu ví dụ ngắn, đừng cố học thuộc quy tắc khô khan.',
            ),
            const SizedBox(height: 14),
            const _TheMeo(
              'Luyện viết Hiragana 10 phút mỗi ngày sẽ nhớ lâu hơn học dồn một buổi.',
            ),
            _lienKet(context, 'Xem danh sách mẹo học tiếng Nhật', 'Mẹo học'),
          ],
        ),
      ),
    );
  }

  // ---------- Thành phần dùng chung ----------
  Widget _the({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(22),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: kXanhNhat),
      ),
      child: child,
    );
  }

  Widget _lienKet(BuildContext context, String chu, String tenChucNang) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () => _moChucNang(context, tenChucNang),
        child: Text(
          chu,
          style: const TextStyle(
            color: kXanhBien,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.underline,
            decorationColor: kXanhBien,
          ),
        ),
      ),
    );
  }

  // ---------- Lưới chức năng ----------
  Widget _hangChucNang(BuildContext context, List<_ChucNang> ds) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
      ds.map((e) => Expanded(child: _oChucNang(context, e))).toList(),
    );
  }

  Widget _oChucNang(BuildContext context, _ChucNang e) {
    return GestureDetector(
      onTap: () => _moChucNang(context, e.ten),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: kXanhNhat,
              shape: BoxShape.circle,
            ),
            child: Icon(e.icon, color: kXanhBien, size: 38),
          ),
          const SizedBox(height: 10),
          Text(
            e.ten,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
          ),
        ],
      ),
    );
  }

  // ---------- Banner nâng cấp ----------
  Widget _bannerNangCap(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [kXanhDam, kXanhBien]),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          const LinhVatMay(size: 72),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nâng cấp Premium',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('Mở khóa toàn bộ bài học và luyện thi',
                    style: TextStyle(color: Colors.white, fontSize: 15)),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: kXanhBien,
              padding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
            ),
            onPressed: () => _moChucNang(context, 'Nâng cấp'),
            child: const Text('Xem',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ---------- Tiến trình luyện tập tuần ----------
  Widget _tienTrinhTuan() {
    final hn = DateTime.now();
    const thu = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

    // Exp của 7 ngày trong tuần này (thứ 2 đến chủ nhật).
    final dauTuan = DateTime(hn.year, hn.month, hn.day - (hn.weekday - 1));
    final expTuan = List.generate(7, (i) {
      final ngay = DateTime(dauTuan.year, dauTuan.month, dauTuan.day + i);
      return _expTheoNgay[dinhDangNgay(ngay)] ?? 0;
    });
    final expHomNay = _expTheoNgay[dinhDangNgay(hn)] ?? 0;
    final maxExp = expTuan.reduce((a, b) => a > b ? a : b);
    final tran = maxExp < 30 ? 30 : maxExp; // cột cao nhất ứng với "tran" exp
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kXanhBien, Color(0xFF42A5F5)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tiến trình luyện tập tuần',
            style: TextStyle(
                color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hôm nay, ${hn.day}/${hn.month}',
                        style: const TextStyle(color: Colors.white, fontSize: 18)),
                    const SizedBox(height: 8),
                    Text('$expHomNay exp',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (i) {
                    final laHomNay = hn.weekday - 1 == i;
                    return Column(
                      children: [
                        Container(
                          width: 16,
                          height: 100,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Container(
                            width: 16,
                            height: expTuan[i] == 0 ? 6 : 100 * expTuan[i] / tran,
                            decoration: BoxDecoration(
                              color: Colors.white
                                  .withValues(alpha: laHomNay ? 1.0 : 0.8),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          thu[i],
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight:
                            laHomNay ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- Cấp bậc ----------
  Widget _theCapBac() {
    var capHienTai = 0;
    for (var i = 0; i < _nguongCapBac.length; i++) {
      if (_tongExp >= _nguongCapBac[i]) capHienTai = i;
    }
    final conLai = capHienTai < _capBac.length - 1
        ? _nguongCapBac[capHienTai + 1] - _tongExp
        : 0;

    return _the(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cấp bậc',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            conLai > 0
                ? 'Còn $conLai exp để lên ${_capBac[capHienTai + 1]}'
                : 'Bạn đã đạt cấp bậc cao nhất!',
            style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(_capBac.length, (i) {
              final daDat = i <= capHienTai;
              final hienTai = i == capHienTai;
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: daDat ? kXanhBien : Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: daDat
                          ? const Icon(Icons.check, color: Colors.white, size: 22)
                          : null,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _capBac[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: daDat ? kXanhBien : Colors.grey.shade500,
                        fontWeight: hienTai ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ---------- Danh hiệu sắp đạt được ----------
  Widget _theDanhHieu(BuildContext context) {
    return _the(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Danh hiệu sắp đạt được',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          ..._dsDanhHieu().map(
                (d) => Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: d.mau,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Icon(d.icon, color: Colors.white, size: 42),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.ten,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(d.moTa,
                            style: TextStyle(
                                fontSize: 16, color: Colors.grey.shade700)),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: d.tienDo,
                            minHeight: 8,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                d.tienDo >= 1 ? const Color(0xFF2E7D32) : kXanhBien),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _lienKet(context, 'Xem danh sách danh hiệu', 'Danh hiệu'),
        ],
      ),
    );
  }

  // ---------- Sổ tay ----------
  Widget _theSoTay(BuildContext context) {
    return _the(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Sổ tay',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 26),
            decoration: BoxDecoration(
              color: kXanhNhat,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Text('Chào hỏi cơ bản',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ),
          _lienKet(context, 'Xem danh sách notebook', 'Sổ tay'),
        ],
      ),
    );
  }
}

// ===================== THẺ TÀI KHOẢN =====================
// Chưa đăng nhập: hiện "Đăng nhập | Đăng ký". Đã đăng nhập: hiện tên, email và nút đăng xuất.
class _TheTaiKhoan extends StatefulWidget {
  final int tongExp;

  const _TheTaiKhoan({required this.tongExp});

  @override
  State<_TheTaiKhoan> createState() => _TheTaiKhoanState();
}

class _TheTaiKhoanState extends State<_TheTaiKhoan> {
  TaiKhoan? _taiKhoan;
  bool _daTai = false;

  @override
  void initState() {
    super.initState();
    _tai();
  }

  Future<void> _tai() async {
    final tk = await AuthService.layTaiKhoanHienTai();
    if (!mounted) return;
    setState(() {
      _taiKhoan = tk;
      _daTai = true;
    });
  }

  Future<void> _moDangNhap({required bool dangKy}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(dangKy: dangKy, tuTaiKhoan: true),
      ),
    );
    if (!mounted) return;
    _tai();
  }

  Future<void> _dangXuat() async {
    final dongY = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có muốn đăng xuất khỏi tài khoản này không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (dongY != true) return;

    await AuthService.dangXuat();
    if (!mounted) return;
    setState(() => _taiKhoan = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã đăng xuất'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  String _tenHienThi(TaiKhoan tk) =>
      tk.hoTen.isNotEmpty ? tk.hoTen : tk.email.split('@').first;

  @override
  Widget build(BuildContext context) {
    const kieuChu = TextStyle(
      color: Colors.white,
      fontSize: 24,
      fontWeight: FontWeight.bold,
    );
    final tk = _taiKhoan;

    Widget phanTren;
    if (!_daTai) {
      phanTren = const SizedBox(height: 40);
    } else if (tk == null) {
      phanTren = Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _moDangNhap(dangKy: false),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Text('Đăng nhập', style: kieuChu),
            ),
          ),
          Container(
            width: 2,
            height: 24,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: Colors.white70,
          ),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _moDangNhap(dangKy: true),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Text('Đăng ký', style: kieuChu),
            ),
          ),
        ],
      );
    } else {
      phanTren = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _tenHienThi(tk),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: kieuChu,
          ),
          const SizedBox(height: 2),
          Text(
            tk.email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 4),
            ),
            onPressed: _dangXuat,
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Đăng xuất',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kXanhBien, Color(0xFF64B5F6)],
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        children: [
          const AvatarMay(size: 104),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                phanTren,
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Điểm luyện tập: ',
                        style: TextStyle(color: Colors.white, fontSize: 17)),
                    Text('${widget.tongExp}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold)),
                    const Text(' exp',
                        style: TextStyle(color: Colors.white, fontSize: 15)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ===================== AVATAR ĐÁM MÂY =====================
class AvatarMay extends StatelessWidget {
  final double size;
  final Color mau;

  const AvatarMay({
    super.key,
    required this.size,
    this.mau = const Color(0xFF64B5F6),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(mau, Colors.white, 0.4)!, mau],
        ),
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Center(child: LinhVatMay(size: size * 0.68)),
    );
  }
}

// ===================== THẺ MẸO HỌC =====================
class _TheMeo extends StatefulWidget {
  final String noiDung;
  const _TheMeo(this.noiDung);

  @override
  State<_TheMeo> createState() => _TheMeoState();
}

class _TheMeoState extends State<_TheMeo> {
  bool _yeuThich = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kXanhNhat),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              widget.noiDung,
              style: const TextStyle(fontSize: 18, height: 1.4),
            ),
          ),
          const SizedBox(width: 14),
          GestureDetector(
            onTap: () => setState(() => _yeuThich = !_yeuThich),
            child: Icon(
              _yeuThich ? Icons.favorite : Icons.favorite_border,
              color: Colors.pink.shade300,
              size: 38,
            ),
          ),
        ],
      ),
    );
  }
}