import 'package:flutter/material.dart';

class CollegeSkeleton extends StatefulWidget {
  const CollegeSkeleton({super.key});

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

  Widget box({double? width, double height = 14, double radius = 6}) {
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
                Color(0xFFE8ECEA),
                Color(0xFFF9FAF9),
                Color(0xFFE8ECEA),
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
        border: Border.all(color: const Color(0xFFE8ECEA)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              box(width: 76, height: 76, radius: 18),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    box(width: double.infinity, height: 16),
                    const SizedBox(height: 9),
                    box(width: 130, height: 12),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        box(width: 14, height: 14, radius: 7),
                        const SizedBox(width: 7),
                        Expanded(
                          child: box(width: double.infinity, height: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          box(width: double.infinity, height: 1, radius: 1),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: box(width: double.infinity, height: 36, radius: 10),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: box(width: double.infinity, height: 36, radius: 10),
              ),
            ],
          ),

          const SizedBox(height: 14),

          box(width: double.infinity, height: 42, radius: 12),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
      itemCount: 6,
      physics: const BouncingScrollPhysics(),
      itemBuilder: (_, __) => card(),
    );
  }
}
