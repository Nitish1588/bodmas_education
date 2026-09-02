import 'package:flutter/material.dart';

import '../models/college_model.dart';
import '../widgets/college_logo.dart';

class CollegeDetailScreen extends StatelessWidget {
  final CollegeModel college;

  const CollegeDetailScreen({super.key, required this.college});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ------------------------------------------------
          // HERO HEADER
          // ------------------------------------------------
          SliverAppBar(
            expandedHeight: 270,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xFF2E7D5B),
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: _HeroHeader(college: college),
            ),
          ),

          // ------------------------------------------------
          // CONTENT
          // ------------------------------------------------
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TitleSection(college: college),

                  const SizedBox(height: 18),

                  _AboutSection(college: college),

                  const SizedBox(height: 22),

                  _SectionTitle(
                    icon: Icons.school_rounded,
                    title: 'Courses Offered',
                  ),

                  const SizedBox(height: 12),

                  _CoursesSection(courses: college.courses),

                  const SizedBox(height: 24),

                  _SectionTitle(
                    icon: Icons.auto_awesome_rounded,
                    title: 'Why Choose This College?',
                  ),

                  const SizedBox(height: 12),

                  _HighlightsSection(highlights: college.highlights),

                  const SizedBox(height: 24),

                  _SectionTitle(
                    icon: Icons.apartment_rounded,
                    title: 'Campus Facilities',
                  ),

                  const SizedBox(height: 12),

                  _FacilitiesSection(facilities: college.facilities),

                  const SizedBox(height: 24),

                  _SectionTitle(
                    icon: Icons.info_outline_rounded,
                    title: 'Admission Information',
                  ),

                  const SizedBox(height: 12),

                  _AdmissionCard(admission: college.admission),

                  const SizedBox(height: 28),

                  // CTA
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.arrow_forward_rounded, size: 19),
                          SizedBox(width: 8),
                          Text(
                            'Explore Admission',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// HERO HEADER
// ==========================================================

class _HeroHeader extends StatelessWidget {
  final CollegeModel college;

  const _HeroHeader({required this.college});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF236B4C), Color(0xFF4CAF50)],
        ),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            Positioned(
              right: -50,
              top: -60,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.07),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Positioned(
              left: -70,
              bottom: -80,
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.05),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 45, left: 24, right: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CollegeLogo(
                      shortName: college.shortName,
                      colorName: college.logoColor,
                      size: 92,
                    ),

                    const SizedBox(height: 13),

                    Text(
                      college.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 15,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${college.location}, ${college.state}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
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
}

// ==========================================================
// TITLE
// ==========================================================

class _TitleSection extends StatelessWidget {
  final CollegeModel college;

  const _TitleSection({required this.college});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            college.type,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF69716C),
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7DF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.star_rounded,
                size: 17,
                color: Color(0xFFD79C19),
              ),
              const SizedBox(width: 3),
              Text(
                college.rating,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF8C6712),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ==========================================================
// ABOUT
// ==========================================================

class _AboutSection extends StatelessWidget {
  final CollegeModel college;

  const _AboutSection({required this.college});

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About College',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: Color(0xFF202522),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            college.about,
            style: const TextStyle(
              fontSize: 13,
              height: 1.6,
              color: Color(0xFF6A726D),
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  icon: Icons.calendar_month_rounded,
                  title: 'Established',
                  value: college.established,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStat(
                  icon: Icons.groups_rounded,
                  title: 'Students',
                  value: college.students,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _MiniStat({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 17,
            color: Color(0xFF4CAF50),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 9, color: Color(0xFF8A918D)),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF343A36),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// SECTION TITLE
// ==========================================================

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFE9F6EA),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF4CAF50)),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: Color(0xFF202522),
            ),
          ),
        ),
      ],
    );
  }
}

// ==========================================================
// COURSES
// ==========================================================

class _CoursesSection extends StatelessWidget {
  final List<String> courses;

  const _CoursesSection({required this.courses});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: courses.map((course) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFDDE7DF)),
          ),
          child: Text(
            course,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF3F4742),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ==========================================================
// HIGHLIGHTS
// ==========================================================

class _HighlightsSection extends StatelessWidget {
  final List<String> highlights;

  const _HighlightsSection({required this.highlights});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: highlights.map((item) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 9),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F6EA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 15,
                  color: Color(0xFF4CAF50),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4A514D),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ==========================================================
// FACILITIES
// ==========================================================

class _FacilitiesSection extends StatelessWidget {
  final List<String> facilities;

  const _FacilitiesSection({required this.facilities});

  IconData getIcon(String facility) {
    final value = facility.toLowerCase();

    if (value.contains('library')) {
      return Icons.local_library_rounded;
    }

    if (value.contains('hostel')) {
      return Icons.hotel_rounded;
    }

    if (value.contains('sports')) {
      return Icons.sports_soccer_rounded;
    }

    if (value.contains('lab')) {
      return Icons.science_rounded;
    }

    if (value.contains('hospital') || value.contains('medical')) {
      return Icons.local_hospital_rounded;
    }

    return Icons.apartment_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: facilities.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.7,
      ),
      itemBuilder: (_, index) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: const Color(0xFFE5EBE6)),
          ),
          child: Row(
            children: [
              Icon(
                getIcon(facilities[index]),
                size: 18,
                color: const Color(0xFF4CAF50),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  facilities[index],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF555D58),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ==========================================================
// ADMISSION
// ==========================================================

class _AdmissionCard extends StatelessWidget {
  final String admission;

  const _AdmissionCard({required this.admission});

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7DF),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.assignment_rounded,
              color: Color(0xFFD79C19),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              admission,
              style: const TextStyle(
                fontSize: 12,
                height: 1.55,
                color: Color(0xFF68706B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// WHITE CARD
// ==========================================================

class _WhiteCard extends StatelessWidget {
  final Widget child;

  const _WhiteCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7ECE8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
