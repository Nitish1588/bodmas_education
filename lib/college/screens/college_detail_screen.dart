import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/college_detail_model.dart';
import '../models/college_model.dart';
import '../services/college_api_service.dart';
import '../widgets/college_logo.dart';
import '../widgets/college_section_title.dart';

class CollegeDetailScreen extends StatefulWidget {
  final String slug;
  final CollegeModel? initialCollege;

  const CollegeDetailScreen({
    super.key,
    required this.slug,
    this.initialCollege,
  });

  @override
  State<CollegeDetailScreen> createState() => _CollegeDetailScreenState();
}

class _CollegeDetailScreenState extends State<CollegeDetailScreen> {
  final CollegeApiService _api = CollegeApiService();

  CollegeDetailResponse? _details;

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await _api.getCollegeDetails(widget.slug);

      if (!mounted) return;

      setState(() {
        _details = response;
        _loading = false;
      });
    } on CollegeApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  Future<void> _openUrl(String url) async {
    String finalUrl = url.trim();

    if (!finalUrl.startsWith('http://') && !finalUrl.startsWith('https://')) {
      finalUrl = 'https://$finalUrl';
    }

    final uri = Uri.tryParse(finalUrl);

    if (uri == null) {
      _snack('Invalid website URL.');
      return;
    }

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      _snack('Unable to open website.');
    }
  }

  Future<void> _call(String phone) async {
    final uri = Uri.parse('tel:${phone.replaceAll(' ', '')}');

    if (!await launchUrl(uri)) {
      _snack('Unable to open phone dialer.');
    }
  }

  Future<void> _email(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);

    if (!await launchUrl(uri)) {
      _snack('Unable to open email app.');
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return _loadingScreen();
    }

    if (_error != null || _details == null) {
      return _errorScreen();
    }

    final college = _details!.college;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      body: RefreshIndicator(
        color: const Color(0xFF4CAF50),
        onRefresh: _loadDetails,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            _hero(college),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(15, 15, 15, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _quickInfo(college),

                    const SizedBox(height: 20),

                    if (_hasAbout(college)) _about(college),

                    if (_hasAbout(college)) const SizedBox(height: 24),

                    if (_details!.courses.isNotEmpty)
                      _courses(_details!.courses),

                    if (_details!.courses.isNotEmpty)
                      const SizedBox(height: 24),

                    _basicInformation(college),

                    const SizedBox(height: 24),

                    if (_details!.fees.isNotEmpty) _fees(_details!.fees),

                    if (_details!.fees.isNotEmpty) const SizedBox(height: 24),

                    if (_details!.seats.isNotEmpty) _seats(_details!.seats),

                    if (_details!.seats.isNotEmpty) const SizedBox(height: 24),

                    if (_details!.counsellings.isNotEmpty)
                      _counselling(_details!.counsellings),

                    if (_details!.counsellings.isNotEmpty)
                      const SizedBox(height: 24),

                    _contactSection(college),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadingScreen() {
    final college = widget.initialCollege;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D5B),
        foregroundColor: Colors.white,
        title: const Text(
          'College Details',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          if (college != null) _detailLoadingHeader(college),
          const Expanded(
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFF4CAF50)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailLoadingHeader(CollegeModel college) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF236B4C), Color(0xFF4CAF50)],
        ),
      ),
      child: Row(
        children: [
          CollegeLogo(
            imageUrl: college.imageUrl,
            title: college.name,
            size: 75,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              college.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorScreen() {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D5B),
        foregroundColor: Colors.white,
        title: const Text('College Details'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 58,
                color: Color(0xFFB5BDB7),
              ),
              const SizedBox(height: 14),
              const Text(
                'Unable to load details',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 7),
              Text(
                _error ?? 'Something went wrong.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Color(0xFF777F79)),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _loadDetails,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero(CollegeModel college) {
    return SliverAppBar(
      expandedHeight: 285,
      pinned: true,
      elevation: 0,
      backgroundColor: const Color(0xFF2E7D5B),
      foregroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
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
                  right: -60,
                  top: -60,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .07),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  left: -70,
                  bottom: -100,
                  child: Container(
                    width: 230,
                    height: 230,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .05),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 45, 24, 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CollegeLogo(
                          imageUrl: college.imageUrl,
                          title: college.name,
                          size: 100,
                          radius: 15,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          college.name,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            height: 1.2,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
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
                                college.displayLocation,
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
        ),
      ),
    );
  }

  Widget _quickInfo(CollegeModel college) {
    return Row(
      children: [
        Expanded(
          child: _QuickCard(
            icon: Icons.business_rounded,
            title: 'Type',
            value: college.type ?? 'N/A',
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _QuickCard(
            icon: Icons.account_balance_rounded,
            title: 'Ownership',
            value: college.ownership ?? college.type ?? 'N/A',
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _QuickCard(
            icon: Icons.location_on_rounded,
            title: 'State',
            value: college.state?.name ?? 'N/A',
          ),
        ),
      ],
    );
  }

  Widget _about(CollegeModel college) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CollegeSectionTitle(
            title: 'About College',
            icon: Icons.account_balance_rounded,
          ),
          const SizedBox(height: 13),
          Text(
            college.clinicalFact ??
                'College information is available through the college profile.',
            style: const TextStyle(
              fontSize: 13,
              height: 1.6,
              color: Color(0xFF68706B),
            ),
          ),
        ],
      ),
    );
  }

  bool _hasAbout(CollegeModel college) {
    return college.clinicalFact != null &&
        college.clinicalFact!.trim().isNotEmpty;
  }

  Widget _courses(List<CollegeCourseModel> courses) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CollegeSectionTitle(
          title: 'Courses Offered',
          icon: Icons.school_rounded,
        ),
        const SizedBox(height: 12),
        ...courses.map((course) => _CourseCard(course: course)),
      ],
    );
  }

  Widget _basicInformation(CollegeModel college) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CollegeSectionTitle(
          title: 'College Information',
          icon: Icons.info_outline_rounded,
        ),
        const SizedBox(height: 12),
        _WhiteCard(
          child: Column(
            children: [
              if (_valid(college.address))
                _InfoRow(
                  icon: Icons.location_on_rounded,
                  title: 'Address',
                  value: college.address!,
                ),
              if (_valid(college.university))
                _InfoRow(
                  icon: Icons.account_balance_rounded,
                  title: 'University',
                  value: college.university!,
                ),
              if (_valid(college.collegeCode))
                _InfoRow(
                  icon: Icons.tag_rounded,
                  title: 'College Code',
                  value: college.collegeCode!,
                ),
              if (college.establishedYear != null)
                _InfoRow(
                  icon: Icons.calendar_month_rounded,
                  title: 'Established',
                  value: '${college.establishedYear}',
                ),
              if (_valid(college.counsellingType))
                _InfoRow(
                  icon: Icons.assignment_rounded,
                  title: 'Counselling',
                  value: college.counsellingType!,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fees(List<CollegeFeeModel> fees) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CollegeSectionTitle(title: 'Fees', icon: Icons.payments_rounded),
        const SizedBox(height: 12),
        ...fees.map(
          (fee) => _SimpleDataCard(
            icon: Icons.currency_rupee_rounded,
            title: fee.title,
            value: fee.amount,
          ),
        ),
      ],
    );
  }

  Widget _seats(List<CollegeSeatModel> seats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CollegeSectionTitle(
          title: 'Seats',
          icon: Icons.event_seat_rounded,
        ),
        const SizedBox(height: 12),
        ...seats.map(
          (seat) => _SimpleDataCard(
            icon: Icons.event_seat_rounded,
            title: seat.title,
            value: seat.value,
          ),
        ),
      ],
    );
  }

  Widget _counselling(List<CollegeCounsellingModel> counsellings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CollegeSectionTitle(
          title: 'Counselling',
          icon: Icons.assignment_turned_in_rounded,
        ),
        const SizedBox(height: 12),
        ...counsellings.map(
          (item) => _WhiteCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF6EC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.assignment_rounded,
                    size: 19,
                    color: Color(0xFF4CAF50),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (item.description.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          item.description,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.45,
                            color: Color(0xFF737A76),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _contactSection(CollegeModel college) {
    final hasWebsite = _valid(college.website);
    final hasPhone = _valid(college.phone);
    final hasEmail = _valid(college.email);

    if (!hasWebsite && !hasPhone && !hasEmail) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CollegeSectionTitle(
          title: 'Contact College',
          icon: Icons.contact_page_rounded,
        ),
        const SizedBox(height: 12),
        _WhiteCard(
          child: Column(
            children: [
              if (hasWebsite)
                _ContactButton(
                  icon: Icons.language_rounded,
                  title: 'Visit Website',
                  onTap: () => _openUrl(college.website!),
                ),
              if (hasPhone)
                _ContactButton(
                  icon: Icons.call_rounded,
                  title: college.phone!,
                  onTap: () => _call(college.phone!),
                ),
              if (hasEmail)
                _ContactButton(
                  icon: Icons.email_rounded,
                  title: college.email!,
                  onTap: () => _email(college.email!),
                ),
            ],
          ),
        ),
      ],
    );
  }

  bool _valid(String? value) {
    return value != null && value.trim().isNotEmpty;
  }
}

