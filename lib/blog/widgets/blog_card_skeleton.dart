import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class BlogCardSkeleton extends StatelessWidget {
  const BlogCardSkeleton({super.key});

  Widget skeletonBox({
    required double height,
    required double width,
    double radius = 5,
  }) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFD6E8E3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [

              // BLOG IMAGE
              skeletonBox(
                height: 65,
                width: double.infinity,
                radius: 6,
              ),

              const SizedBox(height: 5),

              // TITLE LINE 1
              skeletonBox(
                height: 10,
                width: double.infinity,
                radius: 4,
              ),

              const SizedBox(height: 4),

              // TITLE LINE 2
              skeletonBox(
                height: 10,
                width: 105,
                radius: 4,
              ),

              const SizedBox(height: 5),

              // AUTHOR + DATE
              SizedBox(
                height: 18,
                child: Row(
                  children: [

                    // AUTHOR ICON
                    skeletonBox(
                      height: 18,
                      width: 18,
                      radius: 7,
                    ),

                    const SizedBox(width: 4),

                    // AUTHOR
                    Expanded(
                      child: skeletonBox(
                        height: 8,
                        width: double.infinity,
                        radius: 3,
                      ),
                    ),

                    const SizedBox(width: 5),

                    // DATE ICON
                    skeletonBox(
                      height: 18,
                      width: 18,
                      radius: 7,
                    ),

                    const SizedBox(width: 4),

                    // DATE
                    skeletonBox(
                      height: 8,
                      width: 42,
                      radius: 3,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // READ MORE BUTTON
              skeletonBox(
                height: 28,
                width: double.infinity,
                radius: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }
}