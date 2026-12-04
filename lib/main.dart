import 'package:flutter/material.dart';
import 'screens/man_ngon_ngu.dart';
import 'screens/tab_tai_khoan.dart';
import 'screens/tab_luyen_thi.dart';
import 'screens/tab_tu_vung.dart';
import 'models/bai_hoc.dart';
import 'models/tu_hoc.dart';
import 'services/kho_luu_tru.dart';
import 'widgets/the_nhac_hoc.dart';
import 'services/ngon_ngu.dart';
import 'screens/man_danh_sach_bai_hoc.dart';
import 'screens/tab_video.dart';
import 'screens/man_video_hoi_duong.dart';
import 'screens/man_bang_chu_cai.dart';


// Bảng màu xanh nước biển
const Color kXanhBien = Color(0xFF1E88E5);
const Color kXanhDam = Color(0xFF0D47A1);
const Color kXanhNhat = Color(0xFFE3F2FD);
const Color kNenTrang = Color(0xFFF4FAFF);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await taiYeuThich(); // nạp lại các từ yêu thích đã lưu trên máy
  await taiBaiDaXong(); // nạp lại các bài đã học xong
  await taiNgonNgu(); // nạp ngôn ngữ đã chọn
  final daXongOnboarding = await KhoLuuTru.daXongOnboarding();
  runApp(MyApp(daXongOnboarding: daXongOnboarding));
}

class MyApp extends StatelessWidget {
  // true: đã làm quen xong lần trước, mở app là vào thẳng trang chủ.
  final bool daXongOnboarding;

  const MyApp({super.key, this.daXongOnboarding = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Học Từ Vựng Tiếng Nhật',
      theme: ThemeData(
        colorSchemeSeed: kXanhBien,
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: daXongOnboarding ? const MainScreen() : const LanguageScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    HomeTab(),
    VocabularyTab(),
    QuizTab(),
    VideoTab(),
    AccountTab(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kNenTrang,
      // Cả 5 tab đều có phần đầu riêng nên không dùng AppBar
      body: _pages[_selectedIndex],
      bottomNavigationBar: ValueListenableBuilder<String>(
        valueListenable: maNgonNgu,
        builder: (context, _, __) => BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: kXanhBien,
          unselectedItemColor: Colors.grey,
          items: [
            BottomNavigationBarItem(icon: const Icon(Icons.home), label: t('nav_home')),
            BottomNavigationBarItem(icon: const Icon(Icons.book), label: t('nav_vocab')),
            BottomNavigationBarItem(icon: const Icon(Icons.quiz), label: t('nav_quiz')),
            BottomNavigationBarItem(icon: const Icon(Icons.play_circle_fill), label: t('nav_video')),
            BottomNavigationBarItem(icon: const Icon(Icons.person), label: t('nav_account')),
          ],
        ),
      ),
    );
  }
}

// ===================== LINH VẬT ĐÁM MÂY =====================
class LinhVatMay extends StatelessWidget {
  final double size;
  const LinhVatMay({super.key, this.size = 64});

