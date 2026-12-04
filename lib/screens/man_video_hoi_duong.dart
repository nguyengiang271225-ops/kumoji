import 'dart:math' as math;

import 'package:flutter/material.dart';

// ---------- Bản thay thế tạm cho các file ngoài ----------

/// Không đọc giọng. Muốn có giọng thật thì nối với flutter_tts ở đây.
class KumojiVoice {
  static void doc(String text) {}
  static void dung() {}
}

/// Kumoji: đám mây có mặt cười.
class CloudMascot extends StatelessWidget {
  final double size;
  const CloudMascot({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.cloud, size: size, color: Colors.white),
          Padding(
            padding: EdgeInsets.only(top: size * 0.08),
            child: Text(
              '• ᴗ •',
              style: TextStyle(
                fontSize: size * 0.18,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0D47A1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Màn hình clip ----------

const _xanhDam = Color(0xFF0D47A1);
const _xanhBien = Color(0xFF1E88E5);
const _cam = Color(0xFFF29D38);
const _tongGiay = 32.0;

enum _NguoiNoi { dan, kumoji, nhanVien }

class _Doan {
  final double batDau;
  final double ketThuc;
  final _NguoiNoi nguoiNoi;
  final String chinh;
  final String romaji;
  final String nghia;

  const _Doan({
    required this.batDau,
    required this.ketThuc,
    required this.nguoiNoi,
    required this.chinh,
    this.romaji = '',
    this.nghia = '',
  });
}

const List<_Doan> _cacDoan = [
  _Doan(
    batDau: 0,
    ketThuc: 3,
    nguoiNoi: _NguoiNoi.dan,
    chinh: 'Kumoji đang đi tìm nhà ga...',
  ),
  _Doan(
    batDau: 3,
    ketThuc: 10,
    nguoiNoi: _NguoiNoi.kumoji,
    chinh: 'すみません、えきはどこですか',
    romaji: 'sumimasen, eki wa doko desu ka',
    nghia: 'Xin lỗi, nhà ga ở đâu ạ?',
  ),
  _Doan(
    batDau: 10,
    ketThuc: 18,
    nguoiNoi: _NguoiNoi.nhanVien,
    chinh: 'まっすぐいってください',
    romaji: 'massugu itte kudasai',
    nghia: 'Hãy đi thẳng nhé',
  ),
  _Doan(
    batDau: 18,
    ketThuc: 25,
    nguoiNoi: _NguoiNoi.kumoji,
    chinh: 'ありがとうございます',
    romaji: 'arigatou gozaimasu',
    nghia: 'Xin cảm ơn',
  ),
  _Doan(
    batDau: 25,
    ketThuc: 32,
    nguoiNoi: _NguoiNoi.dan,
    chinh: 'Giỏi lắm! Bạn thử nói theo nhé.',
  ),
];

class ClipHoiDuongScreen extends StatefulWidget {
  const ClipHoiDuongScreen({super.key});

  @override
  State<ClipHoiDuongScreen> createState() => _ClipHoiDuongScreenState();
}

class _ClipHoiDuongScreenState extends State<ClipHoiDuongScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _gio;
  int _doanHienTai = 0;

  @override
  void initState() {
    super.initState();
    _gio = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (_tongGiay * 1000).round()),
    )
      ..addListener(_khiThoiGianDoi)
      ..addStatusListener((trangThai) {
        if (trangThai == AnimationStatus.completed) {
          KumojiVoice.dung();
          if (mounted) setState(() {});
        }
      });
    _gio.forward();
  }

  @override
  void dispose() {
    KumojiVoice.dung();
    _gio.dispose();
    super.dispose();
  }

  int _doanTai(double giay) {
    for (var i = 0; i < _cacDoan.length; i++) {
      if (giay < _cacDoan[i].ketThuc) return i;
    }
    return _cacDoan.length - 1;
  }

  void _khiThoiGianDoi() {
    final moi = _doanTai(_gio.value * _tongGiay);
    if (moi == _doanHienTai) return;
    _doanHienTai = moi;
    _doc(_cacDoan[moi]);
  }

  void _doc(_Doan doan) {
    if (doan.nguoiNoi == _NguoiNoi.dan) {
      KumojiVoice.dung();
    } else {
      KumojiVoice.doc(doan.chinh);
    }
  }

  void _batTat() {
    if (_gio.isAnimating) {
      _gio.stop();
      KumojiVoice.dung();
    } else if (_gio.isCompleted) {
      _doanHienTai = -1;
      _gio.forward(from: 0);
    } else {
      _gio.forward();
      _doc(_cacDoan[_doanTai(_gio.value * _tongGiay)]);
    }
    setState(() {});
  }

  String _mmss(double giay) {
    final tong = giay.floor();
    final phut = (tong ~/ 60).toString().padLeft(2, '0');
    final s = (tong % 60).toString().padLeft(2, '0');
    return '$phut:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _gio,
        builder: (context, _) {
          final t = _gio.value * _tongGiay;
          final doan = _cacDoan[_doanTai(t)];

          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF4A9BEA), Color(0xFFD6ECFB)],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    children: [
                      _tieuDe(),
                      Expanded(child: _canh(t, doan)),
                      _theLoiThoai(t, doan),
                      _thanhDieuKhien(t),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _tieuDe() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 16, 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const Text(
            'Hỏi đường ở nhà ga',
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // ---------- Cảnh nhà ga ----------

  Widget _canh(double t, _Doan doan) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;
        final matDat = h * 0.2;
        final coMascot =
        math.max(90.0, math.min(150.0, math.min(w * 0.3, h * 0.5)));

        final nhun = -6 * math.sin(t * 2 * math.pi / 1.6);
        final kumojiNoi = doan.nguoiNoi == _NguoiNoi.kumoji;
        final nhanVienNoi = doan.nguoiNoi == _NguoiNoi.nhanVien;
        final tyLeNoi = kumojiNoi ? 1 + 0.05 * math.sin(t * 14).abs() : 1.0;
        final nghieng = nhanVienNoi ? 0.06 * math.sin(t * 2) : 0.0;
        final xTau = w * 1.1 - (t / _tongGiay) * (w * 1.9);
        final xMuiTen = nhanVienNoi ? 8 * math.sin(t * 6) : 0.0;

        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // Mây trôi
            Positioned(
              left: w - ((t * 14) % (w + 120)),
              top: h * 0.06,
              child: Icon(Icons.cloud,
                  size: 80, color: Colors.white.withOpacity(0.75)),
            ),
            Positioned(
              left: w - ((t * 9 + 160) % (w + 120)),
              top: h * 0.2,
              child: Icon(Icons.cloud,
                  size: 56, color: Colors.white.withOpacity(0.6)),
            ),

            // Toà nhà ga
            Positioned(
              left: w * 0.03,
              bottom: matDat,
              width: w * 0.34,
              height: h * 0.36,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F7FB),
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
                  border: Border.all(color: const Color(0xFFC9D6E4)),
                ),
                child: Column(
                  children: [
                    Container(
                      height: 14,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3B6FB6),
                        borderRadius:
                        BorderRadius.vertical(top: Radius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color: _xanhBien,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'えき',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (var i = 0; i < 2; i++)
                          Container(
                            width: w * 0.06,
                            height: h * 0.08,
                            decoration: BoxDecoration(
                              color: const Color(0xFF9CCBF2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: h * 0.04),
                  ],
                ),
              ),
            ),

            // Đường ray
            Positioned(
              left: 0,
              right: 0,
              bottom: matDat,
              height: 4,
              child: Container(color: const Color(0xFF78909C)),
            ),

            // Đoàn tàu chạy ngang phía sau
            Positioned(
              left: xTau,
              bottom: matDat + 4,
              width: w * 0.6,
              height: h * 0.17,
              child: _doanTau(),
            ),

            // Sân ga
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: matDat,
              child: Container(color: const Color(0xFFB7C7D8)),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: matDat - 6,
              height: 6,
              child: Container(color: const Color(0xFFF2C94C)),
            ),

            // Biển chỉ đường
            Positioned(
              right: w * 0.06,
              bottom: matDat - 4,
              child: Transform.translate(
                offset: Offset(xMuiTen, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: nhanVienNoi ? _cam : const Color(0xFF2E9E6B),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'まっすぐ',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.white),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward,
                              size: 18, color: Colors.white),
                        ],
                      ),
                    ),
                    Container(
                        width: 8,
                        height: h * 0.2,
                        color: const Color(0xFF607D8B)),
                  ],
                ),
              ),
            ),

            // Kumoji
            Positioned(
              left: w * 0.30,
              bottom: matDat - 8,
              child: Transform.translate(
                offset: Offset(0, nhun),
                child: Transform.rotate(
                  angle: nghieng,
                  child: Transform.scale(
                    scale: tyLeNoi,
                    child: CloudMascot(size: coMascot),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _doanTau() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFC9D6E4)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var i = 0; i < 5; i++)
                  Container(
                    width: 26,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8EC5F5),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 8,
            decoration: const BoxDecoration(
              color: _xanhBien,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Thẻ lời thoại gõ chữ ----------

  Widget _theLoiThoai(double t, _Doan doan) {
    final troi = t - doan.batDau;
    final thoiGianGo = math.min(3.0, (doan.ketThuc - doan.batDau) * 0.45);
    final tyLeGo = math.max(0.0, math.min(1.0, troi / thoiGianGo));
    final soChu = (tyLeGo * doan.chinh.length).floor();
    final hienChu = doan.chinh.substring(0, soChu);
    final doMo = math.max(0.0, math.min(1.0, (troi - thoiGianGo) / 0.4));

    final laTiengNhat = doan.nguoiNoi != _NguoiNoi.dan;
    final nhan = switch (doan.nguoiNoi) {
      _NguoiNoi.kumoji => 'Kumoji',
      _NguoiNoi.nhanVien => 'Nhân viên nhà ga',
      _NguoiNoi.dan => 'Lời dẫn',
    };
    final mauNhan = switch (doan.nguoiNoi) {
      _NguoiNoi.kumoji => _xanhBien,
      _NguoiNoi.nhanVien => _cam,
      _NguoiNoi.dan => Colors.blueGrey,
    };

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 130),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: mauNhan.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              nhan,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700, color: mauNhan),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            hienChu,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: laTiengNhat ? 24 : 18,
              fontWeight: laTiengNhat ? FontWeight.w800 : FontWeight.w600,
              color: _xanhDam,
            ),
          ),
          if (laTiengNhat)
            Opacity(
              opacity: doMo,
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  children: [
                    Text(
                      doan.romaji,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 13, color: Colors.blueGrey.shade400),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      doan.nghia,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _xanhBien,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------- Thanh điều khiển ----------

  Widget _thanhDieuKhien(double t) {
    final icon = _gio.isAnimating
        ? Icons.pause
        : (_gio.isCompleted ? Icons.replay : Icons.play_arrow);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: _batTat,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: _xanhDam),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _gio.value,
                minHeight: 8,
                backgroundColor: Colors.white.withOpacity(0.6),
                color: _xanhBien,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            '${_mmss(t)} / ${_mmss(_tongGiay)}',
            style:
            const TextStyle(fontWeight: FontWeight.w700, color: _xanhDam),
          ),
        ],
      ),
    );
  }
}