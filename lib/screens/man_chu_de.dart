import 'package:flutter/material.dart';
import 'man_nhac_nho.dart';
import '../widgets/linh_vat_kumoji.dart';

class TopicScreen extends StatefulWidget {
  const TopicScreen({super.key});

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  String? _trinhDoDaChon;
  final Set<String> _chuDeKhacDaChon = {};
  bool _moRongCoBan = true;

  final List<Map<String, String>> _cacTrinhDo = [
    {'ten': 'Mới bắt đầu (Bảng chữ cái + JLPT N5)', 'muc': '1'},
    {'ten': 'Cơ bản (JLPT N4)', 'muc': '2'},
    {'ten': 'Trung cấp (JLPT N3)', 'muc': '3'},
    {'ten': 'Nâng cao (JLPT N2)', 'muc': '4'},
  ];

  final List<Map<String, String>> _cacChuDeKhac = [
    {'ten': 'Du lịch', 'icon': '✈️'},
    {'ten': 'Công việc văn phòng', 'icon': '💼'},
    {'ten': 'Giao tiếp hằng ngày', 'icon': '💬'},
  ];

  @override
  Widget build(BuildContext context) {
    final coTheTiepTuc = _trinhDoDaChon != null || _chuDeKhacDaChon.isNotEmpty;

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
                          'KHOÁ HỌC',
                          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Chọn chủ đề yêu\nthích của bạn',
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
                    // Mục "Cơ bản" - có thể mở/đóng
                    GestureDetector(
                      onTap: () => setState(() => _moRongCoBan = !_moRongCoBan),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Text('🎒', style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text('Cơ bản', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            ),
                            Icon(_moRongCoBan ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
                          ],
                        ),
                      ),
                    ),

                    if (_moRongCoBan) ...[
                      const SizedBox(height: 10),
                      ..._cacTrinhDo.map((td) {
                        final dangChon = td['ten'] == _trinhDoDaChon;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GestureDetector(
                            onTap: () => setState(() => _trinhDoDaChon = td['ten']),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: dangChon ? Colors.blue.shade50 : Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: dangChon ? Colors.blue : Colors.transparent),
                              ),
                              child: Row(
                                children: [
                                  _bieuTuongMuc(int.parse(td['muc']!)),
                                  const SizedBox(width: 12),
                                  Expanded(child: Text(td['ten']!)),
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
                      const SizedBox(height: 6),
                    ],

                    // Các chủ đề khác - dạng đơn giản, có thể chọn nhiều
                    ..._cacChuDeKhac.map((cd) {
                      final dangChon = _chuDeKhacDaChon.contains(cd['ten']);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              if (dangChon) {
                                _chuDeKhacDaChon.remove(cd['ten']);
                              } else {
                                _chuDeKhacDaChon.add(cd['ten']!);
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: dangChon ? Colors.blue.shade50 : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: dangChon ? Colors.blue : Colors.transparent),
                            ),
                            child: Row(
                              children: [
                                Text(cd['icon']!, style: const TextStyle(fontSize: 20)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    cd['ten']!,
                                    style: TextStyle(color: dangChon ? Colors.blue.shade800 : Colors.black87),
                                  ),
                                ),
                                if (dangChon)
                                  const Icon(Icons.check_circle, color: Colors.blue),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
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
                      MaterialPageRoute(builder: (context) => const ReminderScreen()),
                    );
                  }
                      : null,
                  child: const Text('Tiếp tục', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // Vẽ icon cột sóng thể hiện mức độ (1-4 cột được tô đậm)
  Widget _bieuTuongMuc(int mucDo) {
    return SizedBox(
      width: 24,
      height: 20,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(4, (i) {
          final duocTo = i < mucDo;
          return Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Container(
              width: 4,
              height: 6.0 + (i * 4),
              decoration: BoxDecoration(
                color: duocTo ? Colors.blue : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }
}