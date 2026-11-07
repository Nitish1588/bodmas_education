import 'package:bodmas_education/college_fee/screens/pg_college_finder_screen.dart';
import 'package:bodmas_education/counsellingguidance/counsellingguidance_screen.dart';
import 'package:bodmas_education/cutoff/cut_off.dart';
import 'package:bodmas_education/education_loan/education_loan_eligibility_screen.dart';
import 'package:bodmas_education/education_loan_screen.dart';
import 'package:bodmas_education/meeting/meeting_screen.dart';
import 'package:bodmas_education/notification/notification_screen.dart';
import 'package:flutter/material.dart';
import 'package:bodmas_education/Mentorship/mentorship.dart';
import 'package:url_launcher/url_launcher.dart';
import '../college/screens/college_screen.dart';
import '../widgets/customwebview_screen.dart';

/// ✅ MODEL (No more Map errors)
class ServiceModel {
  final String title;
  final IconData icon;
  final Color color;
  final Widget? screen;
  final String? url;

  ServiceModel({
    required this.title,
    required this.icon,
    required this.color,
    this.screen,
    this.url,
  });
}

class ServicesScreen extends StatelessWidget {
  ServicesScreen({super.key});

  /// ✅ CLEAN DATA
  final List<ServiceModel> services = [
    ServiceModel(
      title: "Notification",
      icon: Icons.notifications_active_rounded,
      color: const Color(0xFFEF4444), // Red
      screen: const NotificationScreen(),
    ),
    ServiceModel(
      title: "Meeting",
      icon: Icons.person_rounded,
      color: const Color(0xFFF59E0B), // Amber
      screen: const MeetingScreen(),
    ),
    ServiceModel(
      title: "Search your Colleges",
      icon: Icons.school_rounded,
      color: const Color(0xFF2563EB), // Royal Blue
      screen: const CollegeScreen(),
    ),
    ServiceModel(
      title: "College Fee Calculator",
      icon: Icons.school_rounded, // College aur education ko represent karne ke liye
      color: const Color(0xFFEA580C), // Indigo color (Jo professional aur academic vibe deta hai)
      screen: const PgCollegeFinderScreen(), // Aapki calculation screen ka naam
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
      color: const Color(0xFF10B981), // Emerald
      url: "https://mocktest.bodmaseducation.com/",
    ),
    ServiceModel(
      title: "Mentorship",
      icon: Icons.people_rounded,
      color: const Color(0xFF2D8C7C), // Teal Green
      screen: const MentorshipScreen(),
    ),
    ServiceModel(
      title: "Counselling",
      icon: Icons.psychology_rounded,
      color: const Color(0xFF7C3AED), // Purple
      screen: const CounsellingGuidanceScreen(),
    ),
    ServiceModel(
      title: "Cutoff",
      icon: Icons.bar_chart_rounded,
      color: const Color(0xFF6366F1), // Indigo
      screen: const CutOffScreen(),
    ),
    ServiceModel(
      title: "Loan",
      icon: Icons.account_balance_wallet_rounded,
      color: const Color(0xFF0EA5E9), // Sky Blue
      screen: const EducationLoanScreen(),
    ),

    ServiceModel(
      title: "Loan Eligibility",
      icon: Icons.assignment_turned_in_rounded, // Eligibility check ka official look dene ke liye
      color: const Color(0xFF10B981), // Emerald Green (Jo approval aur financial health ko reflect karta hai)
      screen: const EducationLoanEligibilityScreen(), // Aapki eligibility check screen ka naam
    ),


  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor: const Color(0xFFF8FAF9),
      /// APPBAR
      appBar: AppBar(
        title: const Text(
          "Services",
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationScreen(),
                ),
              );
            },
          ),
        ],
        // centerTitle: true,
        // elevation: 0,
        // flexibleSpace: Container(
        //   decoration: const BoxDecoration(
        //     gradient: LinearGradient(
        //       colors: [Color(0xFF4FACFE), Color(0xFF8E54E9)],
        //     ),
        //   ),
        // ),
      ),



      body: Padding(
        padding: const EdgeInsets.all(14),
        child: GridView.builder(
          itemCount: services.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.25,
          ),
          itemBuilder: (context, index) {
            return _ServiceCard(service: services[index]);
          },
        ),
      ),
    );
  }
}

class _ServiceCard extends StatefulWidget {
  final ServiceModel service;

  const _ServiceCard({required this.service});

  @override
  State<_ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<_ServiceCard> {
  double scale = 1;

  @override
  Widget build(BuildContext context) {
    final service = widget.service;

    return GestureDetector(
      onTapDown: (_) => setState(() => scale = 0.93),
      onTapUp: (_) => setState(() => scale = 1),
      onTapCancel: () => setState(() => scale = 1),
      onTap: () async {
        if (service.screen != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => service.screen!),
          );
        }
        else if (service.url != null) {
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
        else if (service.url != null) {
          final uri = Uri.parse(service.url!);

          if (await canLaunchUrl(uri)) {

            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        }
      },
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: scale,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),

            /// OUTER GRADIENT GLOW
            gradient: LinearGradient(
              colors: [
                service.color.withValues(alpha: 0.25),
                service.color.withValues(alpha: 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),

            boxShadow: [
              BoxShadow(
                color: service.color.withValues(alpha: 0.25),
                blurRadius: 18,
                offset: const Offset(4, 8),
              )
            ],
          ),

          child: Container(
            margin: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                /// 🔥 ICON CIRCLE
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        service.color.withValues(alpha: 0.25),
                        service.color.withValues(alpha: 0.1),
                      ],
                    ),
                  ),
                  child: Icon(
                    service.icon,
                    size: 32,
                    color: service.color,
                  ),
                ),

                const SizedBox(height: 14),

                /// 📝 TITLE
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    service.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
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
}