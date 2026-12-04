import 'package:flutter/material.dart';

import '../models/video_hoc.dart';
import '../services/kho_luu_tru.dart';

const _xanhDam = Color(0xFF0D47A1);
const _xanhBien = Color(0xFF1E88E5);
const _xanhNhat = Color(0xFFE3F2FD);
const _nen = Color(0xFFF4FAFF);
const _dung = Color(0xFF1DB98A);
const _chuDam = Color(0xFF0D2B4A);

/// Chi tiết một video: đọc to từng câu theo mẫu rồi bấm đánh dấu đã luyện.
/// Luyện xong tất cả các câu thì ghi nhận hôm nay đã học (cho màn Streak).
class VideoDetailScreen extends StatefulWidget {
  final VideoHoc video;

  const VideoDetailScreen({super.key, required this.video});

  @override
  State<VideoDetailScreen> createState() => _VideoDetailScreenState();
}

class _VideoDetailScreenState extends State<VideoDetailScreen> {
  final Set<int> _daLuyen = {};
  bool _daGhiNhan = false;

  Future<void> _danhDau(int i) async {
    setState(() {
      if (!_daLuyen.add(i)) _daLuyen.remove(i);
    });

    final xongHet = _daLuyen.length == widget.video.loiThoai.length;
    if (xongHet && !_daGhiNhan) {
      _daGhiNhan = true;
      await KhoLuuTru.ghiNhanHocHomNay();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hoàn thành! Hôm nay bạn đã luyện xong một video.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.video;
    final tong = v.loiThoai.length;

    return Scaffold(
      backgroundColor: _nen,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              Container(
                height: 240,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [v.mauDau, v.mauCuoi],
                  ),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 8,
                        top: 8,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      Center(
                        child: Icon(v.bieuTuong, size: 96, color: Colors.white.withValues(alpha: 0.9)),
                      ),
                      Positioned(
                        right: 16,
                        bottom: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            v.thoiLuong,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  children: [
                    Text(
                      v.tieuDe,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: _xanhDam),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _nhan(v.theLoai),
                        _nhan(v.doKho),
                        _nhan('${v.luotXemNganGon} lượt xem'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _xanhNhat,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.mic, color: _xanhBien),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Đọc to từng câu theo mẫu, rồi bấm vào câu đó để đánh dấu đã luyện.',
                              style: TextStyle(color: _xanhDam),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Đã luyện ${_daLuyen.length}/$tong câu',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: _chuDam),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: _daLuyen.length / tong,
                        minHeight: 10,
                        backgroundColor: _xanhNhat,
                        color: _dung,
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (var i = 0; i < tong; i++) _theDong(i, v.loiThoai[i]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _nhan(String chu) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: _xanhNhat,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        chu,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _xanhDam),
      ),
    );
  }

  Widget _theDong(int i, DongThoai dong) {
    final xong = _daLuyen.contains(i);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => _danhDau(i),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: xong ? _dung.withValues(alpha: 0.10) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: xong ? _dung : const Color(0xFFD6E6F5), width: 2),
          ),
          child: Row(
            children: [
              Icon(
                xong ? Icons.check_circle : Icons.radio_button_unchecked,
                color: xong ? _dung : Colors.blueGrey.shade200,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dong.kana,
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: _chuDam),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dong.romaji,
                      style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade400),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dong.nghia,
                      style: const TextStyle(fontSize: 14, color: _xanhBien),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
