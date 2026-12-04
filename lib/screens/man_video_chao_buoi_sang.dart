import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Video hoạt hình "Chào buổi sáng nhé!" (18 giây) – vẽ hoàn toàn bằng code.
/// Bầu trời chuyển từ bình minh sang ban ngày, mặt trời mọc, Mây chào buổi sáng.
///
/// Cách dùng:
///   Navigator.push(context,
///     MaterialPageRoute(builder: (_) => const MorningVideoScreen()));

class _Beat {
  final double start;
  final double end;
  final String jp;
  final String romaji;
  final String vi;
  const _Beat(this.start, this.end, this.jp, this.romaji, this.vi);
}

const double _totalSeconds = 18.0;

const List<_Beat> _beats = [
  _Beat(3, 6, 'おはよう！', 'Ohayō!', 'Chào buổi sáng!'),
  _Beat(6, 9, 'おはよう ございます', 'Ohayō gozaimasu', 'Chào buổi sáng (lịch sự)'),
  _Beat(9, 12, 'きょうは いい てんきですね', 'Kyō wa ii tenki desu ne', 'Hôm nay trời đẹp nhỉ'),
  _Beat(12, 15, 'げんきですか', 'Genki desu ka', 'Bạn khỏe không?'),
  _Beat(15, 18, 'きょうも がんばりましょう！', 'Kyō mo ganbarimashō!', 'Hôm nay cũng cố gắng nhé!'),
];

class MorningVideoScreen extends StatefulWidget {
  const MorningVideoScreen({super.key});

  @override
  State<MorningVideoScreen> createState() => _MorningVideoScreenState();
}

class _MorningVideoScreenState extends State<MorningVideoScreen>
    with TickerProviderStateMixin {
  late final AnimationController _timeline; // chạy 1 lần 18 giây
  late final AnimationController _loop; // lặp 4 giây: lơ lửng, chớp mắt, tia nắng

  @override
  void initState() {
    super.initState();
    _timeline = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([_timeline, _loop]),
        builder: (context, _) {
          final t = _timeline.value * _totalSeconds;
          final beat = _activeBeat(t);

          // --- Trời sáng dần trong 6 giây đầu ---
          final dawn = Curves.easeInOut.transform((t / 6).clamp(0.0, 1.0));
          final top = Color.lerp(const Color(0xFF1A237E), const Color(0xFF42A5F5), dawn)!;
          final mid = Color.lerp(const Color(0xFF7B4FA3), const Color(0xFF64B5F6), dawn)!;
          final bottom = Color.lerp(const Color(0xFFFF8A65), const Color(0xFFBBDEFB), dawn)!;

          // --- Mặt trời mọc trong 3 giây đầu ---
          final sunRise = Curves.easeOutCubic.transform((t / 3.5).clamp(0.0, 1.0));

          // --- Mây bay vào trong 2 giây đầu, sau đó lơ lửng ---
          final enter = Curves.easeOutBack.transform((t / 2).clamp(0.0, 1.0));
          final dx = (1 - enter) * -320;
          final bob = math.sin(_loop.value * 2 * math.pi) * 12;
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

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [top, mid, bottom],
              ),
            ),
            child: Stack(
              children: [
                // Mặt trời + sao
                Positioned.fill(
                  child: CustomPaint(
                    painter: _SkyPainter(
                      sunRise: sunRise,
                      rayTurn: _loop.value,
                      starOpacity: (1 - dawn * 1.6).clamp(0.0, 1.0),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      _buildHeader(context),
                      Expanded(
                        child: Center(
                          child: GestureDetector(
                            onTap: _togglePlay,
                            child: Transform.translate(
                              offset: Offset(dx, bob),
                              child: Transform.rotate(
                                angle: tilt,
                                child: SizedBox(
                                  width: 280,
                                  height: 210,
                                  child: CustomPaint(
                                    painter: _MayPainter(blink: blink, mouth: mouth),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      _buildSubtitle(t, beat),
                      _buildControls(t),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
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
              'Chào buổi sáng nhé!',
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
        t >= _totalSeconds ? 'Hết rồi! Bấm ▶ để xem lại' : '🌅 ...',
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
      final reveal = ((t - beat.start) / math.min(1.6, dur * 0.6)).clamp(0.0, 1.0);
      final chars = (beat.jp.length * reveal).ceil();
      // Romaji rồi nghĩa tiếng Việt hiện sau
      final romajiOpacity = ((t - beat.start - 1.2) / 0.5).clamp(0.0, 1.0);
      final viOpacity = ((t - beat.start - 1.7) / 0.5).clamp(0.0, 1.0);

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

/// Vẽ bầu trời: sao mờ dần + mặt trời mọc có tia nắng xoay.
class _SkyPainter extends CustomPainter {
  final double sunRise; // 0..1
  final double rayTurn; // 0..1 (lặp)
  final double starOpacity; // 0..1

  _SkyPainter({
    required this.sunRise,
    required this.rayTurn,
    required this.starOpacity,
  });

  static const _stars = [
    Offset(0.10, 0.08), Offset(0.28, 0.16), Offset(0.45, 0.06), Offset(0.62, 0.14),
    Offset(0.18, 0.28), Offset(0.38, 0.30), Offset(0.55, 0.24), Offset(0.90, 0.06),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sao
    if (starOpacity > 0) {
      final p = Paint()..color = Color.fromRGBO(255, 255, 255, starOpacity);
      for (final s in _stars) {
        canvas.drawCircle(Offset(w * s.dx, h * s.dy), 2.2, p);
      }
    }

    // Mặt trời: từ dưới màn hình lên góc trên bên phải
    final radius = math.min(w, h) * 0.11;
    final centerX = w * 0.78;
    final centerY = h * (1.1 - sunRise * 0.88); // 1.1h -> 0.22h
    final center = Offset(centerX, centerY);

    // Quầng sáng
    canvas.drawCircle(
      center,
      radius * 3.2,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color.fromRGBO(255, 224, 130, 0.55), Color.fromRGBO(255, 224, 130, 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 3.2)),
    );

    // Tia nắng (12 tia, xoay mượt vì mỗi vòng lặp xoay đúng 1/12 vòng)
    final rayPaint = Paint()
      ..color = const Color(0xFFFFE082)
      ..strokeWidth = radius * 0.16
      ..strokeCap = StrokeCap.round;
    final turn = rayTurn * 2 * math.pi / 12;
    for (var i = 0; i < 12; i++) {
      final a = turn + i * 2 * math.pi / 12;
      final from = center + Offset(math.cos(a), math.sin(a)) * (radius * 1.3);
      final to = center + Offset(math.cos(a), math.sin(a)) * (radius * 1.75);
      canvas.drawLine(from, to, rayPaint);
    }

    // Thân mặt trời
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFFFD54F));
    canvas.drawCircle(
      center.translate(-radius * 0.25, -radius * 0.25),
      radius * 0.55,
      Paint()..color = const Color.fromRGBO(255, 245, 157, 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant _SkyPainter old) =>
      old.sunRise != sunRise || old.rayTurn != rayTurn || old.starOpacity != starOpacity;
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