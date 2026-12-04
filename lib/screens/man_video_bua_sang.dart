import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Video hoạt hình "Bữa sáng của mình" (14 giây) – vẽ hoàn toàn bằng code.
/// Mây ngồi bên bàn ăn: bánh mì, trứng và ly sữa nóng lần lượt hiện ra.
///
/// Cách dùng:
///   Navigator.push(context,
///     MaterialPageRoute(builder: (_) => const BreakfastVideoScreen()));

class _Beat {
  final double start;
  final double end;
  final String jp;
  final String romaji;
  final String vi;
  const _Beat(this.start, this.end, this.jp, this.romaji, this.vi);
}

const double _totalSeconds = 14.0;

const List<_Beat> _beats = [
  _Beat(2, 5, 'あさごはんの じかんです', 'Asagohan no jikan desu', 'Đến giờ ăn sáng rồi'),
  _Beat(5, 8, 'パンと たまごを たべます', 'Pan to tamago o tabemasu', 'Mình ăn bánh mì và trứng'),
  _Beat(8, 11, 'ミルクを のみます', 'Miruku o nomimasu', 'Mình uống sữa'),
  _Beat(11, 14, 'いただきます！', 'Itadakimasu!', 'Xin mời! (nói trước khi ăn)'),
];

class BreakfastVideoScreen extends StatefulWidget {
  const BreakfastVideoScreen({super.key});

  @override
  State<BreakfastVideoScreen> createState() => _BreakfastVideoScreenState();
}

