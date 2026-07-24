import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'carousel_model.dart';

class PremiumCarouselWidget extends StatefulWidget {
  final List<CarouselModel> data;

  const PremiumCarouselWidget({
    super.key,
    required this.data,
  });

  @override
  State<PremiumCarouselWidget> createState() =>
      _PremiumCarouselWidgetState();
}

class _PremiumCarouselWidgetState
    extends State<PremiumCarouselWidget> {
  int currentIndex = 0;

  /// Local copy of API data
  late List<CarouselModel> bannerList;

  @override
  void initState() {
    super.initState();
    bannerList = List.from(widget.data);
  }

  @override
  void didUpdateWidget(covariant PremiumCarouselWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Refresh when new API data comes
    if (oldWidget.data != widget.data) {
      bannerList = List.from(widget.data);
    }
  }

  Future<void> _openUrl(String? url) async {
    if (url == null || url.isEmpty) return;

    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    }
  }

  void _removeBrokenImage(String url) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      setState(() {
        bannerList.removeWhere((e) => e.image == url);

        // Prevent index out of range
        if (currentIndex >= bannerList.length) {
          currentIndex =
          bannerList.isEmpty ? 0 : bannerList.length - 1;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.15;

    // Hide slider if no valid image left
    if (bannerList.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: bannerList.length,
          options: CarouselOptions(
            height: height,
            autoPlay: bannerList.length > 1,
            enlargeCenterPage: true,
            viewportFraction: 0.98,
            autoPlayAnimationDuration:
            const Duration(milliseconds: 800),
            onPageChanged: (index, reason) {
              setState(() {
                currentIndex = index;
              });
            },
          ),
          itemBuilder: (context, index, realIndex) {
            final item = bannerList[index];

            return GestureDetector(
              onTap: () => _openUrl(item.buttonUrl),
              child: Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .15),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      /// Background Image
                      CachedNetworkImage(
                        imageUrl: item.image,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) {
                          debugPrint(
                              "❌ Background image error: $url");

                          _removeBrokenImage(url);

                          return Container(
                            color: Colors.grey.shade300,
                          );
                        },
                      ),

                      /// Dark Overlay
                      Container(
                        color:
                        Colors.black.withValues(alpha: 0.30),
                      ),

                      /// Main Image
                      CachedNetworkImage(
                        imageUrl: item.image,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => Container(
                          color: Colors.grey.shade300,
                          child: const Center(
                            child:
                            CircularProgressIndicator(),
                          ),
                        ),
                        errorWidget: (context, url, error) {
                          debugPrint(
                              "❌ Main image error: $url");

                          _removeBrokenImage(url);

                          return Container(
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: Icon(
                                Icons.broken_image,
                                size: 40,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),

        if (bannerList.length > 1) ...[
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: bannerList.asMap().entries.map((entry) {
              final isActive =
                  currentIndex == entry.key;

              return AnimatedContainer(
                duration:
                const Duration(milliseconds: 300),
                margin:
                const EdgeInsets.symmetric(horizontal: 4),
                width: isActive ? 10 : 6,
                height: 6,
                decoration: BoxDecoration(
                  borderRadius:
                  BorderRadius.circular(20),
                  color: isActive
                      ? Colors.black
                      : Colors.grey.shade400,
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}