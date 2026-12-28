import 'package:flutter/material.dart';

/// Original illustrated "Operator" character, drawn with CustomPaint (no image assets).
class Operator extends StatelessWidget {
  final Color color;
  final int variant; // 1 hood, 2 helmet, 3 beanie
  final double height;
  final bool backdrop;
  const Operator({super.key, this.color = const Color(0xFFFF4D94), this.variant = 1, this.height = 160, this.backdrop = true});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: height * 0.95,
        height: height,
        child: CustomPaint(painter: _OpPainter(color, variant, backdrop)),
      );
}

class _OpPainter extends CustomPainter {
  final Color color;
  final int variant;
  final bool backdrop;
  _OpPainter(this.color, this.variant, this.backdrop);

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    if (backdrop) {
      final a = Paint()..color = color.withOpacity(0.30);
      final b = Paint()..color = const Color(0xFF8B5CF6).withOpacity(0.35);
      c.drawCircle(Offset(w * .5, h * .45), w * .42, Paint()..color = color.withOpacity(0.14));
      c.drawPath(Path()..moveTo(0, h * .75)..lineTo(w * .28, h * .25)..lineTo(w * .36, h * .9)..close(), a);
      c.drawPath(Path()..moveTo(w, h * .15)..lineTo(w * .78, h * .8)..lineTo(w * .66, h * .3)..close(), b);
    }
    // shoulders / body
    final body = Path()
      ..moveTo(w * .06, h)
      ..quadraticBezierTo(w * .08, h * .68, w * .5, h * .66)
      ..quadraticBezierTo(w * .92, h * .68, w * .94, h)
      ..close();
    c.drawPath(
      body,
      Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3A237A), Color(0xFF1A0C3D)]).createShader(Rect.fromLTWH(0, h * .6, w, h * .4)),
    );
    c.drawPath(body, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = color.withOpacity(0.7));
    c.drawLine(Offset(w * .5, h * .72), Offset(w * .5, h), Paint()..color = color.withOpacity(0.6)..strokeWidth = 2);

    final skin = Paint()..color = const Color(0xFF05020D);
    final shell = Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF5B3FB0), const Color(0xFF2B1766)]).createShader(Rect.fromLTWH(0, 0, w, h));
    final rim = Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = color;

    if (variant == 2) {
      final head = RRect.fromRectAndRadius(Rect.fromLTWH(w * .28, h * .2, w * .44, h * .5), Radius.circular(w * .2));
      c.drawRRect(head, shell);
      c.drawRRect(head, rim);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * .32, h * .38, w * .36, h * .14), Radius.circular(8)), skin);
      _glow(c, Offset(w * .5, h * .45), w * .32);
    } else if (variant == 3) {
      final face = RRect.fromRectAndRadius(Rect.fromLTWH(w * .3, h * .3, w * .4, h * .4), Radius.circular(w * .12));
      c.drawRRect(face, skin);
      final dome = Path()
        ..moveTo(w * .27, h * .42)
        ..quadraticBezierTo(w * .5, h * .02, w * .73, h * .42)
        ..close();
      c.drawPath(dome, shell);
      c.drawPath(dome, rim);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * .25, h * .38, w * .5, h * .08), const Radius.circular(6)), Paint()..color = color);
      _glow(c, Offset(w * .5, h * .54), w * .3);
    } else {
      final hood = Path()
        ..moveTo(w * .24, h * .72)
        ..cubicTo(w * .18, h * .1, w * .82, h * .1, w * .76, h * .72)
        ..close();
      c.drawPath(hood, shell);
      c.drawPath(hood, rim);
      c.drawOval(Rect.fromLTWH(w * .33, h * .3, w * .34, h * .38), skin);
      _glow(c, Offset(w * .5, h * .48), w * .3);
    }
  }

  void _glow(Canvas c, Offset center, double span) {
    final glow = Paint()..color = Colors.white..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final eye = Paint()..color = Colors.white;
    for (final dx in [-span * .28, span * .28]) {
      final r = Rect.fromCenter(center: Offset(center.dx + dx, center.dy), width: span * .26, height: span * .1);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), glow);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), eye);
    }
  }

  @override
  bool shouldRepaint(covariant _OpPainter old) => old.color != color || old.variant != variant || old.backdrop != backdrop;
}

/// Simple original scene art for the three game genres (no logos / no game assets).
class GameScene extends StatelessWidget {
  final String game; // BGMI | FREE_FIRE | COD_MOBILE
  final double height;
  const GameScene({super.key, required this.game, this.height = 150});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: ClipRRect(borderRadius: BorderRadius.circular(18), child: CustomPaint(painter: _ScenePainter(game))),
      );
}

