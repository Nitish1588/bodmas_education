import 'package:flutter/material.dart';
import 'package:bodmas_education/college_fee/screens/pg_college_finder_screen.dart';
import 'package:bodmas_education/counsellingguidance/counsellingguidance_screen.dart';
import 'package:bodmas_education/cutoff/cut_off.dart';
import 'package:bodmas_education/education_loan/education_loan_eligibility_screen.dart';
import 'package:bodmas_education/education_loan_screen.dart';
import 'package:bodmas_education/meeting/meeting_screen.dart';
import 'package:bodmas_education/notification/notification_screen.dart';
import 'package:bodmas_education/Mentorship/mentorship.dart';
import '../college/screens/college_screen.dart';
import '../widgets/customwebview_screen.dart';

// Design system

class _ServicePalette {
  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Color(0xFFFFFFFF);

  static const Color primary = Color(0xFF142B3D);
  static const Color secondary = Color(0xFF64748B);

  static const Color accent = Color(0xFF146C60);
  static const Color iconBackground = Color(0xFFEAF4F1);

  static const Color border = Color(0xFFE2E8F0);
}

// Service model

class ServiceModel {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final Widget? screen;
  final String? url;

  const ServiceModel({
    required this.title,
    required this.icon,
    this.description = '',
    this.color = _ServicePalette.accent,
    this.screen,
    this.url,
  });
}

// Section model

class _ServiceSection {
  final String title;
  final List<ServiceModel> services;

  const _ServiceSection({required this.title, required this.services});
}

