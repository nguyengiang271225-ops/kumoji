import 'package:flutter/material.dart';

import '../models/video_hoc.dart';
import 'man_chi_tiet_video.dart';
import 'man_video_chao_hoi.dart';
import 'man_video_chao_buoi_sang.dart';
import 'man_video_bua_sang.dart';
import 'man_video_tu_gioi_thieu.dart';
import 'man_video_dem_so.dart';
import 'man_video_hoi_duong.dart'; // MỚI: clip Hỏi đường ở nhà ga
import 'man_video_mua_do.dart'; // MỚI: clip Mua đồ ở cửa hàng

const _xanhDam = Color(0xFF0D47A1);
const _xanhBien = Color(0xFF1E88E5);
const _xanhNhat = Color(0xFFE3F2FD);
const _nen = Color(0xFFF4FAFF);
const _chuDam = Color(0xFF0D2B4A);

const Map<String, IconData> _bieuTuongTheLoai = {
  'Tất cả': Icons.auto_awesome,
  'Hoạt hình': Icons.animation,
  'Âm nhạc': Icons.music_note,
  'Đời sống': Icons.home_outlined,
  'Du lịch': Icons.flight,
};

/// Bỏ dấu tiếng Việt để tìm kiếm không cần gõ dấu (gõ "chao" vẫn ra "Chào").
String _boDau(String chuoi) {
  const nhom = {
    'a': 'àáạảãâầấậẩẫăằắặẳẵ',
    'e': 'èéẹẻẽêềếệểễ',
    'i': 'ìíịỉĩ',
    'o': 'òóọỏõôồốộổỗơờớợởỡ',
    'u': 'ùúụủũưừứựửữ',
    'y': 'ỳýỵỷỹ',
    'd': 'đ',
  };
  var ketQua = chuoi.toLowerCase();
  nhom.forEach((goc, cacDau) {
    for (final c in cacDau.split('')) {
      ketQua = ketQua.replaceAll(c, goc);
    }
  });
  return ketQua;
}

class VideoTab extends StatefulWidget {
  const VideoTab({super.key});

  @override
  State<VideoTab> createState() => _VideoTabState();
}

class _VideoTabState extends State<VideoTab> {
  final TextEditingController _oTimKiem = TextEditingController();
  String _theLoai = 'Tất cả';
  String _tuKhoa = '';

  @override
  void dispose() {
    _oTimKiem.dispose();
    super.dispose();
  }

  bool get _dangLoc => _theLoai != 'Tất cả' || _tuKhoa.trim().isNotEmpty;

  List<VideoHoc> get _daLoc {
    final tuKhoa = _boDau(_tuKhoa.trim());
    return danhSachVideoMau.where((v) {
      final dungTheLoai = _theLoai == 'Tất cả' || v.theLoai == _theLoai;
      final dungTuKhoa = tuKhoa.isEmpty || _boDau(v.tieuDe).contains(tuKhoa);
      return dungTheLoai && dungTuKhoa;
    }).toList();
  }

