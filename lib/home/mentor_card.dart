
import 'package:flutter/material.dart';
import '../mainmenu/main_menu.dart';

class MentorCard extends StatelessWidget {
  const MentorCard({super.key});

  static const Color primary = Color(0xFF159A86);
  static const Color dark = Color(0xFF123E3A);
  static const Color muted = Color(0xFF758883);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE1F0EB),
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.09),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildBody(context),
          ],
        ),
      ),
    );
  }

  // PREMIUM ARTISTIC HEADER
  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 340;
        final tiny = constraints.maxWidth < 280;

        final height = tiny ? 75.0 : compact ? 80.0 : 88.0;
        final artWidth = tiny ? 85.0 : compact ? 105.0 : 122.0;

        return SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF103F42),
                        Color(0xFF087C70),
                        Color(0xFF159A86),
                      ],
                    ),
                  ),
                ),
              ),

              // Decorative ring
              Positioned(
                top: -55,
                right: -30,
                child: Container(
                  width: 155,
                  height: 155,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                  ),
                ),
              ),

              // Soft circular glow
              Positioned(
                bottom: -55,
                right: 23,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
              ),

              // CAREER ROADMAP ART - NO PERSON
              Positioned(
                right: 3,
                bottom: 0,
                child: CustomPaint(
                  size: Size(artWidth, height),
                  painter: const _CareerGuidancePainter(),
                ),
              ),

              // Header title
              Positioned(
                top: 0,
                bottom: 0,
                left: 13,
                right: artWidth + 3,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 11,
                              color: Color(0xFFFFD787),
                            ),
                            SizedBox(width: 5),
                            Text(
                              "EXPERT GUIDANCE",
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: Color(0xFFD7FFF4),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 5),

                        Text(
                          "Meet Your Mentor",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: Colors.white,
                          ),
                        ),

                        SizedBox(height: 4),

                        Text(
                          "Your future, made clearer.",
                          style: TextStyle(
                            fontSize: 9.5,
                            color: Color(0xFFD5F4EA),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // COMPACT RESPONSIVE BODY
  Widget _buildBody(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.explore_rounded,
                size: 16,
                color: primary,
              ),
              SizedBox(width: 7),
              Expanded(
                child: Text(
                  "Confused about your career or next step?",
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.3,
                    fontWeight: FontWeight.w800,
                    color: dark,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          const Text(
            "Get personalized guidance for college choices, "
                "admissions and career decisions.",
            style: TextStyle(
              fontSize: 10.5,
              height: 1.4,
              color: muted,
            ),
          ),

          const SizedBox(height: 12),

          // RESPONSIVE FEATURES
          LayoutBuilder(
            builder: (context, constraints) {
              final tiny = constraints.maxWidth < 250;

              return Row(
                children: [
                  Expanded(
                    child: _MentorFeature(
                      icon: Icons.support_agent_rounded,
                      title: tiny
                          ? "1:1 Advice"
                          : "1:1 Guidance",
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: _MentorFeature(
                      icon: Icons.question_answer_rounded,
                      title: tiny
                          ? "Doubt Help"
                          : "Clear Your Doubts",
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 12),

          _buildButton(context),
        ],
      ),
    );
  }

  // GRADIENT BOOKING BUTTON
  Widget _buildButton(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 41),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF08766D),
            Color(0xFF159A86),
            Color(0xFF19B79C),
          ],
        ),
        borderRadius: BorderRadius.circular(11),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.20),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const MainMenu(
                  initialIndex: 3,
                ),
              ),
            );
          },
          child: const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 8,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  size: 17,
                  color: Colors.white,
                ),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    "Book Your 1:1 Meeting",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: 7),
                CircleAvatar(
                  radius: 13,
                  backgroundColor: Color(0x33FFFFFF),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// SMALL FEATURE TILE
class _MentorFeature extends StatelessWidget {
  final IconData icon;
  final String title;

  const _MentorFeature({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 130;

        return Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 5 : 7,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF1FAF6),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: const Color(0xFFDEF0E8),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: compact ? 21 : 24,
                height: compact ? 21 : 24,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDF4EB),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(
                  icon,
                  size: compact ? 13 : 15,
                  color: const Color(0xFF159A86),
                ),
              ),
              SizedBox(width: compact ? 4 : 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 9 : 10,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF326258),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// =============================================
// CUSTOM CAREER GUIDANCE ARTWORK
// Roadmap + Chat Bubble + Golden Goal Star
// Absolutely NO PERSON Illustration
// =============================================

class _CareerGuidancePainter extends CustomPainter {
  const _CareerGuidancePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / 125,
      size.height / 90,
    );

    // Background halo
    canvas.drawCircle(
      const Offset(71, 50),
      43,
      Paint()..color = const Color(0x1FFFFFFF),
    );

    // Glass card shadow
    final panel = RRect.fromRectAndRadius(
      const Rect.fromLTWH(25, 17, 94, 67),
      const Radius.circular(12),
    );

    canvas.drawRRect(
      panel.shift(const Offset(0, 3)),
      Paint()
        ..color = const Color(0x25000000)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          5,
        ),
    );

    // White glass panel
    canvas.drawRRect(
      panel,
      Paint()..color = const Color(0xFFF0FFFA),
    );

    canvas.drawRRect(
      panel,
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Top decorative mini dots
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(37 + i * 8.0, 29),
        2,
        Paint()
          ..color = i == 0
              ? const Color(0xFF159A86)
              : const Color(0xFFB9E8DB),
      );
    }

    // Mini heading lines
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(72, 26, 32, 3),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFB3D9CF),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(72, 32, 22, 2.5),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFD0E9E0),
    );

    // Curved career roadmap
    final road = Path()
      ..moveTo(39, 67)
      ..cubicTo(50, 74, 55, 48, 69, 56)
      ..cubicTo(82, 63, 84, 43, 102, 43);

    canvas.drawPath(
      road,
      Paint()
        ..color = const Color(0xFF159A86)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Road starting point
    canvas.drawCircle(
      const Offset(39, 67),
      5.5,
      Paint()..color = const Color(0xFFD5F4E9),
    );

    canvas.drawCircle(
      const Offset(39, 67),
      3,
      Paint()..color = const Color(0xFF159A86),
    );

    // Middle milestone
    canvas.drawCircle(
      const Offset(69, 56),
      5.5,
      Paint()..color = Colors.white,
    );

    canvas.drawCircle(
      const Offset(69, 56),
      4.5,
      Paint()
        ..color = const Color(0xFF159A86)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );

    // Golden goal circle
    canvas.drawCircle(
      const Offset(102, 43),
      11,
      Paint()..color = const Color(0xFFFFE6A2),
    );

    // Golden goal star
    final star = Path();
    const cx = 102.0;
    const cy = 43.0;
    const outer = 7.0;
    const inner = 3.2;

    for (int i = 0; i < 10; i++) {
      final angle = (i * 36.0 - 90.0) * 3.14159265 / 180;
      final radius = i.isEven ? outer : inner;
      final x = cx + radius * _cos(angle);
      final y = cy + radius * _sin(angle);

      if (i == 0) {
        star.moveTo(x, y);
      } else {
        star.lineTo(x, y);
      }
    }
    star.close();

    canvas.drawPath(
      star,
      Paint()..color = const Color(0xFFE5A428),
    );

    // Floating chat bubble
    final bubble = RRect.fromRectAndRadius(
      const Rect.fromLTWH(3, 13, 35, 28),
      const Radius.circular(9),
    );

    canvas.drawRRect(
      bubble,
      Paint()..color = Colors.white,
    );

    // Speech bubble tail
    final tail = Path()
      ..moveTo(26, 38)
      ..lineTo(30, 46)
      ..lineTo(31, 38)
      ..close();

    canvas.drawPath(
      tail,
      Paint()..color = Colors.white,
    );

    // Chat dots
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(13 + i * 7.0, 27),
        2.4,
        Paint()
          ..color = i == 1
              ? const Color(0xFF159A86)
              : const Color(0xFF75CEB9),
      );
    }

    // Gold sparkle
    final sparkle = Paint()
      ..color = const Color(0xFFFFD783)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      const Offset(114, 6),
      const Offset(114, 16),
      sparkle,
    );

    canvas.drawLine(
      const Offset(109, 11),
      const Offset(119, 11),
      sparkle,
    );

    canvas.restore();
  }

  double _cos(double x) {
    return _approxCos(x);
  }

  double _sin(double x) {
    return _approxCos(x - 3.141592653589793 / 2);
  }

  double _approxCos(double x) {
    // Taylor series, accurate for the small angles used here.
    const pi = 3.141592653589793;
    while (x > pi) {
      x -= 2 * pi;
    }
    while (x < -pi) {
      x += 2 * pi;
    }
    final x2 = x * x;


    return 1 -
        x2 / 2 +
        x2 * x2 / 24 -
        x2 * x2 * x2 / 720 +
        x2 * x2 * x2 * x2 / 40320 -
        x2 * x2 * x2 * x2 * x2 / 3628800;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
