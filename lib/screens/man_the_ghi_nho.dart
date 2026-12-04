import 'package:flutter/material.dart';
import '../main.dart';
import '../models/tu_hoc.dart';
import '../services/kho_luu_tru.dart';
import '../services/phat_am.dart';

class FlashcardScreen extends StatefulWidget {
  final List<TuHoc> ds;

  /// true: chế độ ôn tập ngắt quãng. Lật thẻ xong thì chọn "Chưa nhớ" hoặc "Đã nhớ",
  /// kết quả được lưu để lên lịch ôn lần sau.
  final bool onTapNganQuang;

  const FlashcardScreen({super.key, required this.ds, this.onTapNganQuang = false});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  late List<TuHoc> _ds;
  int _i = 0;
  bool _lat = false;
  late final int _tongBanDau = widget.ds.length;

  @override
  void initState() {
    super.initState();
    _ds = List.of(widget.ds);
  }

  @override
  void dispose() {
    PhatAm.dung();
    super.dispose();
  }

  void _xaoTron() {
    setState(() {
      _ds.shuffle();
      _i = 0;
      _lat = false;
    });
  }

  void _chuyen(int buoc) {
    final moi = _i + buoc;
    if (moi < 0) return;
    if (moi >= _ds.length) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _i = moi;
      _lat = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = _ds[_i];
    final yeuThich = tuYeuThich.contains(t.kana);

    return Scaffold(
      backgroundColor: kNenTrang,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Thanh trên cùng
                  Row(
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
                            value: (_i + 1) / _ds.length,
                            minHeight: 12,
                            backgroundColor: kXanhNhat,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                kXanhBien),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text('${_i + 1}/${_ds.length}',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: kXanhDam)),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Xáo trộn',
                        onPressed: _xaoTron,
                        icon: const Icon(Icons.shuffle, color: kXanhBien),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Thẻ lật
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _lat = !_lat),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: _lat
                            ? _matSau(t, yeuThich)
                            : _matTruoc(t, yeuThich),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Nút điều hướng (chế độ ôn tập thì là nút đánh giá)
                  if (widget.onTapNganQuang)
                    _nutOnTap(t)
                  else
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 54,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: kXanhBien,
                                side: const BorderSide(color: kXanhBien, width: 2),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(27)),
                              ),
                              onPressed: _i == 0 ? null : () => _chuyen(-1),
                              child: const Text('Trước',
                                  style: TextStyle(
                                      fontSize: 18, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kXanhBien,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(27)),
                              ),
                              onPressed: () => _chuyen(1),
                              child: Text(
                                _i == _ds.length - 1 ? 'Hoàn thành' : 'Tiếp',
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Chế độ ôn tập ngắt quãng ----------

  Widget _nutOnTap(TuHoc t) {
    if (!_lat) {
      return SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: kXanhBien,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
          ),
          onPressed: () => setState(() => _lat = true),
          child: const Text('Xem đáp án',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 54,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red.shade600,
                side: BorderSide(color: Colors.red.shade400, width: 2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
              ),
              onPressed: () => _danhGia(t, false),
              child: const Text('Chưa nhớ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: SizedBox(
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
              ),
              onPressed: () => _danhGia(t, true),
              child: const Text('Đã nhớ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _danhGia(TuHoc t, bool nho) async {
    KhoLuuTru.ghiKetQuaOnTap(t.kana, nho);
    // Từ chưa nhớ được xếp lại xuống cuối để gặp lại trong buổi này.
    if (!nho) _ds.add(t);

    final moi = _i + 1;
    if (moi >= _ds.length) {
      await _hoanThanhOnTap();
      return;
    }
    setState(() {
      _i = moi;
      _lat = false;
    });
  }

  Future<void> _hoanThanhOnTap() async {
    await KhoLuuTru.ghiNhanHocHomNay(null, false); // tính là đã học hôm nay (chuỗi ngày và exp)
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hoàn thành!'),
        content: Text(
          'Bạn đã ôn xong $_tongBanDau từ hôm nay. '
              'Các từ chưa nhớ sẽ hiện lại sớm hơn, các từ đã nhớ sẽ hẹn ôn vào những ngày sau.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Xong'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.pop(context);
  }

  Widget _khungThe({required Key key, required Widget child, required Color nen}) {
    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: nen,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: kXanhNhat, width: 2),
        boxShadow: [
          BoxShadow(
            color: kXanhBien.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  // Hàng nút ở góc trên thẻ: nghe phát âm và yêu thích
  Widget _nutTim(TuHoc t, bool yeuThich) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        IconButton(
          tooltip: 'Nghe phát âm',
          onPressed: () => PhatAm.doc(t.kana),
          icon: const Icon(Icons.volume_up, color: kXanhBien, size: 34),
        ),
        IconButton(
          tooltip: 'Yêu thích',
          onPressed: () => setState(() => doiYeuThich(t)),
          icon: Icon(
            yeuThich ? Icons.favorite : Icons.favorite_border,
            color: Colors.pink.shade300,
            size: 34,
          ),
        ),
      ],
    );
  }

  // Mặt trước: chữ Nhật
  Widget _matTruoc(TuHoc t, bool yeuThich) {
    return _khungThe(
      key: const ValueKey('truoc'),
      nen: Colors.white,
      child: Column(
        children: [
          _nutTim(t, yeuThich),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              t.hienThi,
              style: const TextStyle(
                  fontSize: 80, fontWeight: FontWeight.bold, color: kXanhDam),
            ),
          ),
          const Spacer(),
          Text('Chạm để lật thẻ',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  // Mặt sau: nghĩa, cách đọc, ví dụ
  Widget _matSau(TuHoc t, bool yeuThich) {
    return _khungThe(
      key: const ValueKey('sau'),
      nen: kXanhNhat,
      child: Column(
        children: [
          _nutTim(t, yeuThich),
          const Spacer(),
          Text(
            t.nghia,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 34, fontWeight: FontWeight.bold, color: kXanhDam),
          ),
          const SizedBox(height: 10),
          Text(
            t.kanji.isNotEmpty ? '${t.kana}  •  ${t.romaji}' : t.romaji,
            style: TextStyle(fontSize: 20, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(t.viDu,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(t.viDuDich,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
                const SizedBox(height: 6),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: kXanhBien),
                  onPressed: () => PhatAm.doc(t.viDu),
                  icon: const Icon(Icons.volume_up, size: 20),
                  label: const Text('Nghe câu ví dụ'),
                ),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}