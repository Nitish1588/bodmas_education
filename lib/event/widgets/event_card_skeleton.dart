import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class EventCardSkeleton extends StatelessWidget {
  const EventCardSkeleton({super.key});

  Widget skeletonBox({
    required double height,
    required double width,
    double radius = 6,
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
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        // STATIC WHITE CARD
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ─────────────────────────
            // EVENT IMAGE
            // ─────────────────────────
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: skeletonBox(
                height: 180,
                width: double.infinity,
                radius: 0,
              ),
            ),

            // ─────────────────────────
            // TEXT CONTENT
            // ─────────────────────────
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // TITLE
                  skeletonBox(
                    height: 19,
                    width: MediaQuery.of(context).size.width * 0.70,
                    radius: 5,
                  ),

                  const SizedBox(height: 8),

                  // LOCATION + DATE
                  Row(
                    children: [

                      // LOCATION ICON
                      skeletonBox(
                        height: 16,
                        width: 16,
                        radius: 8,
                      ),

                      const SizedBox(width: 4),

                      // LOCATION
                      Expanded(
                        child: skeletonBox(
                          height: 13,
                          width: double.infinity,
                          radius: 4,
                        ),
                      ),

                      const SizedBox(width: 20),

                      // DATE ICON
                      skeletonBox(
                        height: 16,
                        width: 16,
                        radius: 8,
                      ),

                      const SizedBox(width: 4),

                      // DATE
                      skeletonBox(
                        height: 13,
                        width: 62,
                        radius: 4,
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // DESCRIPTION LINE 1
                  skeletonBox(
                    height: 13,
                    width: double.infinity,
                    radius: 4,
                  ),

                  const SizedBox(height: 6),

                  // DESCRIPTION LINE 2
                  skeletonBox(
                    height: 13,
                    width: MediaQuery.of(context).size.width * 0.78,
                    radius: 4,
                  ),

                  const SizedBox(height: 6),

                  // DESCRIPTION LINE 3
                  skeletonBox(
                    height: 13,
                    width: MediaQuery.of(context).size.width * 0.50,
                    radius: 4,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}