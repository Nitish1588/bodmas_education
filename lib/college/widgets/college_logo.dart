import 'package:flutter/material.dart';

class CollegeLogo extends StatelessWidget {
  final String imageUrl;
  final String title;
  final double size;
  final double radius;

  const CollegeLogo({
    super.key,
    required this.imageUrl,
    required this.title,
    this.size = 76,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'college-image-$title',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          width: size,
          height: size,
          color: const Color(0xFFF0F3F1),
          child: imageUrl.isEmpty
              ? _fallback()
              : Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return _fallback();
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    }

                    return _loading();
                  },
                ),
        ),
      ),
    );
  }

  Widget _loading() {
    return const Center(
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Color(0xFF4CAF50),
        ),
      ),
    );
  }

  Widget _fallback() {
    final initials = title
        .split(' ')
        .where((e) => e.isNotEmpty)
        .take(2)
        .map((e) => e[0])
        .join()
        .toUpperCase();

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2E7D5B), Color(0xFF4CAF50)],
        ),
      ),
      child: Center(
        child: Text(
          initials.isEmpty ? 'C' : initials,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * .20,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
