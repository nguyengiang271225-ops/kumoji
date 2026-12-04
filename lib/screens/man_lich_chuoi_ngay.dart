import 'package:flutter/material.dart';
import '../main.dart';
import '../services/chuoi_ngay.dart';
import '../services/kho_luu_tru.dart';

class StreakScreen extends StatefulWidget {
  final bool tuOnboarding;

  const StreakScreen({super.key, this.tuOnboarding = false});

  @override
  State<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends State<StreakScreen> {
  late DateTime _thangDangXem;

  // Các ngày đã học, dạng 'yyyy-MM-dd', đọc từ bộ nhớ máy.
  Set<String> _ngayHoc = {};

  // Số liệu tính từ ngày đã học (không còn là số 0 cố định).
  int get _soNgayChuoi => tinhChuoiNgay(_ngayHoc, DateTime.now());
  int get _soNgayHocThang => soNgayHocTrongThang(_ngayHoc, _thangDangXem);
  final int _soNgayDuocCuu = 0; // chưa có tính năng cứu chuỗi

  final List<String> _tenThu = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  @override
  void initState() {
    super.initState();
    final homNay = DateTime.now();
    _thangDangXem = DateTime(homNay.year, homNay.month);
    _taiDuLieu();
  }

  Future<void> _taiDuLieu() async {
    final ds = await KhoLuuTru.layNgayHoc();
    if (!mounted) return;
    setState(() => _ngayHoc = ds);
  }

  void _doiThang(int buoc) {
    setState(() {
      _thangDangXem = DateTime(_thangDangXem.year, _thangDangXem.month + buoc);
    });
  }

  // Từ onboarding: vào màn hình chính và xóa hết các màn trước.
  // Mở từ nơi khác: chỉ quay lại như bình thường.
  void _thoat() {
    if (widget.tuOnboarding) {
      KhoLuuTru.danhDauXongOnboarding(); // lần sau mở app vào thẳng trang chủ
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
            (route) => false,
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final homNay = DateTime.now();
    final soNgayTrongThang = DateTime(_thangDangXem.year, _thangDangXem.month + 1, 0).day;
    final soOTrong = DateTime(_thangDangXem.year, _thangDangXem.month, 1).weekday - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FAFF),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Phần đầu: nền trời gradient + mây + số chuỗi ngày + cây
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF9CD3F5), Color(0xFFF4FAFF)],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    Positioned(top: 60, left: -20, child: _may(110)),
                    Positioned(top: 30, right: -30, child: _may(130)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              _nutTron(Icons.arrow_back_ios_new, _thoat),
                              const Expanded(
                                child: Text(
                                  'Streak',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                                ),
                              ),
                              _nutTron(Icons.ios_share, () {}),
                            ],
                          ),
                          const SizedBox(height: 40),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      '$_soNgayChuoi',
                                      style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold),
                                    ),
                                    const Text(
                                      'Chuỗi ngày',
                                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Icon(
                                  Icons.park,
                                  size: 110,
                                  color: _soNgayChuoi > 0 ? Colors.orange.shade400 : Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // Hai thẻ thống kê
                  Row(
                    children: [
                      Expanded(
                        child: _theNoi(
                          child: _noiDungThongKe(
                            Icons.filter_vintage,
                            Colors.orange.shade300,
                            '$_soNgayHocThang',
                            'Ngày học trong tháng',
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _theNoi(
                          child: _noiDungThongKe(
                            Icons.science,
                            Colors.blue.shade400,
                            '$_soNgayDuocCuu',
                            'Ngày được cứu',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Thẻ kêu gọi học
                  _theNoi(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.local_florist, color: Colors.orange.shade300, size: 40),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              _soNgayChuoi > 0
                                  ? 'Giỏi lắm! Mai nhớ\nhọc tiếp nhé!'
                                  : 'Bắt đầu chuỗi ngày\nhọc nào!',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                            onPressed: _thoat,
                            child: const Text('Học ngay'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Lịch tháng
                  _theNoi(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Tháng ${_thangDangXem.month} năm ${_thangDangXem.year}',
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                              ),
                              _nutNho(Icons.chevron_left, () => _doiThang(-1)),
                              const SizedBox(width: 8),
                              _nutNho(Icons.chevron_right, () => _doiThang(1)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: _tenThu
                                .map((thu) => Expanded(
                              child: Center(
                                child: Text(
                                  thu,
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ))
                                .toList(),
                          ),
                          const SizedBox(height: 8),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: soOTrong + soNgayTrongThang,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              mainAxisSpacing: 6,
                            ),
                            itemBuilder: (context, index) {
                              if (index < soOTrong) return const SizedBox();
                              final ngay = index - soOTrong + 1;
                              final laHomNay = _thangDangXem.year == homNay.year &&
                                  _thangDangXem.month == homNay.month &&
                                  ngay == homNay.day;
                              final daHoc = _ngayHoc.contains(
                                dinhDangNgay(DateTime(_thangDangXem.year, _thangDangXem.month, ngay)),
                              );

                              // Ngày đã học: tô cam. Hôm nay chưa học: chỉ viền cam.
                              BoxDecoration? kieu;
                              if (daHoc) {
                                kieu = BoxDecoration(color: Colors.orange.shade300, shape: BoxShape.circle);
                              } else if (laHomNay) {
                                kieu = BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.orange.shade300, width: 2),
                                );
                              }

                              return Center(
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  alignment: Alignment.center,
                                  decoration: kieu,
                                  child: Text(
                                    '$ngay',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: daHoc
                                          ? Colors.white
                                          : (laHomNay ? Colors.orange.shade700 : Colors.grey.shade500),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Đám mây trang trí trên nền trời
  Widget _may(double rong) {
    return Icon(Icons.cloud, size: rong, color: Colors.white.withValues(alpha: 0.7));
  }

  Widget _nutTron(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: Colors.black87),
      ),
    );
  }

  Widget _nutNho(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: Colors.black87),
      ),
    );
  }

  // Thẻ trắng có viền đáy dày tạo cảm giác nổi
  // (Flutter không cho bo góc khi viền mỗi cạnh một độ dày, nên dùng 2 lớp lồng nhau)
  Widget _theNoi({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.only(bottom: 4),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: child,
      ),
    );
  }

  Widget _noiDungThongKe(IconData icon, Color mau, String soLieu, String nhan) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: mau, size: 28),
              const SizedBox(width: 8),
              Text(soLieu, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text(nhan, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
        ],
      ),
    );
  }
}