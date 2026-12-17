import 'dart:ui' show ImageFilter;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'carousel_model.dart';

typedef _BannerData = ({String image, String? buttonUrl});

class PremiumCarouselWidget extends StatefulWidget {
  final List<CarouselModel> data;
  final Object? refreshKey;

  const PremiumCarouselWidget({super.key, required this.data, this.refreshKey});

  @override
  State<PremiumCarouselWidget> createState() => _PremiumCarouselWidgetState();
}

class _PremiumCarouselWidgetState extends State<PremiumCarouselWidget> {
  CarouselSliderController _controller = CarouselSliderController();

  final ValueNotifier<int> _currentIndex = ValueNotifier<int>(0);

  late List<_BannerData> _apiBanners;
  late List<_BannerData> bannerList;

  final Set<String> _brokenImages = {};

  bool _removalScheduled = false;
  bool _isOpeningUrl = false;

  int _generation = 0;
  int _sliderRevision = 0;
  int _initialPage = 0;

  static const double _radius = 1;

  @override
  void initState() {
    super.initState();

    _apiBanners = _prepareData(widget.data);
    bannerList = List.of(_apiBanners);
  }

  // ==========================================
  // PREPARE API DATA
  // ==========================================

  List<_BannerData> _prepareData(List<CarouselModel> data) {
    final List<_BannerData> result = [];

    for (final item in data) {
      final image = item.image.trim();
      final uri = Uri.tryParse(image);

      if (uri == null ||
          !['http', 'https'].contains(uri.scheme) ||
          uri.host.isEmpty) {
        continue;
      }

      result.add((image: image, buttonUrl: item.buttonUrl?.trim()));
    }

    return result;
  }

  // ==========================================
  // UPDATE API DATA
  // ==========================================

  @override
  void didUpdateWidget(covariant PremiumCarouselWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    final newData = _prepareData(widget.data);

    if (!listEquals(_apiBanners, newData) ||
        oldWidget.refreshKey != widget.refreshKey) {
      _generation++;
      _brokenImages.clear();
      _removalScheduled = false;

      _apiBanners = newData;

      _replaceBanners(List.of(newData));
    }
  }

  void _replaceBanners(List<_BannerData> newData) {
    final oldIndex = _currentIndex.value;

    final activeBanner = oldIndex >= 0 && oldIndex < bannerList.length
        ? bannerList[oldIndex]
        : null;

    bannerList = newData;

    int nextIndex = 0;

    if (bannerList.isNotEmpty) {
      final savedIndex = activeBanner == null
          ? -1
          : bannerList.indexOf(activeBanner);

      nextIndex = savedIndex >= 0
          ? savedIndex
          : oldIndex.clamp(0, bannerList.length - 1).toInt();
    }

    _initialPage = nextIndex;
    _currentIndex.value = nextIndex;

    _sliderRevision++;
    _controller = CarouselSliderController();
  }

  // ==========================================
  // VALIDATE URL
  // ==========================================