// ==========================================================
// SMALL WIDGETS
// ==========================================================

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _QuickCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EBE7)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 19, color: const Color(0xFF4CAF50)),
          const SizedBox(height: 5),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 8.5, color: Color(0xFF8A918D)),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF3E4641),
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final CollegeCourseModel course;

  const _CourseCard({required this.course});

  @override
  Widget build(BuildContext context) {
    final title = course.degree ?? course.course?.title ?? 'Course';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBE7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF6EC),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: Color(0xFF4CAF50),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF252A27),
                  ),
                ),
              ),
              if (course.status)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF6EC),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Text(
                    'Active',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2E7D5B),
                    ),
                  ),
                ),
            ],
          ),

          if (course.duration != null || course.eligibility != null) ...[
            const SizedBox(height: 13),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (course.duration != null)
                  _CourseChip(
                    icon: Icons.timer_outlined,
                    text: '${course.duration} Years',
                  ),
                if (course.eligibility != null)
                  _CourseChip(
                    icon: Icons.verified_outlined,
                    text: course.eligibility!,
                  ),
              ],
            ),
          ],

          if (course.course?.description != null) ...[
            const SizedBox(height: 11),
            Text(
              course.course!.description!,
              style: const TextStyle(
                fontSize: 11,
                height: 1.45,
                color: Color(0xFF777F79),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CourseChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _CourseChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 250),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9F7),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF4CAF50)),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF626A65),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF4CAF50)),
          const SizedBox(width: 10),
          SizedBox(
            width: 90,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF929994),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: Color(0xFF444B46),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SimpleDataCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _SimpleDataCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6ECE8)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF6EC),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF4CAF50)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4B534E),
              ),
            ),
          ),
          if (value.isNotEmpty)
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2E7D5B),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ContactButton({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F9F7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: const Color(0xFF4CAF50)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4B534E),
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: Color(0xFF929994),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
        border: Border.all(color: const Color(0xFFE6ECE8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
