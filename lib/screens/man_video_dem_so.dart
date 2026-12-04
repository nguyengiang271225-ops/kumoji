import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Video hoạt hình "Bài hát đếm số" (21 giây) – vẽ hoàn toàn bằng code.
/// Mây nhún nhảy theo nhịp, đếm 1 đến 10 bằng tiếng Nhật, nốt nhạc bay lên.
///
/// Cách dùng:
///   Navigator.push(context,
///     MaterialPageRoute(builder: (_) => const CountingVideoScreen()));

class _Beat {
  final double start;
  final double end;
  final String jp;
  final String romaji;
  final String vi;
  final String digit; // chữ số lớn (rỗng nếu không phải nhịp đếm)
  final String kanji;
  const _Beat(this.start, this.end, this.jp, this.romaji, this.vi, this.digit, this.kanji);
}

const double _totalSeconds = 21.0;

// 10 nhịp đếm (mỗi nhịp 1.7 giây) + câu khen cuối video
const List<_Beat> _beats = [
  _Beat(2.0, 3.7, 'いち', 'ichi', 'Một', '1', '一'),
  _Beat(3.7, 5.4, 'に', 'ni', 'Hai', '2', '二'),
  _Beat(5.4, 7.1, 'さん', 'san', 'Ba', '3', '三'),
  _Beat(7.1, 8.8, 'よん', 'yon', 'Bốn', '4', '四'),
  _Beat(8.8, 10.5, 'ご', 'go', 'Năm', '5', '五'),
  _Beat(10.5, 12.2, 'ろく', 'roku', 'Sáu', '6', '六'),
  _Beat(12.2, 13.9, 'なな', 'nana', 'Bảy', '7', '七'),
  _Beat(13.9, 15.6, 'はち', 'hachi', 'Tám', '8', '八'),
  _Beat(15.6, 17.3, 'きゅう', 'kyū', 'Chín', '9', '九'),
  _Beat(17.3, 19.0, 'じゅう', 'jū', 'Mười', '10', '十'),
  _Beat(19.0, 21.0, 'じょうず！', 'Jōzu!', 'Giỏi lắm!', '', ''),
];

const int _soNhip = 10; // số nhịp đếm

class CountingVideoScreen extends StatefulWidget {
  const CountingVideoScreen({super.key});

  @override
  State<CountingVideoScreen> createState() => _CountingVideoScreenState();
}