  Uri? _getValidUrl(String? url) {
    if (url == null || url.trim().isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(url.trim());

    if (uri == null || !uri.hasScheme) {
      return null;
    }

    if (['javascript', 'data', 'file', 'content'].contains(uri.scheme)) {
      return null;
    }

    if (['http', 'https'].contains(uri.scheme) && uri.host.isEmpty) {
      return null;
    }

    return uri;
  }

  // ==========================================
  // OPEN URL
  // ==========================================

  Future<void> _openUrl(Uri uri) async {
    if (_isOpeningUrl) return;

    _isOpeningUrl = true;

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        _showUrlError();
      }
    } catch (error) {
      debugPrint('Carousel URL error: $error');

      _showUrlError();
    } finally {
      _isOpeningUrl = false;
    }
  }

  void _showUrlError() {
    if (!mounted) return;

    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

        content: const Text(
          'Unable to open this link.',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  // ==========================================
  // REMOVE BROKEN IMAGE
  // ==========================================

  void _removeBrokenImage(String url, int generation) {
    if (!mounted || generation != _generation) {
      return;
    }

    if (!bannerList.any((item) => item.image == url)) {
      return;
    }

    _brokenImages.add(url);

    if (_removalScheduled) return;

    _removalScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _generation) {
        return;
      }

      _removalScheduled = false;

      final validBanners = bannerList
          .where((item) => !_brokenImages.contains(item.image))
          .toList();

      _brokenImages.clear();

      if (validBanners.length == bannerList.length) {
        return;
      }

      setState(() {
        _replaceBanners(validBanners);
      });
    });
  }

  // ==========================================
  // INDICATOR CLICK
  // ==========================================

  Future<void> _goToPage(int index) async {
    if (!mounted ||
        !_controller.ready ||
        index < 0 ||
        index >= bannerList.length ||
        index == _currentIndex.value) {
      return;
    }

    try {
      await _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } catch (error) {
      debugPrint('Carousel navigation error: $error');
    }
  }

  // ==========================================
  // MAIN CAROUSEL
  // ==========================================

  @override
  Widget build(BuildContext context) {
    if (bannerList.isEmpty) {
      return const SizedBox.shrink();
    }

    final hasMultiple = bannerList.length > 1;

    final reduceMotion = MediaQuery.of(context).disableAnimations;

    final items = bannerList;
    final revision = _sliderRevision;
    final generation = _generation;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width;

        // Responsive banner height.
        final height = (width * 0.42).clamp(140.0, 300.0).toDouble();

        return SizedBox(
          width: width,

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              // FULL WIDTH CAROUSEL
              CarouselSlider.builder(
                key: ValueKey(revision),

                carouselController: _controller,

                itemCount: items.length,

                options: CarouselOptions(
                  height: height,

                  initialPage: _initialPage,

                  // Completely full width.
                  viewportFraction: 1.0,

                  // No side spacing.
                  padEnds: false,

                  // No shrinking of other slides.
                  enlargeCenterPage: false,

                  autoPlay: hasMultiple && !reduceMotion,

                  enableInfiniteScroll: hasMultiple,

                  autoPlayInterval: const Duration(seconds: 5),

                  autoPlayAnimationDuration: const Duration(milliseconds: 700),

                  autoPlayCurve: Curves.easeInOutCubic,

                  pauseAutoPlayOnTouch: true,

                  pauseAutoPlayOnManualNavigate: true,

                  scrollPhysics: hasMultiple
                      ? const ClampingScrollPhysics()
                      : const NeverScrollableScrollPhysics(),

                  onPageChanged: (index, reason) {
                    if (!mounted ||
                        revision != _sliderRevision ||
                        index < 0 ||
                        index >= items.length) {
                      return;
                    }

                    _currentIndex.value = index;
                  },
                ),

                itemBuilder: (context, index, realIndex) {
                  return _buildBanner(
                    items[index],
                    generation,
                    index,
                    items.length,
                  );
                },
              ),

              // MINIMALIST DOT INDICATOR
              if (hasMultiple) ...[
                const SizedBox(height: 4),

                _buildIndicator(),
              ],
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // PREMIUM BANNER DESIGN
  // ==========================================

  Widget _buildBanner(_BannerData item, int generation, int index, int total) {
    final uri = _getValidUrl(item.buttonUrl);

    return Semantics(
      button: uri != null,
      label: 'Banner ${index + 1} of $total',

      child: Container(
        width: double.infinity,

        // No horizontal or vertical margin.
        margin: EdgeInsets.zero,

        decoration: BoxDecoration(
          color: Colors.grey.shade200,

          borderRadius: BorderRadius.circular(_radius),
        ),

        child: ClipRRect(
          borderRadius: BorderRadius.circular(_radius),

          child: Stack(
            fit: StackFit.expand,

            children: [
              CachedNetworkImage(
                imageUrl: item.image,

                fadeInDuration: const Duration(milliseconds: 350),

                fadeOutDuration: const Duration(milliseconds: 150),

                placeholder: (context, url) {
                  return _buildLoader();
                },

                errorWidget: (context, url, error) {
                  debugPrint('Banner image error: $url');

                  _removeBrokenImage(item.image, generation);

                  return Container(
                    color: Colors.grey.shade200,

                    child: const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Colors.black38,
                        size: 30,
                      ),
                    ),
                  );
                },

                imageBuilder: (context, imageProvider) {
                  return Stack(
                    fit: StackFit.expand,

                    children: [
                      // BLURRED BACKGROUND
                      ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),

                        child: Image(
                          image: imageProvider,
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.low,
                        ),
                      ),

                      // DARK OVERLAY
                      Container(color: Colors.black.withValues(alpha: 0.30)),

                      // ORIGINAL BANNER

                      // No cropping or color changes.
                      Image(
                        image: imageProvider,

                        width: double.infinity,
                        height: double.infinity,

                        fit: BoxFit.contain,

                        filterQuality: FilterQuality.medium,
                      ),
                    ],
                  );
                },
              ),

              // SUBTLE PREMIUM BORDER
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(_radius),

                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),

                        width: 0.8,
                      ),
                    ),
                  ),
                ),
              ),

              // SMOOTH TOUCH EFFECT
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,

                  child: InkWell(
                    borderRadius: BorderRadius.circular(_radius),

                    splashColor: Colors.white.withValues(alpha: 0.12),

                    highlightColor: Colors.black.withValues(alpha: 0.04),

                    onTap: uri == null ? null : () => _openUrl(uri),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // CLEAN IMAGE LOADING
  // ==========================================

  Widget _buildLoader() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [
            Colors.grey.shade100,
            Colors.grey.shade200,
            Colors.grey.shade300,
          ],
        ),
      ),

      child: Center(
        child: Container(
          width: 38,
          height: 38,

          padding: const EdgeInsets.all(11),

          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,

            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),

                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),

          child: const CircularProgressIndicator(
            color: Colors.black54,
            strokeWidth: 2,
          ),
        ),
      ),
    );
  }

  // ==========================================
  // MINIMAL ANIMATED INDICATOR
  // ==========================================

  Widget _buildIndicator() {
    return ValueListenableBuilder<int>(
      valueListenable: _currentIndex,

      builder: (context, activeIndex, child) {
        final count = bannerList.length;

        if (count <= 1) {
          return const SizedBox.shrink();
        }

        // Keep indicators compact for large banner lists.
        final visibleCount = count > 7 ? 7 : count;

        final startIndex = (activeIndex - visibleCount ~/ 2)
            .clamp(0, count - visibleCount)
            .toInt();

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,

          children: List.generate(visibleCount, (position) {
            final index = startIndex + position;
            final isActive = activeIndex == index;

            return Semantics(
              button: true,
              selected: isActive,
              label: 'Go to banner ${index + 1}',

              child: GestureDetector(
                behavior: HitTestBehavior.opaque,

                onTap: () => _goToPage(index),

                child: SizedBox(
                  width: 22,
                  height: 22,

                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),

                      curve: Curves.easeOutCubic,

                      width: isActive ? 16 : 6,

                      height: 6,

                      decoration: BoxDecoration(
                        color: isActive ? Colors.black : Colors.grey.shade400,

                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  // ==========================================
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    _currentIndex.dispose();
    _brokenImages.clear();

    super.dispose();
  }
}
