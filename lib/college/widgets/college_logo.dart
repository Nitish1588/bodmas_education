import 'package:flutter/material.dart';

class CollegeLogo extends StatelessWidget {
  final String shortName;
  final String colorName;
  final double size;

  const CollegeLogo({
    super.key,
    required this.shortName,
    required this.colorName,
    this.size = 76,
  });

  Color get primaryColor {
    switch (colorName) {
      case 'green':
        return const Color(0xFF2E7D5B);

      case 'orange':
        return const Color(0xFFE67E22);

      case 'blue':
        return const Color(0xFF2878B5);

      case 'purple':
        return const Color(0xFF7651A9);

      case 'red':
        return const Color(0xFFC94C4C);

      case 'gold':
        return const Color(0xFFC59B35);

      default:
        return const Color(0xFF4CAF50);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'college-logo-$shortName',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [primaryColor, primaryColor.withOpacity(.70)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(.20),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Text(
            shortName,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: size * .20,
              fontWeight: FontWeight.w900,
              letterSpacing: .5,
            ),
          ),
        ),
      ),
    );
  }
}
