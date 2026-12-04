import 'package:flutter/material.dart';
import 'man_chu_de.dart';
import 'man_dang_nhap.dart';

import '../widgets/linh_vat_kumoji.dart';

class IntroFeatureScreen extends StatelessWidget {
  const IntroFeatureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header có nút back
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Vùng nền xanh nhạt + linh vật
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.blue.shade50, Colors.white],
                  ),
                ),
                alignment: Alignment.center,
                child: const CloudMascot(size: 150),
              ),
            ),

            // Tiêu đề + mô tả
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    const Text(
                      'Học từ vựng mỗi ngày',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Chinh phục kho từ vựng và Kanji tiếng Nhật\ncùng Kumoji một cách dễ dàng',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),

                    // Chấm tròn phân trang - chấm đầu đang sáng
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _chamTron(dangChon: true),
                        const SizedBox(width: 6),
                        _chamTron(dangChon: false),
                        const SizedBox(width: 6),
                        _chamTron(dangChon: false),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 2 nút hành động
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const TopicScreen()),
                        );
                      },
                      child: const Text('Tiếp tục', style: TextStyle(fontSize: 18)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black87,
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                        );
                      },
                      child: const Text('Đăng nhập tài khoản', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chamTron({required bool dangChon}) {
    return Container(
      width: dangChon ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: dangChon ? Colors.blue : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}