class _BreakfastVideoScreenState extends State<BreakfastVideoScreen>
    with TickerProviderStateMixin {
  late final AnimationController _timeline; // chạy 1 lần 14 giây
  late final AnimationController _loop; // lặp 4 giây: lơ lửng, chớp mắt, hơi nước

  @override
  void initState() {
    super.initState();
    _timeline = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..forward();
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _timeline.dispose();
    _loop.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_timeline.isCompleted) {
      _timeline.forward(from: 0);
    } else if (_timeline.isAnimating) {
      _timeline.stop();
      _loop.stop();
    } else {
      _timeline.forward();
      _loop.repeat();
    }
    setState(() {});
  }

  _Beat? _activeBeat(double t) {
    for (final b in _beats) {
      if (t >= b.start && t < b.end) return b;
    }
    return null;
  }

  String _fmt(double seconds) {
    final s = seconds.floor().clamp(0, 99);
    return '00:${s.toString().padLeft(2, '0')}';
  }

  // Hiện đồ vật: bắt đầu từ giây [from], nảy ra trong 0.6 giây
  double _pop(double t, double from) =>
      Curves.easeOutBack.transform(((t - from) / 0.6).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4DD0E1), Color(0xFF039BE5), Color(0xFF01579B)],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: Listenable.merge([_timeline, _loop]),
            builder: (context, _) {
              final t = _timeline.value * _totalSeconds;
              final beat = _activeBeat(t);

              // --- Mây bay vào trong 2 giây đầu, sau đó lơ lửng ---
              final enter = Curves.easeOutBack.transform((t / 2).clamp(0.0, 1.0));
              final dx = (1 - enter) * -320;
              var bob = math.sin(_loop.value * 2 * math.pi) * 10;
              // Câu cuối "Itadakimasu!": Mây nhún vui vẻ
              if (t >= 11.2 && t < 14) {
                bob -= math.sin(t * 7).abs() * 14;
              }
              final tilt = math.sin(_loop.value * 2 * math.pi) * 0.03;

              // --- Chớp mắt ---
              final ls = _loop.value * 4;
              double blink = 1;
              for (final c in const [1.2, 3.0]) {
                final d = (ls - c).abs();
                if (d < 0.1) blink = d / 0.1;
              }

              // --- Mở miệng "nói" khi câu đang hiện ---
              double mouth = 0;
              if (beat != null && (t - beat.start) < (beat.end - beat.start) * 0.8) {
                mouth = 0.3 + 0.7 * math.sin(t * 14).abs();
              }

              return Column(
                children: [
                  _buildHeader(context),
                  Expanded(
                    child: Stack(
                      children: [
                        // Mây
                        Align(
                          alignment: const Alignment(0, -0.85),
                          child: GestureDetector(
                            onTap: _togglePlay,
                            child: Transform.translate(
                              offset: Offset(dx, bob),
                              child: Transform.rotate(
                                angle: tilt,
                                child: SizedBox(
                                  width: 240,
                                  height: 180,
                                  child: CustomPaint(
                                    painter: _MayPainter(blink: blink, mouth: mouth),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Bàn ăn: bánh mì, trứng, ly sữa
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: SizedBox(
                            width: 380,
                            height: 150,
                            child: CustomPaint(
                              painter: _TablePainter(
                                bread: _pop(t, 5.0),
                                egg: _pop(t, 6.2),
                                cup: _pop(t, 2.0),
                                steam: _loop.value,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildSubtitle(t, beat),
                  _buildControls(t),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => Navigator.maybePop(context),
          ),
          const Expanded(
            child: Text(
              'Bữa sáng của mình',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle(double t, _Beat? beat) {
    Widget content;
    if (beat == null) {
      content = Text(
        t >= _totalSeconds ? 'Hết rồi! Bấm ▶ để xem lại' : '☕ ...',
        key: ValueKey(t >= _totalSeconds ? 'end' : 'wait'),
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF1565C0),
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      );
    } else {
      final dur = beat.end - beat.start;
      // Chữ tiếng Nhật hiện dần từng ký tự
      final reveal = ((t - beat.start) / math.min(1.4, dur * 0.6)).clamp(0.0, 1.0);
      final chars = (beat.jp.length * reveal).ceil();
      // Romaji rồi nghĩa tiếng Việt hiện sau
      final romajiOpacity = ((t - beat.start - 1.0) / 0.5).clamp(0.0, 1.0);
      final viOpacity = ((t - beat.start - 1.5) / 0.5).clamp(0.0, 1.0);

      content = Column(
        key: ValueKey(beat.jp),
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            beat.jp.substring(0, chars),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF0A3A7A),
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Opacity(
            opacity: romajiOpacity,
            child: Text(
              beat.romaji,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF1E88E5),
                fontSize: 17,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Opacity(
            opacity: viOpacity,
            child: Text(
              beat.vi,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF455A64),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 130),
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.2), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: content,
        ),
      ),
    );
  }

  Widget _buildControls(double t) {
    final done = _timeline.isCompleted;
    final playing = _timeline.isAnimating;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        children: [
          IconButton(
            iconSize: 36,
            color: Colors.white,
            icon: Icon(done
                ? Icons.replay_rounded
                : playing
                ? Icons.pause_circle_filled_rounded
                : Icons.play_circle_fill_rounded),
            onPressed: _togglePlay,
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _timeline.value,
                minHeight: 8,
                backgroundColor: const Color.fromRGBO(255, 255, 255, 0.3),
                valueColor: const AlwaysStoppedAnimation(Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${_fmt(t)} / ${_fmt(_totalSeconds)}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Bàn ăn: đĩa có bánh mì + trứng ốp la, ly sữa có hơi nước bay lên.
class _TablePainter extends CustomPainter {
  final double bread; // 0..1 (hiệu ứng nảy ra)
  final double egg;
  final double cup;
  final double steam; // 0..1 (lặp)

  _TablePainter({
    required this.bread,
    required this.egg,
    required this.cup,
    required this.steam,
  });

  // Vẽ một vật với hiệu ứng phóng to từ tâm [c]
  void _scaled(Canvas canvas, Offset c, double s, void Function() draw) {
    if (s <= 0) return;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s);
    canvas.translate(-c.dx, -c.dy);
    draw();
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final top = h * 0.62; // mặt bàn

    // Mặt bàn + chân bàn
    final woodPaint = Paint()..color = const Color(0xFFE0B27A);
    final legPaint = Paint()..color = const Color(0xFFB88650);
    canvas.drawRect(Rect.fromLTWH(w * 0.12, top, w * 0.05, h - top), legPaint);
    canvas.drawRect(Rect.fromLTWH(w * 0.83, top, w * 0.05, h - top), legPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, top, w * 0.92, h * 0.12),
        const Radius.circular(12),
      ),
      woodPaint,
    );

    // Đĩa
    final plateC = Offset(w * 0.32, top);
    canvas.drawOval(
      Rect.fromCenter(center: plateC, width: w * 0.38, height: h * 0.14),
      Paint()..color = Colors.white,
    );
    canvas.drawOval(
      Rect.fromCenter(center: plateC, width: w * 0.28, height: h * 0.09),
      Paint()..color = const Color(0xFFEAF4FB),
    );

    // Bánh mì
    final breadC = Offset(w * 0.25, top - h * 0.13);
    _scaled(canvas, breadC, bread, () {
      final body = RRect.fromRectAndRadius(
        Rect.fromCenter(center: breadC, width: w * 0.12, height: h * 0.2),
        Radius.circular(w * 0.03),
      );
      canvas.drawRRect(body, Paint()..color = const Color(0xFFD9A05B));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: breadC, width: w * 0.09, height: h * 0.16),
          Radius.circular(w * 0.022),
        ),
        Paint()..color = const Color(0xFFFFE7B8),
      );
    });

    // Trứng ốp la
    final eggC = Offset(w * 0.38, top - h * 0.035);
    _scaled(canvas, eggC, egg, () {
      canvas.drawOval(
        Rect.fromCenter(center: eggC, width: w * 0.14, height: h * 0.1),
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        eggC.translate(w * 0.005, 0),
        w * 0.026,
        Paint()..color = const Color(0xFFFFB300),
      );
    });

    // Ly sữa
    final cx = w * 0.72;
    final cupC = Offset(cx, top - h * 0.14);
    _scaled(canvas, cupC, cup, () {
      final bodyRect = Rect.fromLTRB(cx - w * 0.07, top - h * 0.27, cx + w * 0.07, top);
      // quai ly
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx + w * 0.07, top - h * 0.15),
          width: w * 0.09,
          height: h * 0.14,
        ),
        -math.pi / 2,
        math.pi,
        false,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5,
      );
      // thân ly
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          bodyRect,
          bottomLeft: Radius.circular(w * 0.03),
          bottomRight: Radius.circular(w * 0.03),
        ),
        Paint()..color = Colors.white,
      );
      // mặt sữa
      canvas.drawRect(
        Rect.fromLTRB(bodyRect.left + 4, bodyRect.top + 6, bodyRect.right - 4, bodyRect.top + h * 0.06),
        Paint()..color = const Color(0xFFFFF3E0),
      );
    });

    // Hơi nước bay lên từ ly
    if (cup > 0.9) {
      final steamPaint = Paint()
        ..color = const Color.fromRGBO(255, 255, 255, 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 3; i++) {
        final x0 = cx - w * 0.035 + i * w * 0.035;
        final y0 = top - h * 0.30;
        final path = Path()..moveTo(x0, y0);
        for (var k = 1; k <= 14; k++) {
          final y = y0 - k * h * 0.012;
          final x = x0 + math.sin(k * 0.55 + steam * 2 * math.pi + i * 1.3) * w * 0.012;
          path.lineTo(x, y);
        }
        canvas.drawPath(path, steamPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TablePainter old) =>
      old.bread != bread || old.egg != egg || old.cup != cup || old.steam != steam;
}

/// Vẽ Mây: thân mây + mắt (chớp được) + má hồng + miệng (mở khi "nói").
class _MayPainter extends CustomPainter {
  final double blink; // 0..1 (1 = mở mắt)
  final double mouth; // 0..1 (0 = ngậm miệng cười)

  _MayPainter({required this.blink, required this.mouth});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final cloud = Path()
      ..addOval(Rect.fromCircle(center: Offset(w * 0.28, h * 0.64), radius: h * 0.30))
      ..addOval(Rect.fromCircle(center: Offset(w * 0.50, h * 0.40), radius: h * 0.38))
      ..addOval(Rect.fromCircle(center: Offset(w * 0.74, h * 0.62), radius: h * 0.32))
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.20, h * 0.60, w * 0.60, h * 0.34),
        Radius.circular(h * 0.17),
      ));

    canvas.drawShadow(cloud, const Color(0xFF0A3A7A), 10, false);
    canvas.drawPath(
      cloud,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFD6EBFF)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Mắt
    final eyePaint = Paint()..color = const Color(0xFF0A3A7A);
    final eyeY = h * 0.58;
    for (final sx in [-1.0, 1.0]) {
      final c = Offset(w * 0.5 + sx * w * 0.13, eyeY);
      final ry = h * 0.065 * blink.clamp(0.08, 1.0);
      canvas.drawOval(
        Rect.fromCenter(center: c, width: w * 0.06, height: ry * 2),
        eyePaint,
      );
      if (blink > 0.6) {
        canvas.drawCircle(
          c.translate(-w * 0.008, -h * 0.02),
          w * 0.011,
          Paint()..color = Colors.white,
        );
      }
    }

    // Má hồng
    final cheek = Paint()..color = const Color.fromRGBO(255, 138, 128, 0.45);
    for (final sx in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.5 + sx * w * 0.22, h * 0.70),
          width: w * 0.075,
          height: h * 0.05,
        ),
        cheek,
      );
    }

    // Miệng
    final mouthCenter = Offset(w * 0.5, h * 0.72);
    if (mouth > 0.05) {
      canvas.drawOval(
        Rect.fromCenter(
          center: mouthCenter.translate(0, h * 0.02 * mouth),
          width: w * 0.08,
          height: h * 0.11 * mouth,
        ),
        Paint()..color = const Color(0xFFC62828),
      );
    } else {
      final smile = Path()
        ..moveTo(mouthCenter.dx - w * 0.04, mouthCenter.dy)
        ..quadraticBezierTo(
          mouthCenter.dx,
          mouthCenter.dy + h * 0.06,
          mouthCenter.dx + w * 0.04,
          mouthCenter.dy,
        );
      canvas.drawPath(
        smile,
        Paint()
          ..color = const Color(0xFF0A3A7A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MayPainter old) =>
      old.blink != blink || old.mouth != mouth;
}