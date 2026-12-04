import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Video hoạt hình "Chào hỏi cùng Mây" (16 giây) – vẽ hoàn toàn bằng code.
/// Có đọc tiếng Nhật bằng flutter_tts khi mỗi câu hiện ra.
///
/// Cách dùng:
///   Navigator.push(context,
///     MaterialPageRoute(builder: (_) => const GreetingVideoScreen()));

class _Beat {
  final double start; // giây bắt đầu
  final double end; // giây kết thúc
  final String jp;
  final String romaji;
  final String vi;
  const _Beat(this.start, this.end, this.jp, this.romaji, this.vi);
}

const double _totalSeconds = 16.0;

// Kịch bản: mỗi "nhịp" là một câu hiện ra, Mây mở miệng "nói" trong lúc chữ hiện.
const List<_Beat> _beats = [
  _Beat(2, 5, 'こんにちは！', 'Konnichiwa!', 'Xin chào!'),
  _Beat(5, 8, 'はじめまして', 'Hajimemashite', 'Rất vui được gặp bạn'),
  _Beat(8, 11, 'わたしは くもです', 'Watashi wa kumo desu', 'Mình là Mây (kumo = mây)'),
  _Beat(11, 14, 'いっしょに べんきょう しましょう', 'Issho ni benkyō shimashō', 'Cùng học nhé!'),
  _Beat(14, 16, 'またね！', 'Mata ne!', 'Hẹn gặp lại!'),
];

class GreetingVideoScreen extends StatefulWidget {
  const GreetingVideoScreen({super.key});

  @override
  State<GreetingVideoScreen> createState() => _GreetingVideoScreenState();
}

class _GreetingVideoScreenState extends State<GreetingVideoScreen>
    with TickerProviderStateMixin {
  late final AnimationController _timeline; // chạy 1 lần 16 giây
  late final AnimationController _loop; // lặp 4 giây: bay lơ lửng + chớp mắt

  final FlutterTts _tts = FlutterTts();
  int _spokenIndex = -1; // câu đã đọc gần nhất

  Future<void> _initTts() async {
    await _tts.setLanguage('ja-JP');
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.2);
  }

  void _onTick() {
    final t = _timeline.value * _totalSeconds;
    final i = _beats.indexWhere((b) => t >= b.start && t < b.end);
    if (i != -1 && i != _spokenIndex) {
      _spokenIndex = i;
      _tts.stop();
      _tts.speak(_beats[i].jp);
    }
  }

  @override
  void initState() {
    super.initState();
    _timeline = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..forward();
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _initTts();
    _timeline.addListener(_onTick);
  }

  @override
  void dispose() {
    _timeline.removeListener(_onTick);
    _tts.stop();
    _timeline.dispose();
    _loop.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_timeline.isCompleted) {
      _spokenIndex = -1; // xem lại thì đọc lại từ đầu
      _timeline.forward(from: 0);
    } else if (_timeline.isAnimating) {
      _timeline.stop();
      _loop.stop();
      _tts.stop();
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
            colors: [Color(0xFF3BA0F5), Color(0xFF1565C0), Color(0xFF0A3A7A)],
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
              final bob = math.sin(_loop.value * 2 * math.pi) * 12;
              final tilt = math.sin(_loop.value * 2 * math.pi) * 0.03;

              // --- Chớp mắt (hai lần mỗi 4 giây) ---
              final ls = _loop.value * 4;
              double blink = 1;
              for (final c in const [1.2, 3.0]) {
                final d = (ls - c).abs();
                if (d < 0.1) blink = d / 0.1; // 0 = nhắm, 1 = mở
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
                                painter: _CloudPainter(blink: blink, mouth: mouth),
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
              'Chào hỏi cùng Mây',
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
      final reveal = ((t - beat.start) / math.min(1.4, dur * 0.6)).clamp(0.0, 1.0);
      final chars = (beat.jp.length * reveal).ceil();
      // Romaji rồi nghĩa tiếng Việt hiện sau (mờ dần)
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
              fontSize: 30,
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

/// Vẽ Mây: thân mây + mắt (chớp được) + má hồng + miệng (mở khi "nói").
class _CloudPainter extends CustomPainter {
  final double blink; // 0..1 (1 = mở mắt)
  final double mouth; // 0..1 (0 = ngậm miệng cười)

  _CloudPainter({required this.blink, required this.mouth});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Thân mây = nhiều hình tròn chồng lên nhau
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
  bool shouldRepaint(covariant _CloudPainter old) =>
      old.blink != blink || old.mouth != mouth;
}