import 'package:flutter/material.dart';

class CollegeSkeleton extends StatefulWidget {
  final bool single;

  const CollegeSkeleton({super.key, this.single = false});

  @override
  State<CollegeSkeleton> createState() => _CollegeSkeletonState();
}

class _CollegeSkeletonState extends State<CollegeSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget skeletonBox({double? width, double height = 14, double radius = 6}) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + controller.value * 3, 0),
              end: Alignment(-.5 + controller.value * 3, 0),
              colors: const [
                Color(0xFFE5EAE7),
                Color(0xFFF8FAF9),
                Color(0xFFE5EAE7),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget card() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE7ECE8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              skeletonBox(width: 78, height: 78, radius: 18),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    skeletonBox(width: double.infinity, height: 16),
                    const SizedBox(height: 8),
                    skeletonBox(width: 145, height: 13),
                    const SizedBox(height: 13),
                    Row(
                      children: [
                        skeletonBox(width: 14, height: 14, radius: 7),
                        const SizedBox(width: 7),
                        Expanded(
                          child: skeletonBox(
                            width: double.infinity,
                            height: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          skeletonBox(width: double.infinity, height: 1, radius: 1),

          const SizedBox(height: 14),

          skeletonBox(width: 180, height: 12),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: skeletonBox(
                  width: double.infinity,
                  height: 38,
                  radius: 10,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: skeletonBox(
                  width: double.infinity,
                  height: 38,
                  radius: 10,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          skeletonBox(width: double.infinity, height: 43, radius: 13),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.single) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
        child: card(),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
      physics: const BouncingScrollPhysics(),
      itemCount: 6,
      itemBuilder: (_, __) => card(),
    );
  }
}
