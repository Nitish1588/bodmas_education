import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../blog_webview_screen.dart';

class BlogCard extends StatelessWidget {
  final Map blog;

  const BlogCard({super.key, required this.blog});

  @override
  Widget build(BuildContext context) {
    String date = "";
    if (blog["published_at"] != null) {
      DateTime dt = DateTime.parse(blog["published_at"]);
      date = DateFormat("dd MMM yy").format(dt);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD6E8E3)),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// BLOG IMAGE
            // ClipRRect(
            //   borderRadius: BorderRadius.circular(6),
            //   child: Image.network(
            //     "https://bodmaseducation.com/images/feature/${blog["feature_image"]}",
            //     height: 80,
            //     width: double.infinity,
            //     fit: BoxFit.cover,
            //   ),
            // ),

            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(
                "https://bodmaseducation.com/images/feature/${blog["feature_image"]}",
                height: 80,
                width: double.infinity,
                fit: BoxFit.cover,

                // 1. Loading ke samay placeholder (Shimmer ya Loader)
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 80,
                    width: double.infinity,
                    color: Colors.grey[300], // Background color jab tak load ho raha ho
                    child: const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                },

                // 2. Image NA HONE par ya error aane par placeholder
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 80,
                    width: double.infinity,
                    color: Colors.grey[200], // Placeholder box color
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image, color: Colors.grey[500], size: 28),
                        const SizedBox(height: 4),
                        Text(
                          "No Image Available",
                          style: TextStyle(color: Colors.grey[600], fontSize: 11),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 8),

            /// TITLE
            Text(
              blog["title"] ?? "",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
                height: 1.2,
              ),
            ),

            const SizedBox(height: 4),

            /// AUTHOR + DATE
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    size: 10,
                    color: Color(0xFFD4A017),
                  ),
                ),

                const SizedBox(width: 4),

                Expanded(
                  child: Text(
                    blog["author"] ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),

                const SizedBox(width: 5),

                /// DATE ICON
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.calendar_today_rounded,
                    size: 10,
                    color: Color(0xFFD4A017),
                  ),
                ),

                const SizedBox(width: 4),

                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),

            const Spacer(),

            /// READ MORE BUTTON
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: const Color(0xFF0B6E5D),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  final slug = blog["slug"];
                  final url =
                      "https://bodmaseducation.com/blog_details/$slug";

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlogWebViewScreen(
                        url: url,
                        title: blog["title"] ?? "Blog",
                      ),
                    ),
                  );
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.auto_stories_rounded, size: 16),
                    SizedBox(width: 8),
                    Text(
                      "Read More",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}