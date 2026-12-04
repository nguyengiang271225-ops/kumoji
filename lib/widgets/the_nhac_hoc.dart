import 'package:flutter/material.dart';

import '../services/kho_luu_tru.dart';
import '../services/nhac_hoc.dart';

/// Thẻ nhắc học trên Trang chủ: cảnh báo chuỗi ngày, số từ cần ôn.
class TheNhacHoc extends StatefulWidget {
  const TheNhacHoc({super.key});

  @override
  State<TheNhacHoc> createState() => _TheNhacHocState();
}

class _TheNhacHocState extends State<TheNhacHoc> {
  List<LoiNhac> _dsNhac = [];

  @override
  void initState() {
    super.initState();
    _tai();
  }

  Future<void> _tai() async {
    try {
      final ngayHoc = await KhoLuuTru.layNgayHoc();
      final onTap = await KhoLuuTru.layOnTap();
      final ds = taoLoiNhac(
        ngayHoc: ngayHoc,
        soTuCanOn: demTuCanOn(onTap, DateTime.now()),
        homNay: DateTime.now(),
      );
      if (!mounted) return;
      setState(() => _dsNhac = ds);
    } catch (_) {
      // Lỗi đọc dữ liệu thì không hiện thẻ, không làm hỏng Trang chủ.
    }
  }

  (IconData, Color) _kieu(MucNhac muc) => switch (muc) {
    MucNhac.canhBao => (Icons.local_fire_department, Colors.deepOrange),
    MucNhac.nhacNho => (Icons.notifications_active, const Color(0xFF1E88E5)),
    MucNhac.khenNgoi => (Icons.emoji_events, const Color(0xFF2E7D32)),
  };

  @override
  Widget build(BuildContext context) {
    if (_dsNhac.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBBDEFB)),
      ),
      child: Column(
        children: [
          for (final n in _dsNhac)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(_kieu(n.muc).$1, color: _kieu(n.muc).$2),
                  const SizedBox(width: 10),
                  Expanded(child: Text(n.noiDung, style: const TextStyle(fontSize: 15))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
