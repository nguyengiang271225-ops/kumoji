import 'package:flutter/material.dart';
import 'man_lich_chuoi_ngay.dart';

class GoalScreen extends StatefulWidget {
  const GoalScreen({super.key});

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  int _soNgayDaChon = 5;

  final List<Map<String, int>> _cacMucTieu = [
    {'ngay': 5, 'thuong': 50},
    {'ngay': 15, 'thuong': 150},
    {'ngay': 30, 'thuong': 300},
    {'ngay': 60, 'thuong': 600},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8FF),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFB8DFF8), Color(0xFFEAF6FF)],
                  ),
                ),
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(Icons.park, size: 90, color: Colors.blue.shade200),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Icon(Icons.lock, size: 22, color: Colors.blue.shade300),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              flex: 6,
              child: Container(
                width: double.infinity,
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    const Text(
                      'Kiên trì mỗi ngày, cây sẽ lớn dần',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Chọn một mốc để thử thách bản thân nhé',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),

                    Expanded(
                      child: ListView.separated(
                        itemCount: _cacMucTieu.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final muc = _cacMucTieu[index];
                          final dangChon = muc['ngay'] == _soNgayDaChon;

                          return GestureDetector(
                            onTap: () => setState(() => _soNgayDaChon = muc['ngay']!),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                              decoration: BoxDecoration(
                                color: dangChon ? Colors.blue.shade50 : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: dangChon ? Colors.blue : Colors.grey.shade300,
                                  width: dangChon ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    '${muc['ngay']} ngày',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: dangChon ? Colors.blue.shade700 : Colors.black87,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '+${muc['thuong']}',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: dangChon ? Colors.blue.shade700 : Colors.grey.shade500,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(Icons.local_fire_department, size: 16, color: Colors.orange.shade400),
                                ],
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
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const StreakScreen(tuOnboarding: true)),
                          );
                        },
                        child: const Text('Chốt mục tiêu này', style: TextStyle(fontSize: 18)),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}