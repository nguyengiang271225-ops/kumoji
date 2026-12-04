import 'package:flutter/material.dart';
import '../main.dart';
import '../models/bai_hoc.dart';
import '../services/kho_luu_tru.dart';

// Màn hình luyện tập: chọn từ phù hợp với hình minh hoạ
class LessonScreen extends StatefulWidget {
  final BaiHoc bai;
  const LessonScreen({super.key, required this.bai});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  static const Color _xanhDung = Color(0xFF2E7D32);
  static const Color _nenDung = Color(0xFFE8F5E9);
  static const Color _doSai = Color(0xFFC62828);
  static const Color _nenSai = Color(0xFFFFEBEE);

  int _cauHienTai = 0;
  int? _chon;
  bool _daKiemTra = false;
  int _soDung = 0;
  bool _hoanThanh = false;

  CauLuyen get _cau => widget.bai.cau[_cauHienTai];
  int get _tong => widget.bai.cau.length;
  bool get _dungKhong => _chon == _cau.dung;

  void _kiemTra() {
    setState(() {
      _daKiemTra = true;
      if (_dungKhong) _soDung++;
    });
  }

  void _tiepTuc() {
    if (_cauHienTai + 1 >= _tong) {
      setState(() => _hoanThanh = true);
    } else {
      setState(() {
        _cauHienTai++;
        _chon = null;
        _daKiemTra = false;
      });
    }
  }

  void _lamLai() {
    setState(() {
      _cauHienTai = 0;
      _chon = null;
      _daKiemTra = false;
      _soDung = 0;
      _hoanThanh = false;
    });
  }

  // Bấm "Hoàn thành": đánh dấu bài xong, ghi nhận hôm nay đã học rồi quay lại.
  // Chỉ cộng exp ở lần hoàn thành đầu tiên, làm lại thì vẫn tính streak nhưng không cộng exp.
  Future<void> _hoanThanhBai() async {
    final laLanDau = !baiDaXong.value.contains(widget.bai.id);
    danhDauXong(widget.bai.id);
    await KhoLuuTru.ghiNhanHocHomNay(null, laLanDau);
    if (!mounted) return;
    Navigator.pop(context);
  }

  void _tamDung() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tạm dừng'),
        content: const Text('Bạn muốn tiếp tục hay thoát bài học? Tiến độ bài này sẽ không được lưu.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: const Text('Thoát'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tiếp tục'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: _hoanThanh ? _manKetQua() : _manLuyenTap(),
          ),
        ),
      ),
    );
  }

  // ---------------- Màn luyện tập ----------------
  Widget _manLuyenTap() {
    final tienDo = (_cauHienTai + (_daKiemTra ? 1 : 0)) / _tong;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: tienDo,
              minHeight: 12,
              backgroundColor: kXanhNhat,
              color: kXanhBien,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                customBorder: const CircleBorder(),
                onTap: _tamDung,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(color: kXanhNhat, shape: BoxShape.circle),
                  child: const Icon(Icons.pause, color: kXanhDam),
                ),
              ),
              Text(
                'Câu ${_cauHienTai + 1}/$_tong',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              children: [
                const Text(
                  'Chọn từ phù hợp với hình',
                  style: TextStyle(fontSize: 21, color: Color(0xFF455A64)),
                ),
                const SizedBox(height: 12),
                _tranhMinhHoa(),
                const SizedBox(height: 16),
                for (var i = 0; i < _cau.luaChon.length; i++) _theLuaChon(i),
              ],
            ),
          ),
        ),
        _thanhDuoi(),
      ],
    );
  }

  // Hình minh hoạ: Mây nói câu trong bong bóng
  Widget _tranhMinhHoa() {
    return SizedBox(
      height: 210,
      width: 260,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 190,
            height: 190,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF64B5F6), kXanhBien],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 28),
            child: LinhVatMay(size: 120),
          ),
          Align(
            alignment: const Alignment(0.95, -0.95),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: kXanhBien, width: 2.5),
                boxShadow: const [
                  BoxShadow(color: Color(0x1A000000), blurRadius: 8, offset: Offset(0, 3)),
                ],
              ),
              child: Text(
                _cau.loiNoi,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: kXanhDam,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _theLuaChon(int i) {
    final lc = _cau.luaChon[i];
    final dangChon = _chon == i;

    Color vien = Colors.transparent;
    Color nen = const Color(0xFFF1F7FD);
    if (_daKiemTra) {
      if (i == _cau.dung) {
        vien = _xanhDung;
        nen = _nenDung;
      } else if (dangChon) {
        vien = _doSai;
        nen = _nenSai;
      }
    } else if (dangChon) {
      vien = kXanhBien;
      nen = kXanhNhat;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: _daKiemTra ? null : () => setState(() => _chon = i),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          decoration: BoxDecoration(
            color: nen,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: vien, width: 2.5),
          ),
          child: Column(
            children: [
              Text(
                lc.jp,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF263238)),
              ),
              const SizedBox(height: 4),
              Text(
                lc.romaji,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Color(0xFF455A64)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Nút Kiểm tra, hoặc thanh kết quả sau khi kiểm tra
  Widget _thanhDuoi() {
    final kieuNut = ElevatedButton.styleFrom(
      backgroundColor: kXanhBien,
      foregroundColor: Colors.white,
      disabledBackgroundColor: const Color(0xFFE6EEF5),
      disabledForegroundColor: Colors.grey.shade400,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
    );

    if (!_daKiemTra) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton(
            style: kieuNut,
            onPressed: _chon == null ? null : _kiemTra,
            child: const Text('Kiểm tra', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
        ),
      );
    }

    final dung = _dungKhong;
    final dapAn = _cau.luaChon[_cau.dung];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      color: dung ? _nenDung : _nenSai,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(dung ? Icons.check_circle : Icons.cancel, color: dung ? _xanhDung : _doSai),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  dung ? 'Chính xác!' : 'Chưa đúng. Đáp án: ${dapAn.jp}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: dung ? _xanhDung : _doSai,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: kieuNut.copyWith(
                backgroundColor: WidgetStatePropertyAll(dung ? _xanhDung : _doSai),
              ),
              onPressed: _tiepTuc,
              child: Text(
                _cauHienTai + 1 >= _tong ? 'Xem kết quả' : 'Tiếp tục',
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Màn kết quả ----------------
  Widget _manKetQua() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 170,
            height: 170,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF64B5F6), kXanhBien],
              ),
            ),
            child: const Center(child: LinhVatMay(size: 110)),
          ),
          const SizedBox(height: 24),
          const Text(
            'Hoàn thành bài học!',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: kXanhDam),
          ),
          const SizedBox(height: 8),
          Text(
            widget.bai.tieuDe,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 20),
          Text(
            '$_soDung/$_tong câu đúng',
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: kXanhBien),
          ),
          const SizedBox(height: 36),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: kXanhBien,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
              ),
              onPressed: _hoanThanhBai,
              child: const Text('Hoàn thành', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _lamLai,
            child: const Text('Làm lại', style: TextStyle(fontSize: 17, color: kXanhBien)),
          ),
        ],
      ),
    );
  }
}