import 'package:flutter/material.dart';
import '../main.dart';
import '../models/bai_hoc.dart';
import 'man_chi_tiet_bai_hoc.dart';

// Danh sách bài của một chương (bảng trượt từ dưới lên). Chỉ liệt kê, không khoá.
class LessonListScreen extends StatelessWidget {
  final Chuong chuong;
  const LessonListScreen({super.key, required this.chuong});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, size: 30, color: kXanhDam),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          chuong.ten,
          style: const TextStyle(color: kXanhDam, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(2),
          child: Divider(height: 2, thickness: 2, color: kXanhNhat),
        ),
      ),
      body: ValueListenableBuilder<Set<String>>(
        valueListenable: baiDaXong,
        builder: (context, daXong, _) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                itemCount: chuong.baiHoc.length,
                separatorBuilder: (context, index) => const SizedBox(height: 22),
                itemBuilder: (context, i) {
                  final bai = chuong.baiHoc[i];
                  return _dongBai(context, bai, daXong.contains(bai.id));
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _dongBai(BuildContext context, BaiHoc bai, bool xong) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => LessonDetailScreen(bai: bai)),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: kXanhNhat),
              child: Icon(
                xong ? Icons.check_circle : Icons.menu_book,
                color: kXanhBien,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bai.tieuDe,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    bai.moTa,
                    style: TextStyle(fontSize: 16, height: 1.4, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}