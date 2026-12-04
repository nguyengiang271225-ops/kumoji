import 'package:flutter/material.dart';

class CloudMascot extends StatelessWidget {
  final double size;

  const CloudMascot({super.key, this.size = 160});

  @override
  Widget build(BuildContext context) {
    final mauTay = Colors.pink.shade200;
    final vienXanh = Colors.blue.shade200;

    return SizedBox(
      width: size * 1.4,
      height: size * 1.05,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Tay trái - mềm mại, buông thoải, bo tròn 2 đầu
          Positioned(
            top: size * 0.5,
            left: size * 0.02,
            child: Transform.rotate(
              angle: -0.35,
              child: _canhTayMem(size * 0.42, size * 0.14, mauTay),
            ),
          ),
          // Tay phải
          Positioned(
            top: size * 0.5,
            right: size * 0.02,
            child: Transform.rotate(
              angle: 0.35,
              child: _canhTayMem(size * 0.42, size * 0.14, mauTay),
            ),
          ),

          // Thân mây - viền mảnh hơn, mềm mại hơn
          Positioned(
            top: 0,
            child: Stack(
              children: [
                Icon(Icons.cloud, size: size, color: Colors.white),
                Icon(Icons.cloud_outlined, size: size, color: vienXanh),
              ],
            ),
          ),

          // Mặt
          Positioned(
            top: size * 0.38,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _mat(),
                SizedBox(width: size * 0.14),
                _mat(),
              ],
            ),
          ),
          Positioned(
            top: size * 0.44,
            left: size * 0.55,
            child: _maHong(),
          ),
          Positioned(
            top: size * 0.44,
            right: size * 0.55,
            child: _maHong(),
          ),
          Positioned(
            top: size * 0.5,
            child: _mieng(),
          ),
        ],
      ),
    );
  }

  // Tay dạng viên con nhộng bo tròn tuyệt đối 2 đầu -> mềm mại, không góc cạnh
  Widget _canhTayMem(double dai, double day, Color mau) {
    return Container(
      width: dai,
      height: day,
      decoration: BoxDecoration(
        color: mau,
        borderRadius: BorderRadius.circular(day), // bo tròn tối đa = nửa chiều dày -> viên nhộng mềm
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
    );
  }

  Widget _mat() {
    return Container(
      width: size * 0.06,
      height: size * 0.08,
      decoration: BoxDecoration(
        color: const Color(0xFF2B2B2B),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  Widget _maHong() {
    return Container(
      width: size * 0.09,
      height: size * 0.055,
      decoration: BoxDecoration(
        color: Colors.pink.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  Widget _mieng() {
    return Container(
      width: size * 0.1,
      height: size * 0.05,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF2B2B2B), width: 2.2),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(size * 0.1),
          bottomRight: Radius.circular(size * 0.1),
        ),
      ),
    );
  }
}