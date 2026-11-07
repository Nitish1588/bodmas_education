import 'package:flutter/material.dart';
import '../../blog/blog_service.dart';
import '../../blog/blog_webview_screen.dart';
import '../../widgets/rotating_waves.dart';
import 'quick_blog_card.dart';

class QuickBlogSection extends StatefulWidget {
  final VoidCallback onViewAll;

  const QuickBlogSection({super.key, required this.onViewAll});

  @override
  State<QuickBlogSection> createState() => _QuickBlogSectionState();
}

class _QuickBlogSectionState extends State<QuickBlogSection> {
  List blogs = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBlogs();
  }

  Future<void> loadBlogs() async {
    try {
      final data = await BlogService.fetchBlogs(1);

      setState(() {
        blogs = data["data"] ?? [];
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// HEADER
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF63C5B5), Color(0xFF2D8C7C)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2D8C7C).withValues(alpha: .25),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.article_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),

              const SizedBox(width: 15),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Blog & Article",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Latest updates & education Blogs",
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),

              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: widget.onViewAll,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEAF8F5), Color(0xFFD8F3EC)],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: const Color(0xFFBFE8DF)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "View All",
                        style: TextStyle(
                          color: Color(0xFF2D8C7C),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 3),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 13,
                        color: Color(0xFF2D8C7C),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        /// LOADING
        if (isLoading)
          const SizedBox(
            height: 180,
            child: Center(
              child: RotatingWaves(
                size: 150,
                color: Color(0xFF2D8C7C),
                centered: true,
              ),
            ),
          )
        else
          /// BLOG LIST
          SizedBox(
            height: 180,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              itemCount: blogs.length > 6 ? 6 : blogs.length,
              itemBuilder: (context, index) {
                final blog = blogs[index];

                return QuickBlogCard(
                    blog: blog,
                    onTap: () {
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
                );
              },
            ),
          ),
      ],
    );
  }
}