class _CountingVideoScreenState extends State<CountingVideoScreen>
    with TickerProviderStateMixin {
  late final AnimationController _timeline; // chạy 1 lần 21 giây
  late final AnimationController _loop; // lặp 4 giây: lơ lửng, chớp mắt, nốt nhạc

  @override
  void initState() {
    super.initState();
    _timeline = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 21),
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

  int _beatIndex(double t) {
    for (var i = 0; i < _beats.length; i++) {
      if (t >= _beats[i].start && t < _beats[i].end) return i;
    }
    return -1;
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
            colors: [Color(0xFF26C6DA), Color(0xFF00ACC1), Color(0xFF00695C)],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: Listenable.merge([_timeline, _loop]),
            builder: (context, _) {
              final t = _timeline.value * _totalSeconds;
              final idx = _beatIndex(t);
              final beat = idx >= 0 ? _beats[idx] : null;

              // --- Mây bay vào trong 2 giây đầu ---
              final enter = Curves.easeOutBack.transform((t / 2).clamp(0.0, 1.0));
              final dx = (1 - enter) * -320;
              var bob = math.sin(_loop.value * 2 * math.pi) * 6;
              var tilt = 0.0;

              // --- Nhún nhảy theo từng nhịp ---
              double since = 0;
              if (beat != null) {
                since = t - beat.start;
                final jump = math.sin(math.pi * (since / 0.5).clamp(0.0, 1.0));
                final big = idx == _beats.length - 1 ? 1.6 : 1.0; // câu cuối nhảy cao hơn
                bob -= jump * 22 * big;
                tilt = (idx.isEven ? 1 : -1) * 0.06 * jump;
              }

              // --- Chớp mắt ---
              final ls = _loop.value * 4;
              double blink = 1;
              for (final c in const [1.2, 3.0]) {
                final d = (ls - c).abs();
                if (d < 0.1) blink = d / 0.1;
              }

              // --- Mở miệng "hát" ở đầu mỗi nhịp ---
              double mouth = 0;
              if (beat != null && since < 1.1) {
                mouth = 0.4 + 0.6 * math.sin(t * 14).abs();
              }

              // Số nhịp đếm đã đi qua (để thắp sáng các chấm)
              final reached = _beats
                  .take(_soNhip)
                  .where((b) => t >= b.start)
                  .length;

              // Thẻ số lớn nảy lên ở đầu mỗi nhịp
              final badgePop = (beat != null && beat.digit.isNotEmpty)
                  ? Curves.easeOutBack.transform((since / 0.35).clamp(0.0, 1.0))
                  : 0.0;

              // Nốt nhạc hiện dần khi bắt đầu hát
              final noteFade = ((t - 1.5) / 1.0).clamp(0.0, 1.0);

              return Column(
                children: [
                  _buildHeader(context),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final h = box.maxHeight;
                        final mH = (h * 0.38).clamp(110.0, 175.0);
                        final mW = mH * 4 / 3;
                        final mTop = h * 0.30;
                        return Stack(
                          children: [
                            // Nốt nhạc bay lên
                            for (var k = 0; k < 4; k++)
                              _floatingNote(k, noteFade),
                            // Thẻ số lớn
                            if (badgePop > 0)
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: Transform.scale(
                                    scale: badgePop,
                                    child: _badge(beat!),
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
                            // Hàng 10 chấm đếm
                            Positioned(
                              bottom: 8,
                              left: 0,
                              right: 0,
                              child: _dots(t >= 19.0 ? _soNhip : reached),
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

  Widget _floatingNote(int k, double fade) {
    const xs = [-0.85, -0.45, 0.5, 0.88];
    final phase = (_loop.value + k * 0.25) % 1.0;
    return Align(
      alignment: Alignment(xs[k], 0.9 - 1.9 * phase),
      child: Opacity(
        opacity: (math.sin(math.pi * phase) * fade).clamp(0.0, 1.0),
        child: Icon(
          k.isEven ? Icons.music_note : Icons.queue_music,
          color: Colors.white,
          size: 28 + (k % 2) * 6,
        ),
      ),
    );
  }

  Widget _badge(_Beat b) {
    return Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFFD54F), width: 5),
        boxShadow: const [
          BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.25), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            b.digit,
            style: const TextStyle(
              fontSize: 38,
              height: 1.0,
              fontWeight: FontWeight.w900,
              color: Color(0xFF00695C),
            ),
          ),
          Text(
            b.kanji,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF00838F)),
          ),
        ],
      ),
    );
  }

  Widget _dots(int reached) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 1; i <= _soNhip; i++)
          Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i <= reached
                  ? const Color(0xFFFFD54F)
                  : const Color.fromRGBO(255, 255, 255, 0.3),
            ),
            child: Text(
              '$i',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: i <= reached ? const Color(0xFF00695C) : Colors.white,
              ),
            ),
          ),
      ],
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
              'Bài hát đếm số',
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
        t >= _totalSeconds ? 'Hết rồi! Bấm ▶ để xem lại' : '🎵 ...',
        key: ValueKey(t >= _totalSeconds ? 'end' : 'wait'),
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF00695C),
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      );
    } else {
      // Mỗi nhịp chỉ 1.7 giây nên chữ hiện nhanh hơn các video khác
      final reveal = ((t - beat.start) / 0.4).clamp(0.0, 1.0);
      final chars = (beat.jp.length * reveal).ceil();
      final romajiOpacity = ((t - beat.start - 0.3) / 0.3).clamp(0.0, 1.0);
      final viOpacity = ((t - beat.start - 0.6) / 0.3).clamp(0.0, 1.0);

      content = Column(
        key: ValueKey(beat.start),
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            beat.jp.substring(0, chars),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF00695C),
              fontSize: 34,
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
                color: Color(0xFF00838F),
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
          duration: const Duration(milliseconds: 150),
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

/// Vẽ Mây: thân mây + mắt (chớp được) + má hồng + miệng (mở khi "hát").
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

    canvas.drawShadow(cloud, const Color(0xFF004D40), 10, false);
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