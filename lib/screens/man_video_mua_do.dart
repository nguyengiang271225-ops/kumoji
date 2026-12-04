import 'dart:math' as math;

import 'package:flutter/material.dart';

// Clip "Mua đồ ở cửa hàng" (29 giây). File độc lập, không cần kumoji_voice.dart hay linh_vat_kumoji.dart.
// Các lớp phụ đặt tên riêng (có dấu gạch dưới) nên không trùng với file nào khác trong project.

const _xanhDam = Color(0xFF0D47A1);
const _xanhBien = Color(0xFF1E88E5);
const _cam = Color(0xFFF29D38);
const _tongGiay = 29.0;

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
    chinh: 'Kumoji đang đi mua đồ ở cửa hàng...',
  ),
  _Doan(
    batDau: 3,
    ketThuc: 10,
    nguoiNoi: _NguoiNoi.kumoji,
    chinh: 'これはいくらですか',
    romaji: 'kore wa ikura desu ka',
    nghia: 'Cái này giá bao nhiêu ạ?',
  ),
  _Doan(
    batDau: 10,
    ketThuc: 17,
    nguoiNoi: _NguoiNoi.nhanVien,
    chinh: 'ひゃくごじゅうえんです',
    romaji: 'hyaku gojuu en desu',
    nghia: '150 yên ạ',
  ),
  _Doan(
    batDau: 17,
    ketThuc: 24,
    nguoiNoi: _NguoiNoi.kumoji,
    chinh: 'これをください',
    romaji: 'kore o kudasai',
    nghia: 'Cho tôi cái này',
  ),
  _Doan(
    batDau: 24,
    ketThuc: 29,
    nguoiNoi: _NguoiNoi.dan,
    chinh: 'Giỏi lắm! Bạn thử nói theo nhé.',
  ),
];

/// Không đọc giọng. Muốn có giọng thật thì nối với flutter_tts ở đây.
class _Giong {
  static void doc(String text) {}
  static void dung() {}
}

/// Kumoji: đám mây có mặt cười.
class _Kumoji extends StatelessWidget {
  final double size;
  const _Kumoji({required this.size});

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
                color: _xanhDam,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ClipMuaDoScreen extends StatefulWidget {
  const ClipMuaDoScreen({super.key});

  @override
  State<ClipMuaDoScreen> createState() => _ClipMuaDoScreenState();
}

class _ClipMuaDoScreenState extends State<ClipMuaDoScreen>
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
          _Giong.dung();
          if (mounted) setState(() {});
        }
      });
    _gio.forward();
  }

  @override
  void dispose() {
    _Giong.dung();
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
      _Giong.dung();
    } else {
      _Giong.doc(doan.chinh);
    }
  }

  void _batTat() {
    if (_gio.isAnimating) {
      _gio.stop();
      _Giong.dung();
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
            'Mua đồ ở cửa hàng',
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // ---------- Cảnh cửa hàng ----------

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
        final nhunNhanVien = nhanVienNoi ? -4 * math.sin(t * 8).abs() : 0.0;

        // Bảng giá hiện ra khi nhân viên báo giá (từ giây 10).
        final tyLeBangGia = math.max(0.0, math.min(1.0, (t - 10) / 0.6));
        // Túi hàng bay từ quầy về phía Kumoji (giây 19 đến 22).
        final bay = math.max(0.0, math.min(1.0, (t - 19) / 3));
        final hienTui = t >= 19;

        final cao = h * 0.14; // chiều cao quầy

        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // Mây trôi
            Positioned(
              left: w - ((t * 14) % (w + 120)),
              top: h * 0.05,
              child: Icon(Icons.cloud,
                  size: 80, color: Colors.white.withOpacity(0.75)),
            ),
            Positioned(
              left: w - ((t * 9 + 160) % (w + 120)),
              top: h * 0.18,
              child: Icon(Icons.cloud,
                  size: 56, color: Colors.white.withOpacity(0.6)),
            ),

            // Toà nhà cửa hàng
            Positioned(
              right: w * 0.03,
              bottom: matDat,
              width: w * 0.46,
              height: h * 0.58,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8EC),
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
                  border: Border.all(color: const Color(0xFFE5D3B3)),
                ),
                child: Column(
                  children: [
                    // Mái che sọc
                    SizedBox(
                      height: 22,
                      child: Row(
                        children: [
                          for (var i = 0; i < 8; i++)
                            Expanded(
                              child: Container(
                                color: i.isEven
                                    ? const Color(0xFFE5533D)
                                    : Colors.white,
                              ),
                            ),
                        ],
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
                        'みせ',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Kệ hàng
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFE3CC),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            for (var hang = 0; hang < 2; hang++)
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceEvenly,
                                children: [
                                  for (var i = 0; i < 4; i++)
                                    Container(
                                      width: w * 0.05,
                                      height: w * 0.05,
                                      decoration: BoxDecoration(
                                        color: const [
                                          Color(0xFFF29D38),
                                          Color(0xFF64B5F6),
                                          Color(0xFF81C784),
                                          Color(0xFFE57373),
                                        ][(i + hang) % 4],
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: cao + 8),
                  ],
                ),
              ),
            ),

            // Sân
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

            // Nhân viên cửa hàng, nhún nhẹ khi nói
            Positioned(
              right: w * 0.16,
              bottom: matDat - 4 + cao,
              child: Transform.translate(
                offset: Offset(0, nhunNhanVien),
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: nhanVienNoi ? _cam : const Color(0xFF2E9E6B),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: const Icon(Icons.person, color: Colors.white, size: 34),
                ),
              ),
            ),

            // Quầy tính tiền
            Positioned(
              right: w * 0.06,
              bottom: matDat - 4,
              width: w * 0.34,
              height: cao,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF8D6E63),
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(10)),
                ),
                alignment: Alignment.center,
                child: Opacity(
                  opacity: tyLeBangGia,
                  child: Transform.scale(
                    scale: 0.6 + 0.4 * tyLeBangGia,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        '¥150',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: _xanhDam),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Túi hàng bay về phía Kumoji
            if (hienTui)
              Positioned(
                left: w * 0.62 - (w * 0.62 - w * 0.34) * bay,
                bottom: matDat + cao - (cao * 0.2) * bay,
                child: Icon(
                  Icons.shopping_bag,
                  size: 40,
                  color: _cam,
                ),
              ),

            // Kumoji
            Positioned(
              left: w * 0.05,
              bottom: matDat - 8,
              child: Transform.translate(
                offset: Offset(0, nhun),
                child: Transform.scale(
                  scale: tyLeNoi,
                  child: _Kumoji(size: coMascot),
                ),
              ),
            ),
          ],
        );
      },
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
      _NguoiNoi.nhanVien => 'Nhân viên cửa hàng',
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