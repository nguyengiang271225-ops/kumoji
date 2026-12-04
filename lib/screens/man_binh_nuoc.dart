import 'package:flutter/material.dart';
import 'man_muc_tieu.dart';
class PotionScreen extends StatelessWidget {
  const PotionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDCEEFB),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFB8DFF8), Color(0xFFEAF6FF)],
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Vài ngôi sao lấp lánh trang trí
                    const Positioned(top: 50, left: 40, child: Icon(Icons.auto_awesome, color: Colors.white, size: 18)),
                    const Positioned(top: 90, right: 50, child: Icon(Icons.auto_awesome, color: Colors.white, size: 14)),
                    const Positioned(bottom: 60, left: 60, child: Icon(Icons.auto_awesome, color: Colors.white, size: 16)),
                    const Positioned(bottom: 100, right: 40, child: Icon(Icons.auto_awesome, color: Colors.white, size: 12)),

                    // Bình nước
                    _binhNuoc(),
                  ],
                ),
              ),
            ),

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
                      'Có bình dự phòng, lỡ một\nngày cũng không sao!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Chỉ cần có đủ nước, Kumoji sẽ giúp bạn\ngiữ chuỗi ngày học khi vắng! Cùng tích lũy\ngiọt nước để đổi lấy bình dự phòng và\ncác vật phẩm hữu ích nhé.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 28),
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
                            MaterialPageRoute(builder: (context) => const GoalScreen()),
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

  // Vẽ bình thuỷ tinh có nước xanh bên trong bằng hình khối
  Widget _binhNuoc() {
    return SizedBox(
      width: 140,
      height: 180,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Thân bình - hình bo tròn đáy, viền xám
          Positioned(
            bottom: 0,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.5),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade400, width: 4),
              ),
            ),
          ),
          // Nước bên trong - nửa dưới hình tròn, màu xanh
          Positioned(
            bottom: 4,
            child: ClipOval(
              child: Container(
                width: 122,
                height: 122,
                alignment: Alignment.bottomCenter,
                child: Container(
                  height: 75,
                  decoration: const BoxDecoration(color: Color(0xFF4FC3F7)),
                ),
              ),
            ),
          ),
          // Cổ bình
          Positioned(
            bottom: 118,
            child: Container(
              width: 34,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.5),
                border: Border.all(color: Colors.grey.shade400, width: 4),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(6),
                ),
              ),
            ),
          ),
          // Nút chai màu cam
          Positioned(
            bottom: 142,
            child: Container(
              width: 26,
              height: 22,
              decoration: BoxDecoration(
                color: const Color(0xFFE59A3C),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          // Vệt sáng phản chiếu trên thân bình
          Positioned(
            bottom: 75,
            left: 38,
            child: Container(
              width: 14,
              height: 22,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}