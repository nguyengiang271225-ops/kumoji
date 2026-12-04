import 'dart:math';
import 'package:flutter/material.dart';
import 'man_binh_nuoc.dart';

class StreakIntroScreen extends StatefulWidget {
  const StreakIntroScreen({super.key});

  @override
  State<StreakIntroScreen> createState() => _StreakIntroScreenState();
}

class _StreakIntroScreenState extends State<StreakIntroScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _dieuKhien;
  final List<_CanhHoa> _cacCanhHoa = List.generate(8, (i) => _CanhHoa(random: Random(i)));

  @override
  void initState() {
    super.initState();
    _dieuKhien = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  }

  @override
  void dispose() {
    _dieuKhien.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDCEEFB),
      body: SafeArea(
        child: Column(
          children: [
            // Vùng trời có cây + cánh hoa rơi
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFB8DFF8), Colors.white],
                  ),
                ),
                child: Stack(
                  children: [
                    // Cánh hoa rơi - hoạt ảnh lặp lại
                    AnimatedBuilder(
                      animation: _dieuKhien,
                      builder: (context, child) {
                        return Stack(
                          children: _cacCanhHoa.map((hoa) => hoa.veTaiThoiDiem(_dieuKhien.value, context)).toList(),
                        );
                      },
                    ),
                    // Cây hoa anh đào - đặt giữa dưới
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 30),
                        child: _cayHoaAnhDao(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Tiêu đề + mô tả + nút
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Mỗi ngày học, một bông hoa nở',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Hoàn thành ít nhất 1 bài mỗi ngày để\ngiữ chuỗi hoa anh đào tươi tắn!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: Colors.grey),
                    ),
                    const SizedBox(height: 32),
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
                            MaterialPageRoute(builder: (context) => const PotionScreen()),
                          );
                        },
                        child: const Text('Tiếp tục', style: TextStyle(fontSize: 18)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Vẽ cây hoa anh đào bằng các hình khối đơn giản
  Widget _cayHoaAnhDao() {
    return SizedBox(
      width: 180,
      height: 200,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Bãi cỏ
          Positioned(
            bottom: 0,
            child: Container(
              width: 140,
              height: 20,
              decoration: BoxDecoration(color: Colors.blue.shade400, borderRadius: BorderRadius.circular(20)),
            ),
          ),
          // Thân cây
          Positioned(
            bottom: 15,
            child: Container(width: 12, height: 90, color: const Color(0xFF8D6E63)),
          ),
          // Cành cây chéo trái/phải
          Positioned(
            bottom: 70,
            left: 60,
            child: Transform.rotate(
              angle: -0.6,
              child: Container(width: 6, height: 50, color: const Color(0xFF8D6E63)),
            ),
          ),
          Positioned(
            bottom: 70,
            right: 60,
            child: Transform.rotate(
              angle: 0.6,
              child: Container(width: 6, height: 50, color: const Color(0xFF8D6E63)),
            ),
          ),
          // Tán hoa - nhiều cục tròn hồng chồng lên nhau
          Positioned(bottom: 95, child: _cucHoa(60, Colors.pink.shade200)),
          Positioned(bottom: 110, left: 35, child: _cucHoa(48, Colors.pink.shade100)),
          Positioned(bottom: 110, right: 35, child: _cucHoa(48, Colors.pink.shade100)),
          Positioned(bottom: 130, child: _cucHoa(40, Colors.pink.shade300)),
          // Nhuỵ hoa trắng ở giữa
          Positioned(
            bottom: 108,
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cucHoa(double duongKinh, Color mau) {
    return Container(
      width: duongKinh,
      height: duongKinh,
      decoration: BoxDecoration(color: mau, shape: BoxShape.circle),
    );
  }
}

// Class mô tả 1 cánh hoa rơi: vị trí ngang cố định, rơi từ trên xuống lặp lại
class _CanhHoa {
  final double viTriNgang; // 0.0 -> 1.0, phần trăm chiều rộng màn hình
  final double doTre; // độ trễ bắt đầu rơi, 0.0 -> 1.0
  final double kichThuoc;

  _CanhHoa({required Random random})
      : viTriNgang = random.nextDouble(),
        doTre = random.nextDouble(),
        kichThuoc = 8 + random.nextDouble() * 6;

  Widget veTaiThoiDiem(double tienDo, BuildContext context) {
    // Tính vị trí rơi theo thời gian, có độ trễ riêng cho từng cánh hoa
    final t = (tienDo + doTre) % 1.0;
    final rongManHinh = MediaQuery.of(context).size.width;

    return Positioned(
      left: viTriNgang * rongManHinh + sin(t * 6.28 * 2) * 10, // đung đưa nhẹ qua lại
      top: t * 260, // rơi từ trên xuống trong phạm vi 260px
      child: Opacity(
        opacity: 1 - (t * 0.3), // mờ dần nhẹ khi rơi
        child: Transform.rotate(
          angle: t * 6.28,
          child: Icon(Icons.circle, size: kichThuoc, color: Colors.pink.shade200),
        ),
      ),
    );
  }
}