// Services screen

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  static const List<_ServiceSection> _sections = [
    // Admission essentials
    _ServiceSection(
      title: "Admission Essentials",
      services: [
        ServiceModel(
          title: "Notification Alerts",
          description: "Stay updated with admission notices",
          icon: Icons.notifications_none_rounded,
          screen: NotificationScreen(),
        ),

        ServiceModel(
          title: "College Explorer",
          description: "Discover your ideal college",
          icon: Icons.school_outlined,
          screen: CollegeScreen(),
        ),

        ServiceModel(
          title: "College Fee Calculator",
          description: "Calculate your college fees",
          icon: Icons.calculate_outlined,
          screen: PgCollegeFinderScreen(),
        ),

        ServiceModel(
          title: "Cutoff Insights",
          description: "Explore ranks and cutoffs",
          icon: Icons.bar_chart_rounded,
          screen: CutOffScreen(),
        ),
      ],
    ),

    // Expert guidance
    _ServiceSection(
      title: "Expert Guidance",
      services: [
        ServiceModel(
          title: "Expert Consultation",
          description: "Connect with an admission expert",
          icon: Icons.support_agent_rounded,
          screen: MeetingScreen(),
        ),

        ServiceModel(
          title: "Admission Counselling",
          description: "Get personalised admission guidance",
          icon: Icons.psychology_outlined,
          screen: CounsellingGuidanceScreen(),
        ),

        ServiceModel(
          title: "Personal Mentorship",
          description: "Find direction for your academic journey",
          icon: Icons.groups_outlined,
          screen: MentorshipScreen(),
        ),
      ],
    ),

    // Student resources
    _ServiceSection(
      title: "Student Resources",
      services: [
        ServiceModel(
          title: "Student Hub",
          description: "Access your student portal",
          icon: Icons.dashboard_outlined,
          url: "https://bodmaseducation.com/student/login/",
        ),

        ServiceModel(
          title: "Mock Tests",
          description: "Practice and assess your preparation",
          icon: Icons.quiz_outlined,
          url: "https://mocktest.bodmaseducation.com/",
        ),
      ],
    ),

    // Education finance
    _ServiceSection(
      title: "Education Finance",
      services: [
        ServiceModel(
          title: "Education Loans",
          description: "Explore education loan options",
          icon: Icons.account_balance_outlined,
          screen: EducationLoanScreen(),
        ),

        ServiceModel(
          title: "Check Loan Eligibility",
          description: "Check your loan eligibility",
          icon: Icons.fact_check_outlined,
          screen: EducationLoanEligibilityScreen(),
        ),
      ],
    ),
  ];

  // Service navigation

  void _openService(BuildContext context, ServiceModel service) {
    final screen = service.screen;
    final url = service.url;

    if (screen != null) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => screen));

      return;
    }

    if (url != null && url.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CustomWebViewScreen(
            url: url,
            title: service.title,
            enableCleaner: true,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),

      appBar: AppBar(
        title: const Text("Services"),



        actions: [
          IconButton(
              tooltip: "Admission Alerts",
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationScreen(),
                  ),
                );
              },

              icon: const Icon(Icons.notifications_none_rounded),
            ),

        ],
      ),

      // Main body
      body: SafeArea(
        top: false,

        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),

              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 30),

                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final double width = constraints.maxWidth;

                    final double textScale =
                        MediaQuery.textScalerOf(context).scale(14) / 14;

                    int columns;

                    if (textScale > 1.35) {
                      columns = width >= 750 ? 2 : 1;
                    } else if (width >= 750) {
                      columns = 3;
                    } else if (width >= 320) {
                      columns = 2;
                    } else {
                      columns = 1;
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const _ServicesHeader(),

                        const SizedBox(height: 30),

                        for (int i = 0; i < _sections.length; i++) ...[
                          _buildSection(
                            context: context,
                            section: _sections[i],
                            availableWidth: width,
                            columns: columns,
                          ),

                          if (i != _sections.length - 1)
                            const SizedBox(height: 20),
                        ],




                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Section layout

  Widget _buildSection({
    required BuildContext context,
    required _ServiceSection section,
    required double availableWidth,
    required int columns,
  }) {
    const double spacing = 12;

    final double cardWidth =
        (availableWidth - (columns - 1) * spacing) / columns;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          section.title,
          style: const TextStyle(
            color: _ServicePalette.primary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),

        const SizedBox(height: 12),

        Wrap(
          spacing: spacing,
          runSpacing: spacing,

          children: List.generate(section.services.length, (index) {
            final service = section.services[index];

            final bool lastSingleCard =
                columns == 2 &&
                section.services.length.isOdd &&
                index == section.services.length - 1;

            final bool horizontal = columns == 1 || lastSingleCard;

            return SizedBox(
              width: horizontal ? availableWidth : cardWidth,

              child: _ServiceCard(
                service: service,
                horizontal: horizontal,
                onTap: () => _openService(context, service),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// Header

class _ServicesHeader extends StatelessWidget {
  const _ServicesHeader();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          "BODMAS EDUCATION",
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1.8,
            fontWeight: FontWeight.w700,
            color: _ServicePalette.accent,
          ),
        ),

        SizedBox(height: 10),

        Text(
          "Your admission toolkit.",
          style: TextStyle(
            fontSize: 28,
            height: 1.2,
            letterSpacing: -1.1,
            fontWeight: FontWeight.w700,
            color: _ServicePalette.primary,
          ),
        ),

        SizedBox(height: 10),

        Text(
          "Explore colleges, prepare for exams and get "
          "expert guidance for your next step.",
          style: TextStyle(
            fontSize: 14,
            height: 1.6,
            fontWeight: FontWeight.w400,
            color: _ServicePalette.secondary,
          ),
        ),
      ],
    );
  }
}

// Service card

class _ServiceCard extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback onTap;
  final bool horizontal;

  const _ServiceCard({
    required this.service,
    required this.onTap,
    this.horizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _ServicePalette.surface,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _ServicePalette.border, width: 1),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: onTap,

        borderRadius: BorderRadius.circular(16),

        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: horizontal ? 90 : 174),

          child: Padding(
            padding: const EdgeInsets.all(15),

            child: horizontal ? _buildHorizontalCard() : _buildVerticalCard(),
          ),
        ),
      ),
    );
  }

  // Standard vertical card

  Widget _buildVerticalCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,

      children: [
        Row(children: [_buildIcon(), const Spacer(), _buildArrow()]),

        const SizedBox(height: 16),

        _buildTitle(),

        const SizedBox(height: 6),

        _buildDescription(),
      ],
    );
  }

  // Full-width horizontal card

  Widget _buildHorizontalCard() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,

      children: [
        _buildIcon(),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,

            children: [
              _buildTitle(),

              const SizedBox(height: 5),

              _buildDescription(),
            ],
          ),
        ),

        const SizedBox(width: 10),

        _buildArrow(),
      ],
    );
  }

  // Service icon

  Widget _buildIcon() {
    return Container(
      width: 44,
      height: 44,

      decoration: BoxDecoration(
        color: _ServicePalette.iconBackground,
        borderRadius: BorderRadius.circular(12),
      ),

      alignment: Alignment.center,

      child: Icon(service.icon, color: service.color, size: 24),
    );
  }

  // Service title

  Widget _buildTitle() {
    return Text(
      service.title,

      style: const TextStyle(
        color: _ServicePalette.primary,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.25,
      ),
    );
  }

  // Service description

  Widget _buildDescription() {
    return Text(
      service.description,

      style: const TextStyle(
        color: _ServicePalette.secondary,
        fontSize: 12,
        height: 1.5,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  // Navigation arrow

  Widget _buildArrow() {
    return const Icon(
      Icons.chevron_right_rounded,
      color: Color(0xFF94A3B8),
      size: 22,
    );
  }
}