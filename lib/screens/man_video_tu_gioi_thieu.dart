import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Video hoạt hình "Tự giới thiệu ngắn" (26 giây) – vẽ hoàn toàn bằng code.
/// Mây tự giới thiệu: thẻ tên hiện ra, mưa rơi, cầu vồng xuất hiện, cúi chào cuối video.
///
/// Cách dùng:
///   Navigator.push(context,
///     MaterialPageRoute(builder: (_) => const IntroVideoScreen()));

class _Beat {
  final double start;
  final double end;
  final String jp;
  final String romaji;
  final String vi;
  const _Beat(this.start, this.end, this.jp, this.romaji, this.vi);
}

const double _totalSeconds = 26.0;

const List<_Beat> _beats = [
  _Beat(2, 5, 'はじめまして', 'Hajimemashite', 'Rất vui được gặp bạn'),
  _Beat(5, 9, 'わたしは くもです', 'Watashi wa kumo desu', 'Mình là Mây (kumo = mây)'),
  _Beat(9, 13, 'そらから きました', 'Sora kara kimashita', 'Mình đến từ bầu trời'),
  _Beat(13, 17, 'すきな ものは あめと にじです', 'Suki na mono wa ame to niji desu', 'Mình thích mưa và cầu vồng'),
  _Beat(17, 21, 'いっしょに にほんごを べんきょう しましょう', 'Issho ni nihongo o benkyō shimashō', 'Cùng học tiếng Nhật nhé!'),
  _Beat(21, 26, 'どうぞ よろしく おねがいします', 'Dōzo yoroshiku onegaishimasu', 'Rất mong được giúp đỡ'),
];

class IntroVideoScreen extends StatefulWidget {
  const IntroVideoScreen({super.key});

  @override
  State<IntroVideoScreen> createState() => _IntroVideoScreenState();
}

class _IntroVideoScreenState extends State<IntroVideoScreen>
    with TickerProviderStateMixin {
  late final AnimationController _timeline; // chạy 1 lần 26 giây
  late final AnimationController _loop; // lặp 4 giây: lơ lửng, chớp mắt, mưa rơi

  @override
  void initState() {
    super.initState();
    _timeline = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4FC3F7), Color(0xFF1E88E5), Color(0xFF0D47A1)],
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
              var tilt = math.sin(_loop.value * 2 * math.pi) * 0.03;

              // --- Cúi chào ở câu cuối (giây 23 -> 25.5) ---
              if (t >= 23 && t < 25.5) {
                final x = (t - 23) / 2.5;
                final bow = math.sin(math.pi * x);
                tilt += bow * 0.25;
                bob += bow * 18;
              }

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

              // --- Thẻ tên hiện lúc 5.2s, mưa 13.5s -> 17s, cầu vồng từ 15s ---
              final cardPop = Curves.easeOutBack.transform(((t - 5.2) / 0.6).clamp(0.0, 1.0));
              final rain = ((t - 13.5) / 0.5).clamp(0.0, 1.0) *
                  (1 - ((t - 16.5) / 0.8).clamp(0.0, 1.0));
              final rainbow = Curves.easeOut.transform(((t - 15.0) / 1.8).clamp(0.0, 1.0));

              return Column(
                children: [
                  _buildHeader(context),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final h = box.maxHeight;
                        final mH = (h * 0.45).clamp(120.0, 190.0);
                        final mW = mH * 4 / 3;
                        final mTop = h * 0.26;
                        return Stack(
                          children: [
                            // Cầu vồng + mưa
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _WeatherPainter(
                                  rainbow: rainbow,
                                  rain: rain,
                                  loop: _loop.value,
                                  mascotTop: mTop,
                                  mascotH: mH,
                                ),
                              ),
                            ),
                            // Thẻ tên
                            if (cardPop > 0)
                              Positioned(
                                top: 2,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: Transform.scale(
                                    scale: cardPop,
                                    child: _nameCard(),
                                  ),
                                ),
                              ),
                            // Mây
                            Positioned(
                              top: mTop,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: GestureDetector(
                                  onTap: _togglePlay,
                                  child: Transform.translate(
                                    offset: Offset(dx, bob),
                                    child: Transform.rotate(
                                      angle: tilt,
                                      child: SizedBox(
                                        width: mW,
                                        height: mH,
                                        child: CustomPaint(
                                          painter: _MayPainter(blink: blink, mouth: mouth),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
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

  Widget _nameCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1E88E5), width: 3),
        boxShadow: const [
          BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.2), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Text(
            'Mây',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF0A3A7A)),
          ),
          Text(
            '雲 (くも)',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E88E5)),
          ),
        ],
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
              'Tự giới thiệu ngắn',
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
        t >= _totalSeconds ? 'Hết rồi! Bấm ▶ để xem lại' : '☁️ ...',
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
      final reveal = ((t - beat.start) / math.min(2.0, dur * 0.6)).clamp(0.0, 1.0);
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
              fontSize: 26,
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
                fontSize: 16,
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

/// Cầu vồng (vẽ dần từ trái sang phải) và hạt mưa rơi từ Mây.
class _WeatherPainter extends CustomPainter {
  final double rainbow; // 0..1
  final double rain; // 0..1 (cường độ)
  final double loop; // 0..1 (lặp 4 giây)
  final double mascotTop;
  final double mascotH;

  _WeatherPainter({
    required this.rainbow,
    required this.rain,
    required this.loop,
    required this.mascotTop,
    required this.mascotH,
  });

  static const _bands = [
    Color(0xFFEF5350),
    Color(0xFFFFA726),
    Color(0xFFFFEE58),
    Color(0xFF66BB6A),
    Color(0xFF29B6F6),
    Color(0xFF7E57C2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;

    // Cầu vồng: nửa vòng tròn phía sau Mây
    if (rainbow > 0) {
      final center = Offset(cx, mascotTop + mascotH * 0.75);
      final stroke = mascotH * 0.07;
      final outer = mascotH * 0.95;
      for (var i = 0; i < _bands.length; i++) {
        final r = outer - i * stroke;
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: r),
          math.pi,
          math.pi * rainbow,
          false,
          Paint()
            ..color = _bands[i].withValues(alpha: 0.85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke,
        );
      }
    }

    // Mưa: 8 hạt rơi từ bụng Mây
    if (rain > 0) {
      final y0 = mascotTop + mascotH * 0.9;
      final len = math.min(size.height - y0, mascotH * 0.9);
      final drop = Paint()
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 8; i++) {
        final phase = (loop * 2 + i * 0.37) % 1.0;
        final x = cx + (i - 3.5) * size.width * 0.055;
        final y = y0 + phase * len;
        drop.color = Color.fromRGBO(190, 230, 255, rain * (1 - phase));
        canvas.drawLine(Offset(x, y), Offset(x - 2, y + 12), drop);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WeatherPainter old) =>
      old.rainbow != rainbow ||
          old.rain != rain ||
          old.loop != loop ||
          old.mascotTop != mascotTop ||
          old.mascotH != mascotH;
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