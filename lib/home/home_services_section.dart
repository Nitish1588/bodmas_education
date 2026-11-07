import 'package:flutter/material.dart';
import '../Mentorship/mentorship.dart';
import '../college/screens/college_screen.dart';
import '../counsellingguidance/counsellingguidance_screen.dart';
import '../cutoff/cut_off.dart';
import '../education_loan_screen.dart';
import '../meeting/meeting_screen.dart';
import '../notification/notification_screen.dart';
import '../service/service_screen.dart';
import '../widgets/customwebview_screen.dart';

class HomeServicesSection extends StatelessWidget {
  HomeServicesSection({super.key});

  final List<ServiceModel> services = [
    ServiceModel(
      title: "Notification",
      icon: Icons.notifications_active_rounded,
      color: const Color(0xFFEF4444),
      screen: const NotificationScreen(),
    ),
    ServiceModel(
      title: "Meeting",
      icon: Icons.person_rounded,
      color: const Color(0xFFF59E0B),
      screen: const MeetingScreen(),
    ),
    ServiceModel(
      title: "Colleges",
      icon: Icons.school_rounded,
      color: const Color(0xFF2563EB), // Royal Blue
      screen: const CollegeScreen(),
    ),
    ServiceModel(
      title: "Student Portal",
      icon: Icons.dashboard_rounded, // Ya Icons.person_pin_rounded
      color: const Color(0xFFEC4899), // Pink
      url: "https://bodmaseducation.com/student/login/",
    ),
    ServiceModel(
      title: "Mock Test",
      icon: Icons.quiz_rounded,
      color: const Color(0xFF10B981),
      url: "https://mocktest.bodmaseducation.com/",
    ),
    ServiceModel(
      title: "Mentorship",
      icon: Icons.people_rounded,
      color: const Color(0xFF2D8C7C),
      screen: const MentorshipScreen(),
    ),
    ServiceModel(
      title: "Counselling",
      icon: Icons.psychology_rounded,
      color: const Color(0xFF7C3AED),
      screen: const CounsellingGuidanceScreen(),
    ),
    ServiceModel(
      title: "Cutoff",
      icon: Icons.bar_chart_rounded,
      color: const Color(0xFF6366F1),
      screen: const CutOffScreen(),
    ),
    ServiceModel(
      title: "Loan",
      icon: Icons.account_balance_wallet_rounded,
      color: const Color(0xFF0EA5E9),
      screen: const EducationLoanScreen(),
    ),

  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        physics: const BouncingScrollPhysics(),
        itemCount: services.length,
        separatorBuilder: (_, __) => const SizedBox(width: 18),
        itemBuilder: (context, index) {
          return _HomeServiceItem(
            service: services[index],
          );
        },
      ),
    );
  }
}

class _HomeServiceItem extends StatefulWidget {
  final ServiceModel service;

  const _HomeServiceItem({
    required this.service,
  });

  @override
  State<_HomeServiceItem> createState() => _HomeServiceItemState();
}

class _HomeServiceItemState extends State<_HomeServiceItem> {
  double scale = 1;

  Future<void> _openService() async {
    final service = widget.service;

    if (service.screen != null) {
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => service.screen!,
        ),
      );
    } else if (service.url != null) {
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CustomWebViewScreen(
            url: service.url!,
            title: service.title,
            enableCleaner: true,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;

    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          scale = 0.90;
        });
      },
      onTapUp: (_) {
        setState(() {
          scale = 1;
        });
      },
      onTapCancel: () {
        setState(() {
          scale = 1;
        });
      },
      onTap: _openService,
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 100),
        child: SizedBox(
          width: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: service.color.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: service.color.withValues(alpha: 0.15),
                    width: 1,
                  ),
                ),
                child: Icon(
                  service.icon,
                  size: 24,
                  color: service.color,
                ),
              ),

              const SizedBox(height: 7),

              Text(
                service.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF333333),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}