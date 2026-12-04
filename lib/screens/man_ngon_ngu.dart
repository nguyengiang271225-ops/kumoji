import 'package:flutter/material.dart';
import '../services/ngon_ngu.dart';
import 'man_khao_sat.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  static const List<Map<String, String>> _danhSachNgonNgu = [
    {'ten': 'Tiếng Việt', 'co': '🇻🇳'},
    {'ten': 'English', 'co': '🇺🇸'},
    {'ten': '한국어', 'co': '🇰🇷'},
    {'ten': '简体中文', 'co': '🇨🇳'},
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: maNgonNgu,
      builder: (context, maDangDung, _) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
          ),
          backgroundColor: Colors.white,
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('lang_nhan'),
                  style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  t('lang_hoi'),
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: ListView.separated(
                    itemCount: _danhSachNgonNgu.length,
                    separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final ngonNgu = _danhSachNgonNgu[index]['ten']!;
                      final co = _danhSachNgonNgu[index]['co']!;
                      final dangDuocChon = kMaNgonNgu[ngonNgu] == maDangDung;

                      return GestureDetector(
                        onTap: () => doiNgonNgu(kMaNgonNgu[ngonNgu]!),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: dangDuocChon
                                ? Colors.blue.shade50
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: dangDuocChon
                                  ? Colors.blue
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(co, style: const TextStyle(fontSize: 24)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  ngonNgu,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: dangDuocChon
                                        ? Colors.blue.shade800
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                              Icon(
                                dangDuocChon
                                    ? Icons.check_circle
                                    : Icons.circle_outlined,
                                color:
                                dangDuocChon ? Colors.blue : Colors.grey,
                              ),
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
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const SurveyScreen()),
                      );
                    },
                    child: Text(t('tiep_tuc'),
                        style: const TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}