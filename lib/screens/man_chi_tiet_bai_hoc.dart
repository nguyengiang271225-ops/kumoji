import 'package:flutter/material.dart';
import '../models/bai_hoc.dart';
import 'man_luyen_tap.dart';

// Màu xanh nước biển (khớp với main.dart)
const Color _kXanhBien = Color(0xFF1E88E5);
const Color _kXanhDam = Color(0xFF0D47A1);
const Color _kXanhNhat = Color(0xFFE3F2FD);
const Color _kNenTrang = Color(0xFFF4FAFF);

/// Màn học nội dung một bài: xem các mẫu câu, rồi bấm "Bắt đầu luyện tập".
class LessonDetailScreen extends StatelessWidget {
  final BaiHoc bai;

  const LessonDetailScreen({super.key, required this.bai});

  void _batDauLuyenTap(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LessonScreen(bai: bai)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kNenTrang,
      appBar: AppBar(
        backgroundColor: _kXanhBien,
        foregroundColor: Colors.white,
        title: Text(bai.tieuDe),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  children: [
                    // Mô tả ngắn của bài
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _kXanhNhat,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        bai.moTa,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: _kXanhDam,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Mẫu câu trong bài',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    if (bai.cauTruc.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'Bài này chưa có mẫu câu. Bạn có thể vào luyện tập luôn.',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      )
                    else
                      for (final ct in bai.cauTruc) _theCauTruc(ct),
                  ],
                ),
              ),
              _nutDuoi(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _theCauTruc(CauTruc ct) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _kXanhNhat, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ct.jp,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _kXanhDam,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              ct.romaji,
              style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            Text(
              ct.vi,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _kXanhBien,
              ),
            ),
            if (ct.ghiChu.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline,
                      size: 18, color: Colors.orange.shade400),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      ct.ghiChu,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _nutDuoi(BuildContext context) {
    final coCauLuyen = bai.cau.isNotEmpty;
    return ValueListenableBuilder<Set<String>>(
      valueListenable: baiDaXong,
      builder: (context, daXong, _) {
        final xong = daXong.contains(bai.id);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _kXanhBien,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: coCauLuyen ? () => _batDauLuyenTap(context) : null,
              child: Text(
                xong ? 'Luyện tập lại' : 'Bắt đầu luyện tập',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
      },
    );
  }
}