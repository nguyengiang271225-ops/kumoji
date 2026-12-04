import 'package:flutter/material.dart';
import 'man_thoi_gian_hoc.dart';
import '../widgets/linh_vat_kumoji.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  bool _batNhacNho = true;
  final Set<String> _cacNgayDaChon = {'Hàng ngày'};

  final List<String> _cacTuyChonNgay = [
    'Hàng ngày',
    'Thứ hai',
    'Thứ ba',
    'Thứ tư',
    'Thứ năm',
    'Thứ sáu',
    'Thứ bảy',
    'Chủ nhật',
  ];

  @override
  Widget build(BuildContext context) {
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
                          'LỊCH HỌC CỦA BẠN',
                          style: TextStyle(color: Colors.blue
                              , fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Bạn có muốn được\nnhắc nhở học bài\nkhông?',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const CloudMascot(size: 90),
                ],
              ),
              const SizedBox(height: 24),

              // Công tắc bật/tắt lời nhắc
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Switch(
                      value: _batNhacNho,
                      activeColor: Colors.blue,
                      onChanged: (giaTri) => setState(() => _batNhacNho = giaTri),
                    ),
                    const Text('Lời nhắc nhở', style: TextStyle(fontSize: 16)),
                    const Spacer(),
                    const Icon(Icons.chevron_right, color: Colors.blue),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'Bạn muốn được nhắc nhở vào ngày nào?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'Có thể chọn nhiều mục',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),

              Expanded(
                child: GridView.builder(
                  itemCount: _cacTuyChonNgay.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.7,
                  ),
                  itemBuilder: (context, index) {
                    final ngay = _cacTuyChonNgay[index];
                    final dangChon = _cacNgayDaChon.contains(ngay);

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (dangChon) {
                            _cacNgayDaChon.remove(ngay);
                          } else {
                            _cacNgayDaChon.add(ngay);
                          }
                        });
                      },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: dangChon ? Colors.blue.shade50 : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          ngay,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: dangChon ? Colors.blue.shade700 : Colors.black87,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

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
                      MaterialPageRoute(builder: (context) => const DurationScreen()),
                    );
                  },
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
}