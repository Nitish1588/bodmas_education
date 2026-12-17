
import 'package:flutter/material.dart';
import '../cutoff/cut_off.dart';

class HomeCutoffCard extends StatelessWidget {
  const HomeCutoffCard({super.key});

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

  // ========================================
  // ARTISTIC GREEN HEADER
  // ========================================

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 340;
        final headerHeight = compact ? 79.0 : 88.0;
        final artWidth = compact ? 105.0 : 124.0;

        return SizedBox(
          height: headerHeight,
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

              // Background rings
              Positioned(
                right: -35,
                top: -65,
                child: Container(
                  height: 165,
                  width: 165,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(
                        alpha: 0.15,
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                right: 20,
                bottom: -65,
                child: Container(
                  height: 130,
                  width: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(
                      alpha: 0.06,
                    ),
                  ),
                ),
              ),

              // Custom cutoff chart artwork
              Positioned(
                right: 3,
                bottom: 0,
                child: CustomPaint(
                  size: Size(artWidth, headerHeight),
                  painter: const _CutoffArtPainter(),
                ),
              ),

              // Header content
              Positioned(
                left: 14,
                top: 0,
                bottom: 0,
                right: artWidth + 3,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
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
                              "CUTOFF INSIGHTS",
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                                color: Color(0xFFD7FFF4),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 5),

                        Text(
                          "Check Your Cutoff",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.4,
                          ),
                        ),

                        SizedBox(height: 4),

                        Text(
                          "Know where you stand",
                          style: TextStyle(
                            fontSize: 10,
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

  // ========================================
  // COMPACT RESPONSIVE BODY
  // ========================================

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
                Icons.track_changes_rounded,
                size: 16,
                color: primary,
              ),
              SizedBox(width: 7),
              Expanded(
                child: Text(
                  "Is your score enough for your dream college?",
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
            "Compare previous year cutoffs and explore "
                "colleges based on your score or rank.",
            style: TextStyle(
              fontSize: 10.5,
              height: 1.4,
              color: muted,
            ),
          ),

          const SizedBox(height: 12),

          // Feature cards
          const Row(
            children: [
              Expanded(
                child: _CutoffFeature(
                  icon: Icons.location_on_rounded,
                  title: "State Wise",
                ),
              ),
              SizedBox(width: 7),
              Expanded(
                child: _CutoffFeature(
                  icon: Icons.school_rounded,
                  title: "College Wise",
                ),
              ),
              SizedBox(width: 7),
              Expanded(
                child: _CutoffFeature(
                  icon: Icons.layers_rounded,
                  title: "Round Wise",
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Button
          _buildButton(context),
        ],
      ),
    );
  }

  // ========================================
  // PREMIUM GREEN BUTTON
  // ========================================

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
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CutOffScreen(),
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
                  Icons.insights_rounded,
                  size: 17,
                  color: Colors.white,
                ),

                SizedBox(width: 9),

                Expanded(
                  child: Text(
                    "Explore College Cutoffs",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),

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

// ========================================
// RESPONSIVE FEATURE CARDS
// ========================================

class _CutoffFeature extends StatelessWidget {
  final IconData icon;
  final String title;

  const _CutoffFeature({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 95;

        return Container(
          constraints: const BoxConstraints(
            minHeight: 49,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF1FAF6),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFFDEF0E8),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: compact ? 23 : 25,
                height: compact ? 23 : 25,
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

              const SizedBox(height: 5),

              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: compact ? 9 : 10,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF326258),
                  height: 1.15,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ========================================
// CUSTOM ARTISTIC ANALYTICS ILLUSTRATION
// NO PERSON - NO IMAGE ASSET
// ========================================

class _CutoffArtPainter extends CustomPainter {
  const _CutoffArtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    canvas.scale(
      size.width / 125,
      size.height / 90,
    );

    // Background soft glow
    canvas.drawCircle(
      const Offset(70, 49),
      43,
      Paint()..color = const Color(0x1FFFFFFF),
    );

    // Chart shadow
    final chart = RRect.fromRectAndRadius(
      const Rect.fromLTWH(10, 15, 105, 66),
      const Radius.circular(12),
    );

    canvas.drawRRect(
      chart.shift(const Offset(0, 3)),
      Paint()
        ..color = const Color(0x22000000)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          5,
        ),
    );

    // Glass chart panel
    canvas.drawRRect(
      chart,
      Paint()..color = const Color(0x70FFFFFF),
    );

    canvas.drawRRect(
      chart,
      Paint()
        ..color = const Color(0xBBFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );

    // Grid
    final grid = Paint()
      ..color = const Color(0x50FFFFFF)
      ..strokeWidth = 0.8;

    for (final y in [35.0, 49.0, 64.0]) {
      canvas.drawLine(
        Offset(19, y),
        Offset(106, y),
        grid,
      );
    }

    // Chart bars
    final bars = [
      const Rect.fromLTWH(23, 54, 12, 18),
      const Rect.fromLTWH(42, 44, 12, 28),
      const Rect.fromLTWH(61, 35, 12, 37),
      const Rect.fromLTWH(80, 25, 12, 47),
    ];

    for (final rect in bars) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect,
          const Radius.circular(3),
        ),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFCCFFF4),
              Color(0xFF38CDB0),
              Color(0xFF079B84),
            ],
          ).createShader(rect),
      );
    }

    // Rising trend line
    final line = Path()
      ..moveTo(29, 49)
      ..lineTo(48, 40)
      ..lineTo(67, 30)
      ..lineTo(86, 20);

    canvas.drawPath(
      line,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    // Points on trend
    for (final point in [
      const Offset(29, 49),
      const Offset(48, 40),
      const Offset(67, 30),
      const Offset(86, 20),
    ]) {
      canvas.drawCircle(
        point,
        2.4,
        Paint()..color = Colors.white,
      );

      canvas.drawCircle(
        point,
        1.2,
        Paint()..color = const Color(0xFF159A86),
      );
    }

    // Golden floating arrow badge
    canvas.drawCircle(
      const Offset(105, 15),
      12,
      Paint()..color = const Color(0xFFFFD88E),
    );

    final arrow = Path()
      ..moveTo(100, 19)
      ..lineTo(109, 10)
      ..moveTo(103, 10)
      ..lineTo(109, 10)
      ..lineTo(109, 16);

    canvas.drawPath(
      arrow,
      Paint()
        ..color = const Color(0xFF84611B)
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    // Sparkle
    final sparkle = Paint()
      ..color = const Color(0xFFFFDA8B)
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      const Offset(7, 6),
      const Offset(7, 14),
      sparkle,
    );

    canvas.drawLine(
      const Offset(3, 10),
      const Offset(11, 10),
      sparkle,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