  Widget _mat(double d) {
    return Container(
      width: d,
      height: d,
      decoration: const BoxDecoration(color: kXanhDam, shape: BoxShape.circle),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mat = size * 0.09;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.cloud,
            size: size,
            color: Colors.white,
            shadows: [
              Shadow(
                color: kXanhBien.withValues(alpha: 0.35),
                blurRadius: size * 0.12,
                offset: Offset(0, size * 0.04),
              ),
            ],
          ),
          Align(
            alignment: const Alignment(0, 0.1),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _mat(mat),
                    SizedBox(width: size * 0.2),
                    _mat(mat),
                  ],
                ),
                SizedBox(height: size * 0.05),
                // Miệng cười: cắt lấy nửa dưới của hình tròn có viền
                ClipRect(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    heightFactor: 0.5,
                    child: Container(
                      width: size * 0.14,
                      height: size * 0.14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: kXanhDam,
                          width: size * 0.03,
                        ),
                      ),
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
}

// ===================== TRANG CHỦ =====================
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  void _thongBao(BuildContext context, String noiDung) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(noiDung), duration: const Duration(seconds: 1)),
    );
  }

  // MỚI: mở thẳng clip Hỏi đường ở nhà ga
  void _moClipHoiDuong(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ClipHoiDuongScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            child: Column(
              children: [
                _thanhTren(),
                const SizedBox(height: 14),
                _banner(),
                const SizedBox(height: 12),
                const TheNhacHoc(),
                const SizedBox(height: 12),
                _nutClipHoiDuong(context), // MỚI
                const SizedBox(height: 12),
                _nutBangChuCai(context),
                const SizedBox(height: 24),

                _loTrinh(context),
              ],
            ),
          ),
        ),

        // Linh vật nổi góc dưới bên trái
        Positioned(
          left: 16,
          bottom: 16,
          child: GestureDetector(
            onTap: () => _thongBao(context, 'Mây: Cố lên, học mỗi ngày nhé!'),
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF64B5F6), kXanhBien],
                ),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: kXanhBien.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(child: LinhVatMay(size: 50)),
            ),
          ),
        ),
      ],
    );
  }

  // MỚI: nút xem clip Hỏi đường ở nhà ga
  Widget _nutClipHoiDuong(BuildContext context) {
    return GestureDetector(
      onTap: () => _moClipHoiDuong(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: kXanhNhat,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Row(
          children: [
            Icon(Icons.train, color: kXanhDam),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Xem clip: Hỏi đường ở nhà ga',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: kXanhDam,
                ),
              ),
            ),
            Icon(Icons.play_circle_fill, color: kXanhBien),
          ],
        ),
      ),
    );
  }

  // Nút mở bảng chữ cái Hiragana / Katakana
  Widget _nutBangChuCai(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const BangChuCaiScreen()),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: kXanhNhat,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Row(
          children: [
            Text('あ', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kXanhDam)),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Bảng chữ cái Hiragana và Katakana',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: kXanhDam,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: kXanhBien),
          ],
        ),
      ),
    );
  }

  // Thanh trên cùng: chủ đề, hoa, giọt nước, cài đặt
  Widget _thanhTren() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: kXanhNhat,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Tiếng Nhật cơ bản',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Icon(Icons.local_florist, color: Colors.lightBlue.shade300, size: 28),
        const SizedBox(width: 4),
        const Text('0', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(width: 10),
        const Icon(Icons.water_drop, color: kXanhBien, size: 28),
        const SizedBox(width: 4),
        const Text('0', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(width: 10),
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(color: kXanhNhat, shape: BoxShape.circle),
          child: Icon(Icons.tune, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  // Banner có linh vật
  Widget _banner() {
    return Container(
      height: 96,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kXanhBien, Color(0xFF64B5F6)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: const Row(
        children: [
          LinhVatMay(size: 68),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chào bạn, mình là Mây!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Học mỗi ngày để giữ chuỗi nhé',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Thẻ tiêu đề từng chương
  Widget _theChuong(String ten, String tienDo, Color nen, Color mau, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: nen,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ten,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tienDo,
                    style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(Icons.style, color: mau, size: 30),
            ),
          ],
        ),
      ),
    );
  }

  // Mở danh sách bài dạng bảng trượt từ dưới lên, nền trang chủ mờ phía sau
  void _moDanhSach(BuildContext context, Chuong chuong) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(),
      constraints: BoxConstraints(
        maxWidth: 640,
        maxHeight: MediaQuery.of(context).size.height * 0.86,
      ),
      builder: (sheetContext) => MediaQuery.removePadding(
        context: sheetContext,
        removeTop: true,
        child: LessonListScreen(chuong: chuong),
      ),
    );
  }

  // Lộ trình các chương và bài, cập nhật khi hoàn thành bài
  Widget _loTrinh(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: baiDaXong,
      builder: (context, daXong, _) {
        final dsWidget = <Widget>[];
        for (final chuong in kChuong) {
          final soXong = chuong.baiHoc.where((b) => daXong.contains(b.id)).length;
          dsWidget.add(_theChuong(
            chuong.ten,
            '$soXong/${chuong.baiHoc.length} bài học',
            chuong.mauNen,
            chuong.mauChinh,
                () => _moDanhSach(context, chuong),
          ));
          dsWidget.add(const SizedBox(height: 24));
          for (var i = 0; i < chuong.baiHoc.length; i++) {
            final bai = chuong.baiHoc[i];
            final x = i % 3 == 0 ? 0.0 : (i % 3 == 1 ? -0.6 : 0.6);
            dsWidget.add(_nutBai(context, chuong, bai, x, trangThaiBai(bai, daXong)));
            dsWidget.add(const SizedBox(height: 28));
          }
          dsWidget.add(const SizedBox(height: 4));
        }
        return Column(children: dsWidget);
      },
    );
  }

  // Nút bài học trên đường đi (x: -1 trái, 0 giữa, 1 phải)
  Widget _nutBai(BuildContext context, Chuong chuong, BaiHoc bai, double x, TrangThaiBai tt) {
    final dangMo = tt == TrangThaiBai.dangMo;
    final xong = tt == TrangThaiBai.daXong;
    return Align(
      alignment: Alignment(x, 0),
      child: GestureDetector(
        onTap: () => _moDanhSach(context, chuong),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: xong
                    ? Colors.white
                    : (dangMo ? kXanhBien : Colors.grey.shade200),
                border: xong
                    ? Border.all(color: kXanhBien, width: 6)
                    : (dangMo
                    ? Border.all(color: const Color(0xFF90CAF9), width: 6)
                    : null),
              ),
              child: Icon(
                xong ? Icons.check : Icons.menu_book,
                size: 36,
                color: xong
                    ? kXanhBien
                    : (dangMo ? Colors.white : Colors.grey.shade400),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 170,
              child: Text(
                bai.tieuDe,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: tt == TrangThaiBai.khoa ? Colors.grey.shade400 : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}