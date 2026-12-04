import 'package:flutter/material.dart';
import '../main.dart';
import '../models/cau_hoi.dart';
import '../services/kho_luu_tru.dart';

class QuizScreen extends StatefulWidget {
  final String tieuDe;
  final List<CauHoi> cauHoi;

  const QuizScreen({super.key, required this.tieuDe, required this.cauHoi});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<CauHoi> _ds;
  int _i = 0;
  int? _chon;
  int _diem = 0;
  bool _xong = false;

  @override
  void initState() {
    super.initState();
    _ds = List.of(widget.cauHoi);
  }

  void _chonDapAn(int k) {
    if (_chon != null) return;
    setState(() {
      _chon = k;
      if (k == _ds[_i].dapAnDung) _diem++;
    });
  }

  void _tiep() {
    final laCauCuoi = _i == _ds.length - 1;
    setState(() {
      if (laCauCuoi) {
        _xong = true;
      } else {
        _i++;
        _chon = null;
      }
    });

    // Làm xong bộ đề: ghi nhận hôm nay đã học và lưu điểm.
    if (laCauCuoi) _ghiNhanKetQua();
  }

  // Chỉ cộng exp khi làm lần đầu hoặc đạt điểm cao hơn lần cao nhất trước đó.
  Future<void> _ghiNhanKetQua() async {
    final diem = _diem;
    final tong = _ds.length;
    final truoc = await KhoLuuTru.layKetQuaQuiz();

    var caoCu = -1; // -1: chưa làm bộ đề này lần nào
    for (final kq in truoc) {
      if (kq.boDe == widget.tieuDe && kq.diem > caoCu) caoCu = kq.diem;
    }

    await KhoLuuTru.ghiNhanHocHomNay(null, diem > caoCu);
    await KhoLuuTru.luuKetQuaQuiz(KetQuaQuiz(
      boDe: widget.tieuDe,
      diem: diem,
      tong: tong,
      thoiGian: DateTime.now(),
    ));
  }

  void _lamLai() {
    setState(() {
      _ds.shuffle();
      _i = 0;
      _chon = null;
      _diem = 0;
      _xong = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kNenTrang,
      body: SafeArea(child: _xong ? _ketQua() : _lamBai()),
    );
  }

  // ---------- Màn hình làm bài ----------
  Widget _lamBai() {
    final cq = _ds[_i];
    final daChon = _chon != null;
    final dung = daChon && _chon == cq.dapAnDung;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                      color: kXanhNhat, shape: BoxShape.circle),
                  child: const Icon(Icons.close, color: kXanhDam),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (_i + (daChon ? 1 : 0)) / _ds.length,
                    minHeight: 12,
                    backgroundColor: kXanhNhat,
                    valueColor: const AlwaysStoppedAnimation<Color>(kXanhBien),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Text('${_i + 1}/${_ds.length}',
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: kXanhDam)),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.tieuDe,
                        style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: kXanhNhat),
                      ),
                      child: Text(
                        cq.noiDung,
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ...List.generate(cq.dapAn.length, (k) => _oDapAn(cq, k)),
                    if (daChon) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: dung ? Colors.green.shade50 : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const LinhVatMay(size: 52),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dung ? 'Chính xác!' : 'Chưa đúng rồi!',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: dung
                                          ? Colors.green.shade700
                                          : Colors.red.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(cq.giaiThich,
                                      style: const TextStyle(
                                          fontSize: 16, height: 1.4)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kXanhBien,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(27)),
                  ),
                  onPressed: daChon ? _tiep : null,
                  child: Text(
                    _i == _ds.length - 1 ? 'Xem kết quả' : 'Tiếp tục',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _oDapAn(CauHoi cq, int k) {
    Color nen = Colors.white;
    Color vien = kXanhNhat;
    IconData? icon;
    Color? mauIcon;

    if (_chon != null) {
      if (k == cq.dapAnDung) {
        nen = Colors.green.shade50;
        vien = Colors.green;
        icon = Icons.check_circle;
        mauIcon = Colors.green;
      } else if (k == _chon) {
        nen = Colors.red.shade50;
        vien = Colors.red;
        icon = Icons.cancel;
        mauIcon = Colors.red;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => _chonDapAn(k),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: nen,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: vien, width: 2),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: kXanhNhat,
                child: Text(
                  String.fromCharCode(65 + k),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: kXanhBien),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(cq.dapAn[k], style: const TextStyle(fontSize: 20)),
              ),
              if (icon != null) Icon(icon, color: mauIcon),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Màn hình kết quả ----------
  Widget _ketQua() {
    final phanTram = (_diem * 100 / _ds.length).round();
    String loiNhan;
    if (phanTram >= 80) {
      loiNhan = 'Tuyệt vời! Bạn nắm vững bài này rồi.';
    } else if (phanTram >= 50) {
      loiNhan = 'Khá tốt! Ôn thêm một chút là hoàn hảo.';
    } else {
      loiNhan = 'Đừng nản, cùng Mây luyện lại nhé!';
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AvatarKetQua(),
              const SizedBox(height: 24),
              const Text('Hoàn thành!',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Text('$_diem / ${_ds.length}',
                  style: const TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      color: kXanhBien)),
              Text('$phanTram% câu đúng',
                  style: TextStyle(fontSize: 18, color: Colors.grey.shade700)),
              const SizedBox(height: 16),
              Text(loiNhan,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kXanhBien,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(27)),
                  ),
                  onPressed: _lamLai,
                  child: const Text('Làm lại',
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Về trang luyện thi',
                    style: TextStyle(
                        fontSize: 16,
                        color: kXanhBien,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AvatarKetQua extends StatelessWidget {
  const AvatarKetQua({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF90CAF9), kXanhBien],
        ),
        border: Border.all(color: Colors.white, width: 5),
        boxShadow: [
          BoxShadow(
            color: kXanhBien.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Center(child: LinhVatMay(size: 100)),
    );
  }
}