class _ScenePainter extends CustomPainter {
  final String game;
  _ScenePainter(this.game);

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final colors = game == 'FREE_FIRE'
        ? [const Color(0xFF3A1170), const Color(0xFFC2377A), const Color(0xFFFFA24D)]
        : game == 'COD_MOBILE'
            ? [const Color(0xFF06233A), const Color(0xFF0F4C68), const Color(0xFF1A7A8A)]
            : [const Color(0xFF2B1070), const Color(0xFF8A2A8F), const Color(0xFFFF6AA8)];
    c.drawRect(Offset.zero & s, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors).createShader(Offset.zero & s));

    if (game == 'COD_MOBILE') {
      final line = Paint()..color = const Color(0xFF22D3EE).withOpacity(0.15)..style = PaintingStyle.stroke;
      for (double x = 0; x < w; x += 26) { c.drawLine(Offset(x, 0), Offset(x - 30, h), line); }
      final mid = Offset(w * .5, h * .48);
      final r = h * .36;
      c.drawCircle(mid, r, Paint()..color = Colors.black.withOpacity(0.25));
      c.drawCircle(mid, r, Paint()..color = const Color(0xFF22D3EE)..style = PaintingStyle.stroke..strokeWidth = 3);
      final cross = Paint()..color = Colors.white70..strokeWidth = 1.4;
      c.drawLine(Offset(mid.dx, mid.dy - r), Offset(mid.dx, mid.dy + r), cross);
      c.drawLine(Offset(mid.dx - r, mid.dy), Offset(mid.dx + r, mid.dy), cross);
      c.drawCircle(mid, 5, Paint()..color = const Color(0xFFFF4D94)..style = PaintingStyle.stroke..strokeWidth = 1.6);
      return;
    }
    if (game == 'FREE_FIRE') {
      c.drawCircle(Offset(w * .3, h * .62), h * .26, Paint()..color = const Color(0xFFFFE2B0).withOpacity(0.6));
      final b = Paint()..color = const Color(0xFF1D0A3D);
      final rects = [[.0, .56, .14, .44], [.16, .46, .12, .54], [.3, .64, .16, .36], [.55, .5, .12, .5], [.7, .66, .14, .34], [.86, .52, .14, .48]];
      for (final r in rects) { c.drawRect(Rect.fromLTWH(w * r[0], h * r[1], w * r[2], h * r[3]), b); }
      final t = Offset(w * .82, h * .22);
      c.drawCircle(t, h * .16, Paint()..color = Colors.black.withOpacity(0.35));
      c.drawCircle(t, h * .16, Paint()..color = const Color(0xFFFFD166)..style = PaintingStyle.stroke..strokeWidth = 3);
      return;
    }
    // BGMI
    c.drawCircle(Offset(w * .82, h * .26), h * .16, Paint()..color = const Color(0xFFFFD1E6).withOpacity(0.35));
    final land = Path()..moveTo(0, h * .78)..quadraticBezierTo(w * .25, h * .55, w * .5, h * .72)..quadraticBezierTo(w * .75, h * .58, w, h * .74)..lineTo(w, h)..lineTo(0, h)..close();
    c.drawPath(land, Paint()..color = const Color(0xFF1A0C3D));
    final zone = Rect.fromCenter(center: Offset(w * .5, h * .86), width: w * .7, height: h * .22);
    c.drawOval(zone, Paint()..color = const Color(0xFFFF4D94).withOpacity(0.2));
    c.drawOval(zone, Paint()..color = const Color(0xFFFF4D94)..style = PaintingStyle.stroke..strokeWidth = 1.6);
    void chute(double x, double y, double sc, Color col) {
      final p = Path()..moveTo(x - 22 * sc, y)..quadraticBezierTo(x, y - 30 * sc, x + 22 * sc, y)..quadraticBezierTo(x + 11 * sc, y - 5 * sc, x, y)..quadraticBezierTo(x - 11 * sc, y - 5 * sc, x - 22 * sc, y);
      c.drawPath(p, Paint()..color = col);
      c.drawLine(Offset(x - 22 * sc, y), Offset(x, y + 26 * sc), Paint()..color = Colors.white54);
      c.drawLine(Offset(x + 22 * sc, y), Offset(x, y + 26 * sc), Paint()..color = Colors.white54);
    }
    chute(w * .3, h * .36, 1.0, const Color(0xFFFF4D94));
    chute(w * .56, h * .26, .75, const Color(0xFF8B5CF6));
    chute(w * .72, h * .46, .85, const Color(0xFF22D3EE));
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => old.game != game;
}