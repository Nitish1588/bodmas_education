import 'package:flutter/material.dart';

class QuickBlogCard extends StatelessWidget {
  final Map blog;
  final VoidCallback onTap;

  const QuickBlogCard({super.key, required this.blog, required this.onTap});
  Widget buildTopRoundedBlogImage(String? featureImage) {
    const double widgetHeight = 110;
    const BorderRadius topRadius = BorderRadius.vertical(top: Radius.circular(12));

    // Agar image URL null ya empty ho, toh direct placeholder return karega
    if (featureImage == null || featureImage.isEmpty) {
      return _buildTopPlaceholder(widgetHeight, topRadius);
    }

    return ClipRRect(
      borderRadius: topRadius,
      child: Image.network(
           "https://bodmaseducation.com/images/feature/${blog["feature_image"]}",
        height: widgetHeight,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildTopLoadingWidget(widgetHeight, topRadius);
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildTopPlaceholder(widgetHeight, topRadius);
        },
      ),
    );
  }

// Helper: Loading Widget with Top Corners
  Widget _buildTopLoadingWidget(double height, BorderRadius radius) {
    return ClipRRect(
      borderRadius: radius,
      child: Container(
        height: height,
        width: double.infinity,
        color: Colors.grey,
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.blue),
          ),
        ),
      ),
    );
  }

// Helper: Placeholder Widget with Top Corners
  Widget _buildTopPlaceholder(double height, BorderRadius radius) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey,
        borderRadius: radius,
        border: Border.all(color: Colors.grey.shade400, width: 0.5), // Optional subtle border
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image, color: Colors.white, size: 32),
          SizedBox(height: 6),
          Text(
            "No Image Available",
            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 170,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// IMAGE
            // ClipRRect(
            //   borderRadius: const BorderRadius.vertical(
            //     top: Radius.circular(12),
            //   ),
            //   child: Image.network(
            //     "https://bodmaseducation.com/images/feature/${blog["feature_image"]}",
            //     height: 110,
            //     width: double.infinity,
            //     fit: BoxFit.cover,
            //   ),
            // ),
            buildTopRoundedBlogImage(blog["feature_image"]),

            /// TITLE
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                blog["title"] ?? "",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
