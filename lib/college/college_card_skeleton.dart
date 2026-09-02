import 'package:flutter/material.dart';

class CollegeSkeletonList extends StatefulWidget {
  const CollegeSkeletonList({super.key});

  @override
  State<CollegeSkeletonList> createState() => _CollegeSkeletonListState();
}

class _CollegeSkeletonListState extends State<CollegeSkeletonList>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
      physics: const BouncingScrollPhysics(),
      itemCount: 6,
      itemBuilder: (context, index) {
        return _CollegeCardSkeleton(animation: _controller);
      },
    );
  }
}

class _CollegeCardSkeleton extends StatelessWidget {
  final Animation<double> animation;

  const _CollegeCardSkeleton({required this.animation});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8E8E8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ------------------------------------------------
          // TOP SECTION
          // ------------------------------------------------
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // College Logo
              _ShimmerBox(
                animation: animation,
                width: 76,
                height: 76,
                radius: 16,
              ),

              const SizedBox(width: 14),

              // College Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // College name - line 1
                    _ShimmerBox(
                      animation: animation,
                      width: double.infinity,
                      height: 15,
                      radius: 5,
                    ),

                    const SizedBox(height: 8),

                    // College name - line 2
                    _ShimmerBox(
                      animation: animation,
                      width: 145,
                      height: 13,
                      radius: 5,
                    ),

                    const SizedBox(height: 13),

                    // Location
                    Row(
                      children: [
                        _ShimmerBox(
                          animation: animation,
                          width: 14,
                          height: 14,
                          radius: 7,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: _ShimmerBox(
                            animation: animation,
                            width: double.infinity,
                            height: 11,
                            radius: 5,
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

          // ------------------------------------------------
          // DIVIDER
          // ------------------------------------------------
          _ShimmerBox(
            animation: animation,
            width: double.infinity,
            height: 1,
            radius: 1,
          ),

          const SizedBox(height: 14),

          // ------------------------------------------------
          // INFO CHIPS
          // ------------------------------------------------
          Row(
            children: [
              Expanded(child: _InfoSkeleton(animation: animation)),

              const SizedBox(width: 10),

              Expanded(child: _InfoSkeleton(animation: animation)),
            ],
          ),

          const SizedBox(height: 14),

          // ------------------------------------------------
          // VIEW COLLEGE BUTTON
          // ------------------------------------------------
          _ShimmerBox(
            animation: animation,
            width: double.infinity,
            height: 42,
            radius: 12,
          ),
        ],
      ),
    );
  }
}

class _InfoSkeleton extends StatelessWidget {
  final Animation<double> animation;

  const _InfoSkeleton({required this.animation});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: _ShimmerBox(
          animation: animation,
          width: 65,
          height: 10,
          radius: 4,
        ),
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  final Animation<double> animation;
  final double width;
  final double height;
  final double radius;

  const _ShimmerBox({
    required this.animation,
    required this.width,
    required this.height,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + (animation.value * 3), 0),
              end: Alignment(-0.5 + (animation.value * 3), 0),
              colors: const [
                Color(0xFFE9ECEF),
                Color(0xFFF8F9FA),
                Color(0xFFE9ECEF),
              ],
            ),
          ),
        );
      },
    );
  }
}
