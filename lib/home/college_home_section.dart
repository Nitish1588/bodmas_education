import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../college/models/college_model.dart';
import '../college/screens/college_detail_screen.dart';

class CollegeHomeSection extends StatefulWidget {
  final VoidCallback onViewAll;

  const CollegeHomeSection({super.key, required this.onViewAll});

  @override
  State<CollegeHomeSection> createState() => _CollegeHomeSectionState();
}

class _CollegeHomeSectionState extends State<CollegeHomeSection> {
  late Future<List<CollegeModel>> _collegesFuture;

  @override
  void initState() {
    super.initState();
    _collegesFuture = _fetchColleges();
  }

  // ============================================================
  // FETCH COLLEGES
  // ============================================================

  Future<List<CollegeModel>> _fetchColleges() async {
    try {
      final dio = Dio();

      final response = await dio.get(
        'https://bodmaseducation.com/api/colleges',
        queryParameters: {'page': 1},
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to load colleges');
      }

      final responseData = response.data;

      if (responseData is! Map) {
        throw Exception('Invalid response');
      }

      final data = responseData['data'];

      if (data is! Map) {
        throw Exception('Invalid data');
      }

      final collegesData = data['colleges'];

      if (collegesData is! List) {
        throw Exception('College list not found');
      }

      return collegesData
          .whereType<Map>()
          .map(
            (college) =>
                CollegeModel.fromJson(Map<String, dynamic>.from(college)),
          )
          .take(6)
          .toList();
    } catch (e) {
      debugPrint('College Home Error: $e');

      rethrow;
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return FutureBuilder<List<CollegeModel>>(
      future: _collegesFuture,
      builder: (context, snapshot) {
        // ======================================================
        // LOADING
        // ======================================================

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 205,
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF2D8C7C),
              ),
            ),
          );
        }

        // ======================================================
        // ERROR / EMPTY
        // ======================================================

        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final colleges = snapshot.data!;

        // ======================================================
        // CONTENT
        // ======================================================

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==================================================
            // HEADER
            // ==================================================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: [
                  // --------------------------------------------
                  // HEADER ICON
                  // --------------------------------------------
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
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),

                  const SizedBox(width: 15),

                  // --------------------------------------------
                  // HEADING
                  // --------------------------------------------
                  const Expanded(
                    child: Text(
                      'Colleges',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // --------------------------------------------
                  // VIEW ALL
                  // --------------------------------------------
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
                            'View All',
                            style: TextStyle(
                              fontSize: 12,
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

            const SizedBox(height: 18),

            // ==================================================
            // HORIZONTAL COLLEGES
            // ==================================================
            SizedBox(
              height: _cardHeight(width),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: colleges.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final college = colleges[index];

                  return _CollegeCard(
                    college: college,
                    cardWidth: _cardWidth(width),
                    cardHeight: _cardHeight(width),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CollegeDetailScreen(slug: college.slug),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }


  // ============================================================
  // RESPONSIVE CARD WIDTH
  // ============================================================

  double _cardWidth(double width) {
    if (width < 360) {
      return width * .78;
    }

    if (width < 600) {
      return width * .72;
    }

    if (width < 900) {
      return width * .46;
    }

    return 330;
  }

  // ============================================================
  // RESPONSIVE CARD HEIGHT
  // ============================================================

  double _cardHeight(double width) {
    if (width < 360) {
      return 218;
    }

    if (width < 600) {
      return 225;
    }

    if (width < 900) {
      return 235;
    }

    return 245;
  }
}

// =================================================================
// COLLEGE CARD
// =================================================================

class _CollegeCard extends StatelessWidget {
  final CollegeModel college;
  final double cardWidth;
  final double cardHeight;
  final VoidCallback onTap;

  const _CollegeCard({
    required this.college,
    required this.cardWidth,
    required this.cardHeight,
    required this.onTap,
  });

  // ============================================================
  // LOCATION
  // ============================================================

  String _location() {
    final state = college.state?.name?.trim();

    if (state != null && state.isNotEmpty) {
      return state;
    }

    final city = college.city?.trim();

    if (city != null && city.isNotEmpty) {
      return city;
    }

    final district = college.district?.trim();

    if (district != null && district.isNotEmpty) {
      return district;
    }

    return 'India';
  }

  // ============================================================
  // TYPE
  // ============================================================

  String _type() {
    final type = college.type?.trim();

    if (type != null && type.isNotEmpty) {
      return type;
    }

    final ownership = college.ownership?.trim();

    if (ownership != null && ownership.isNotEmpty) {
      return ownership;
    }

    return 'College';
  }

  // ============================================================
  // COURSE
  // ============================================================

  String _course() {
    switch (college.courseId) {
      case 1:
        return 'MBBS';

      case 2:
        return 'BDS';

      case 3:
        return 'BAMS';

      case 15:
        return 'MD / MS';

      case 16:
        return 'MDS';

      case 17:
        return 'AYUSH';

      case 18:
        return 'BUMS';

      case 19:
        return 'BHMS';

      case 20:
        return 'Veterinary';

      case 29:
        return 'Medical';

      case 30:
        return 'LAW';

      case 31:
        return 'Management';

      case 32:
        return 'BNYS';

      case 33:
        return 'BSMS';

      case 34:
        return 'BE / B.Tech';

      case 35:
        return 'B.Sc Nursing';

      default:
        return 'Courses';
    }
  }

  // ============================================================
  // TYPE ICON
  // ============================================================

  IconData _typeIcon() {
    final type = _type().toLowerCase();

    if (type.contains('government') || type.contains('govt')) {
      return Icons.account_balance_rounded;
    }

    return Icons.business_rounded;
  }

  // ============================================================
  // IMAGE
  // ============================================================

  Widget _image() {
    final imageUrl = college.imageUrl;

    if (imageUrl.isEmpty) {
      return _imagePlaceholder();
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      placeholder: (context, url) {
        return Container(
          color: Colors.grey.shade200,
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF2D8C7C),
            ),
          ),
        );
      },
      errorWidget: (context, url, error) {
        return _imagePlaceholder();
      },
    );
  }

  // ============================================================
  // IMAGE PLACEHOLDER
  // ============================================================

  Widget _imagePlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.school_rounded, size: 38, color: Colors.grey),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final imageHeight = cardHeight * .47;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: cardWidth,
        height: cardHeight,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .06),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==================================================
            // IMAGE
            // ==================================================
            SizedBox(
              width: double.infinity,
              height: imageHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _image(),

                  // --------------------------------------------
                  // TYPE BADGE
                  // --------------------------------------------
                  Positioned(
                    top: 10,
                    left: 10,
                    right: 10,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: _typeBadge(),
                    ),
                  ),
                ],
              ),
            ),

            // ==================================================
            // CONTENT
            // ==================================================
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ------------------------------------------
                    // COLLEGE NAME
                    // ------------------------------------------
                    Flexible(
                      child: Text(
                        college.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF222725),
                        ),
                      ),
                    ),

                    const SizedBox(height: 7),

                    // ------------------------------------------
                    // LOCATION
                    // ------------------------------------------
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 14,
                          color: Color(0xFF7C8580),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _location(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF7C8580),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // ------------------------------------------
                    // BOTTOM ROW
                    // ------------------------------------------
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        Flexible(child: _courseBadge()),

                        const SizedBox(width: 5),


                        Container(
                          width: 29,
                          height: 29,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF63C5B5), Color(0xFF2D8C7C)],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 17,
                            color: Colors.white,
                          ),
                        ),
                      ],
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

  // ============================================================
  // TYPE BADGE
  // ============================================================

  Widget _typeBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_typeIcon(), size: 12, color: const Color(0xFF2D8C7C)),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 105),
            child: Text(
              _type(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D8C7C),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // COURSE BADGE
  // ============================================================

  Widget _courseBadge() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 150),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF8F5), Color(0xFFD8F3EC)],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _course(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: Color(0xFF2D8C7C),
        ),
      ),
    );
  }
}
