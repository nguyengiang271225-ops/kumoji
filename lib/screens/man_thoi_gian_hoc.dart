import 'package:flutter/material.dart';
import 'man_dong_vien.dart';
import '../widgets/linh_vat_kumoji.dart';

class DurationScreen extends StatefulWidget {
  const DurationScreen({super.key});

  @override
  State<DurationScreen> createState() => _DurationScreenState();
}

class _DurationScreenState extends State<DurationScreen> {
  int? _phutDaChon = 30; // mặc định chọn sẵn 30 phút
  bool _dangTuNhap = false;
  final TextEditingController _oNhapController = TextEditingController();

  final List<int> _cacMocPhut = [10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60];
  static const int _mocDeXuat = 30;

  @override
  void dispose() {
    _oNhapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coTheTiepTuc = _dangTuNhap
        ? (int.tryParse(_oNhapController.text) != null && int.parse(_oNhapController.text) > 0)
        : _phutDaChon != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'THỜI GIAN HỌC',
                          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Bạn muốn học bao\nlâu một ngày?',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const CloudMascot(size: 90),
                ],
              ),
              const SizedBox(height: 20),

              Expanded(
                child: ListView(
                  children: [
                    ..._cacMocPhut.map((phut) {
                      final dangChon = !_dangTuNhap && phut == _phutDaChon;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _dangTuNhap = false;
                              _phutDaChon = phut;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: dangChon ? Colors.blue.shade50 : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: dangChon ? Colors.blue : Colors.transparent),
                            ),
                            child: Row(
                              children: [
                                _bieuTuongDongHo(phut),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    '$phut phút',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: dangChon ? Colors.blue.shade800 : Colors.black87,
                                    ),
                                  ),
                                ),
                                if (phut == _mocDeXuat)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade100,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'ĐỀ XUẤT',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange.shade800,
                                      ),
                                    ),
                                  ),
                                const SizedBox(width: 8),
                                Icon(
                                  dangChon ? Icons.check_circle : Icons.circle_outlined,
                                  color: dangChon ? Colors.blue : Colors.grey,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                    // Lựa chọn "Tự nhập"
                    GestureDetector(
                      onTap: () => setState(() => _dangTuNhap = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: _dangTuNhap ? Colors.blue.shade50 : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _dangTuNhap ? Colors.blue : Colors.transparent),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.edit, color: Colors.grey),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _dangTuNhap
                                  ? TextField(
                                controller: _oNhapController,
                                keyboardType: TextInputType.number,
                                autofocus: true,
                                decoration: const InputDecoration(
                                  hintText: 'Nhập số phút...',
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                                onChanged: (_) => setState(() {}),
                              )
                                  : const Text('Tự nhập số phút', style: TextStyle(fontSize: 16)),
                            ),
                            Icon(
                              _dangTuNhap ? Icons.check_circle : Icons.circle_outlined,
                              color: _dangTuNhap ? Colors.blue : Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: coTheTiepTuc ? Colors.blue : Colors.grey.shade300,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: coTheTiepTuc
                      ? () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const MotivationScreen()),
                    );
                  }
                      : null,
                  child: const Text('Vào học thôi', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // Vẽ icon đồng hồ tròn có phần tô màu theo tỉ lệ phút (minh hoạ đơn giản)
  Widget _bieuTuongDongHo(int phut) {
    final tiLe = phut / 60;
    final mau = phut <= 15
        ? Colors.blue
        : phut <= 35
        ? Colors.orange
        : Colors.red;

    return SizedBox(
      width: 30,
      height: 30,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade300, width: 2)),
          ),
          ClipOval(
            child: SizedBox(
              width: 30,
              height: 30,
              child: CustomPaint(
                painter: _VeQuatTron(tiLe: tiLe, mau: mau),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VeQuatTron extends CustomPainter {
  final double tiLe;
  final Color mau;

  _VeQuatTron({required this.tiLe, required this.mau});

  @override
  void paint(Canvas canvas, Size size) {
    final trungTam = Offset(size.width / 2, size.height / 2);
    final banKinh = size.width / 2;
    final duong = Paint()..color = mau;
    canvas.drawArc(
      Rect.fromCircle(center: trungTam, radius: banKinh),
      -1.5708, // bắt đầu từ đỉnh (12h)
      2 * 3.14159 * tiLe,
      true,
      duong,
    );
  }

  @override
  bool shouldRepaint(covariant _VeQuatTron oldDelegate) => oldDelegate.tiLe != tiLe;
}