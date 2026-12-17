
import 'package:flutter/material.dart';

import '../Mentorship/mentorship.dart';
import '../college/screens/college_screen.dart';
import '../college_fee/screens/pg_college_finder_screen.dart';
import '../counsellingguidance/counsellingguidance_screen.dart';
import '../cutoff/cut_off.dart';
import '../education_loan/education_loan_eligibility_screen.dart';
import '../meeting/meeting_screen.dart';
import '../notification/notification_screen.dart';
import '../service/service_screen.dart';
import '../widgets/customwebview_screen.dart';

// Retain existing imports for:
// PgCollegeFinderScreen
// EducationLoanEligibilityScreen

class HomeServicesSection extends StatelessWidget {
  const HomeServicesSection({super.key});

  static const Color primaryColor = Color(0xFF0B6E5D);

  static final List<ServiceModel> services = [
    ServiceModel(
      title: "Alerts",
      icon: Icons.notifications_none_rounded,
      color: primaryColor,
      screen: const NotificationScreen(),
    ),
    ServiceModel(
      title: "Colleges",
      icon: Icons.school_outlined,
      color: primaryColor,
      screen: const CollegeScreen(),
    ),
    ServiceModel(
      title: "Cutoffs",
      icon: Icons.bar_chart_rounded,
      color: primaryColor,
      screen: const CutOffScreen(),
    ),
    ServiceModel(
      title: "Fee Calculator",
      icon: Icons.calculate_outlined,
      color: primaryColor,
      screen: const PgCollegeFinderScreen(),
    ),
    ServiceModel(
      title: "Expert Talk",
      icon: Icons.support_agent_rounded,
      color: primaryColor,
      screen: const MeetingScreen(),
    ),
    ServiceModel(
      title: "Counselling",
      icon: Icons.psychology_outlined,
      color: primaryColor,
      screen: const CounsellingGuidanceScreen(),
    ),
    ServiceModel(
      title: "Mentorship",
      icon: Icons.groups_outlined,
      color: primaryColor,
      screen: const MentorshipScreen(),
    ),
    ServiceModel(
      title: "Student Hub",
      icon: Icons.dashboard_outlined,
      color: primaryColor,
      url: "https://bodmaseducation.com/student/login/",
    ),
    ServiceModel(
      title: "Mock Tests",
      icon: Icons.quiz_outlined,
      color: primaryColor,
      url: "https://mocktest.bodmaseducation.com/",
    ),
    ServiceModel(
      title: "Loan Eligibility",
      icon: Icons.fact_check_outlined,
      color: primaryColor,
      screen: const EducationLoanEligibilityScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 6,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textSize =
          MediaQuery.textScalerOf(context).scale(11);

          final minItemWidth =
              60.0 * (textSize / 11).clamp(1.0, 3.0);

          final columns = (constraints.maxWidth / minItemWidth)
              .floor()
              .clamp(1, 5)
              .toInt();

          final rowCount = (services.length / columns).ceil();

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(rowCount, (rowIndex) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: rowIndex == rowCount - 1 ? 0 : 10,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(columns, (columnIndex) {
                    final index =
                        rowIndex * columns + columnIndex;

                    return Expanded(
                      child: index < services.length
                          ? _HomeServiceItem(
                        service: services[index],
                      )
                          : const SizedBox.shrink(),
                    );
                  }),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

class _HomeServiceItem extends StatelessWidget {
  final ServiceModel service;

  const _HomeServiceItem({
    required this.service,
  });

  void _openService(BuildContext context) {
    final Widget destination;

    if (service.screen != null) {
      destination = service.screen!;
    } else if (service.url != null) {
      destination = CustomWebViewScreen(
        url: service.url!,
        title: service.title,
        enableCleaner: true,
      );
    } else {
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => destination,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    const primaryColor = Color(0xFF0B6E5D);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () => _openService(context),
        borderRadius: BorderRadius.circular(10),
        splashColor: primaryColor.withValues(alpha: 0.08),
        highlightColor: primaryColor.withValues(alpha: 0.04),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 2,
            vertical: 4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Ink(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF173D35)
                      : const Color(0xFFEAF4F1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  service.icon,
                  size: 22,
                  color: isDark
                      ? const Color(0xFF80D8C4)
                      : primaryColor,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                service.title,
                softWrap: true,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.2,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
