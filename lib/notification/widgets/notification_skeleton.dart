import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class NotificationSkeleton extends StatelessWidget {
  const NotificationSkeleton({super.key});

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
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─────────────────────────────
            // TOP ROW
            // ─────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TODAY DOT
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 7, right: 7),
                  decoration: const BoxDecoration(
                    color: Colors.grey,
                    shape: BoxShape.circle,
                  ),
                ),

                // TYPE BADGE
                skeletonBox(height: 24, width: 65, radius: 20),

                const Spacer(),

                // DATE
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    skeletonBox(height: 14, width: 14, radius: 7),

                    const SizedBox(width: 4),

                    skeletonBox(height: 12, width: 68, radius: 4),
                  ],
                ),

                const SizedBox(width: 8),

                // FILE BUTTON
                skeletonBox(height: 38, width: 38, radius: 11),
              ],
            ),

            const SizedBox(height: 14),

            // ─────────────────────────────
            // TITLE
            // ─────────────────────────────
            skeletonBox(height: 17, width: screenWidth * 0.76, radius: 5),

            const SizedBox(height: 8),

            // ─────────────────────────────
            // DESCRIPTION LINE 1
            // ─────────────────────────────
            skeletonBox(height: 13, width: double.infinity, radius: 4),

            const SizedBox(height: 6),

            // ─────────────────────────────
            // DESCRIPTION LINE 2
            // ─────────────────────────────
            skeletonBox(height: 13, width: screenWidth * 0.82, radius: 4),

            const SizedBox(height: 6),

            // ─────────────────────────────
            // DESCRIPTION LINE 3
            // ─────────────────────────────
            skeletonBox(height: 13, width: screenWidth * 0.58, radius: 4),

            const SizedBox(height: 13),

            // ─────────────────────────────
            // META CHIPS
            // ─────────────────────────────
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                skeletonBox(height: 28, width: 82, radius: 10),
                skeletonBox(height: 28, width: 76, radius: 10),
                skeletonBox(height: 28, width: 72, radius: 10),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════
// SKELETON LIST
// ═══════════════════════════════════════════

class NotificationSkeletonList extends StatelessWidget {
  final int itemCount;

  const NotificationSkeletonList({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 10, bottom: 20),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return const NotificationSkeleton();
      },
    );
  }
}