  void _moChiTiet(VideoHoc v) {
    // Video có hoạt hình riêng thì mở màn hình hoạt hình, còn lại mở chi tiết cũ
    final Widget manHinh;
    if (v.id == 'v7') {
      manHinh = const GreetingVideoScreen(); // Chào hỏi cùng Mây
    } else if (v.tieuDe == 'Chào buổi sáng nhé!') {
      manHinh = const MorningVideoScreen(); // Chào buổi sáng nhé!
    } else if (v.tieuDe == 'Bữa sáng của mình') {
      manHinh = const BreakfastVideoScreen(); // Bữa sáng của mình
    } else if (v.tieuDe == 'Tự giới thiệu ngắn') {
      manHinh = const IntroVideoScreen(); // Tự giới thiệu ngắn
    } else if (v.tieuDe == 'Bài hát đếm số') {
      manHinh = const CountingVideoScreen(); // Bài hát đếm số
    } else if (v.tieuDe == 'Hỏi đường ở nhà ga') {
      manHinh = const ClipHoiDuongScreen(); // MỚI: Hỏi đường ở nhà ga
    } else if (v.tieuDe == 'Mua đồ ở cửa hàng') {
      manHinh = const ClipMuaDoScreen(); // MỚI: Mua đồ ở cửa hàng
    } else {
      manHinh = VideoDetailScreen(video: v);
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => manHinh),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ketQua = _daLoc;

    return ColoredBox(
      color: _nen,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _tieuDe(),
                _hangTheLoai(),
                Expanded(
                  child: ketQua.isEmpty
                      ? _khongCoKetQua()
                      : (_dangLoc ? _danhSachKetQua(ketQua) : _trangChu()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tieuDe() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          const Text(
            'Video',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: _xanhDam),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: _xanhNhat,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: Colors.blueGrey.shade400),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _oTimKiem,
                      onChanged: (giaTri) => setState(() => _tuKhoa = giaTri),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Tìm theo tên video',
                        isCollapsed: true,
                      ),
                    ),
                  ),
                  if (_tuKhoa.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _oTimKiem.clear();
                        setState(() => _tuKhoa = '');
                      },
                      child: Icon(Icons.close, size: 20, color: Colors.blueGrey.shade400),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hangTheLoai() {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: cacTheLoaiVideo.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final ten = cacTheLoaiVideo[i];
          final chon = ten == _theLoai;
          return GestureDetector(
            onTap: () => setState(() => _theLoai = ten),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: chon ? _xanhBien : _xanhNhat,
                borderRadius: BorderRadius.circular(23),
              ),
              child: Row(
                children: [
                  Icon(
                    _bieuTuongTheLoai[ten] ?? Icons.label_outline,
                    size: 18,
                    color: chon ? Colors.white : _xanhDam,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    ten,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: chon ? Colors.white : _xanhDam,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Khi chưa lọc: thẻ đề xuất lớn + hai hàng cuộn ngang.
  Widget _trangChu() {
    final noiBat = danhSachVideoMau.firstWhere(
          (v) => v.id == 'v7',
      orElse: () => danhSachVideoMau.first,
    );
    final moi = danhSachVideoMau.where((v) => v.doKho == 'Dễ' && v.id != noiBat.id).toList();
    final thuThach = danhSachVideoMau.where((v) => v.doKho != 'Dễ').toList();

    return ListView(
      padding: const EdgeInsets.only(top: 14, bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _theNoiBat(noiBat),
        ),
        if (moi.isNotEmpty) ..._muc('Dành cho người mới', moi),
        if (thuThach.isNotEmpty) ..._muc('Thử thách hơn', thuThach),
      ],
    );
  }

  List<Widget> _muc(String tieuDe, List<VideoHoc> ds) {
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
        child: Text(
          tieuDe,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _xanhDam),
        ),
      ),
      SizedBox(
        height: 232,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: ds.length,
          separatorBuilder: (context, index) => const SizedBox(width: 14),
          itemBuilder: (context, i) => _theNho(ds[i]),
        ),
      ),
    ];
  }

  // Khi đang tìm hoặc chọn thể loại: danh sách dọc.
  Widget _danhSachKetQua(List<VideoHoc> ds) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: ds.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, i) => _theDoc(ds[i]),
    );
  }

  Widget _khongCoKetQua() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 56, color: Colors.blueGrey.shade200),
          const SizedBox(height: 12),
          Text(
            'Không tìm thấy video phù hợp',
            style: TextStyle(fontSize: 15, color: Colors.blueGrey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _theNoiBat(VideoHoc v) {
    return Container(
      height: 320,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [v.mauDau, v.mauCuoi],
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 44,
            left: 0,
            right: 0,
            child: Icon(v.bieuTuong, size: 130, color: Colors.white.withValues(alpha: 0.35)),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.45)],
                  stops: const [0.4, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                color: _xanhDam,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  bottomRight: Radius.circular(22),
                ),
              ),
              child: const Text(
                'ĐỀ XUẤT CHO BẠN',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.tieuDe,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _nhanDoKho(v.doKho),
                    const SizedBox(width: 14),
                    const Icon(Icons.schedule, size: 18, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(v.thoiLuong, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 14),
                    const Icon(Icons.visibility_outlined, size: 18, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(v.luotXemNganGon, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _xanhDam,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
                    ),
                    onPressed: () => _moChiTiet(v),
                    icon: const Icon(Icons.mic),
                    label: const Text(
                      'Bắt đầu lồng tiếng',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _theNho(VideoHoc v) {
    return GestureDetector(
      onTap: () => _moChiTiet(v),
      child: SizedBox(
        width: 230,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _anhBia(v, height: 130, banKinh: 22),
            const SizedBox(height: 10),
            Text(
              v.tieuDe,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _chuDam),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _nhanDoKho(v.doKho),
                const SizedBox(width: 12),
                Icon(Icons.visibility_outlined, size: 18, color: Colors.blueGrey.shade400),
                const SizedBox(width: 4),
                Text(
                  v.luotXemNganGon,
                  style: TextStyle(color: Colors.blueGrey.shade500, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _theDoc(VideoHoc v) {
    return GestureDetector(
      onTap: () => _moChiTiet(v),
      child: Row(
        children: [
          SizedBox(width: 130, child: _anhBia(v, height: 86, banKinh: 18)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.tieuDe,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _chuDam),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _nhanDoKho(v.doKho),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        v.theLoai,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.blueGrey.shade500, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Hình bìa tạm: nền chuyển màu, biểu tượng lớn, thời lượng ở góc.
  Widget _anhBia(VideoHoc v, {required double height, required double banKinh}) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [v.mauDau, v.mauCuoi],
        ),
        borderRadius: BorderRadius.circular(banKinh),
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(v.bieuTuong, size: height * 0.45, color: Colors.white.withValues(alpha: 0.9)),
          ),
          Positioned(
            right: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                v.thoiLuong,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _nhanDoKho(String doKho) {
    final de = doKho == 'Dễ';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: de ? const Color(0xFFD7F5E9) : const Color(0xFFFFF0D6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        doKho,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: de ? const Color(0xFF138A5E) : const Color(0xFFB36B00),
        ),
      ),
    );
  }
}