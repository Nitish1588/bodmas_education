import 'package:bodmas_education/Mentorship/engg_mentorship.dart';
import 'package:bodmas_education/Mentorship/law_mentorship.dart';
import 'package:bodmas_education/Mentorship/management_mentorship.dart';
import 'package:bodmas_education/Mentorship/medical_mentorship.dart';
      import 'package:flutter/material.dart';

class MentorshipScreen extends StatefulWidget {
  const MentorshipScreen({super.key});

  @override
  State<MentorshipScreen> createState() => _MentorshipScreenState();
}

class _MentorshipScreenState extends State<MentorshipScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: const Text("Admission Mentorship Program"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/mentorship.webp',
                      fit: BoxFit.fitWidth,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Title
                  const Text(
                    "Difference B/W Mentorship, Teaching, Counselling, Coaching",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D8C7C),
                    ),
                  ),

                  const SizedBox(height: 5),

                  // Description
                  const Text(
                    "Mentorship, counselling, teaching, and coaching are different roles. Teaching gives knowledge, coaching builds "
                        "performance for exams, counselling helps with current academic or career decisions, and mentorship focuses on "
                        "long-term personal and career growth through guidance and experience sharing.",
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Title
                  const Text(
                    "Importance of Mentors",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),

                  const SizedBox(height: 5),

                  // Description
                  const Text(
                    "Most great achievers had mentors who guided them during their journey to success. A mentor usually works closely with"
                        " one mentee, helping shape their career and open new opportunities. Mentors share experience, give advice, and connect"
                        " mentees to the right opportunities. According to the International Coaching Federation, a mentor is an expert who "
                        "offers wisdom and guidance based on personal experience, which may include advising, counselling, and coaching.",
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: Colors.black87,
                    ),
                  ),


                  const SizedBox(height: 10),

                  mentorshipGrid(context),

                  const SizedBox(height: 10),

                  // Title
                  const Text(
                    "What Students Will Gain",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 5),
                  // Cards Grid
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _card("Enrollment In Mentorship Program",
                          "Students enroll in the mentorship program to begin their guided journey."),

                      _card("Personalized Sessions with Ashok Sir",
                          "One-on-one interaction to understand the student's background, strengths, and challenges."),

                      _card("Dedicated notification alert",
                          "Service ensuring that students get real-time updates."),

                      _card("Mock Test & Detail Analysis",
                          "Regular assessments followed by detailed analysis to identify areas of improvement."),

                      _card("Performance Tracking",
                          "Continuous monitoring of progress with feedback and corrective strategies."),

                      _card("Post-result & Admission Guidance",
                          "Support in choosing the right course, college, and career pathway after results."),

                      _card("Last 3 Year Cutoff",
                          "And Trend analysis for college selection"),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



// ---- card widget
Widget _card(String title, String desc) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border(
        left: const BorderSide(
          color: Color(0xFF2D8C7C),
          width: 4,
        ),
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF2D8C7C).withValues(alpha: 0.08),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Color(0xFF2D8C7C),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          desc,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black87,
            height: 1.45,
          ),
        ),
      ],
    ),
  );
}

Widget mentorshipGrid(BuildContext context) {
  final items = [
    {
      "title": "MEDICAL",
      "icon": Icons.medical_services_rounded,
      "page": MedicalMentorshipScreen(),
      "colors": [
        const Color(0xFF00B894),
        const Color(0xFF00CEC9),
      ],
    },
    {
      "title": "ENGINEERING",
      "icon": Icons.engineering_rounded,
      "page": EnggMentorshipScreen(),
      "colors": [
        const Color(0xFF4F46E5),
        const Color(0xFF6366F1),
      ],
    },
    {
      "title": "LAW",
      "icon": Icons.balance_rounded,
      "page": LawMentorshipScreen(),
      "colors": [
        const Color(0xFFF59E0B),
        const Color(0xFFEF4444),
      ],
    },
    {
      "title": "MANAGEMENT",
      "icon": Icons.workspace_premium_rounded,
      "page": ManagementMentorshipScreen(),
      "colors": [
        const Color(0xFF8B5CF6),
        const Color(0xFFEC4899),
      ],
    },
  ];

  return Column(
    children: [
      const SizedBox(height: 10),
      const Text(
        "Bodmas Mentorship Program",
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2D8C7C),
        ),
      ),
      const SizedBox(height: 18),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.15,
        ),
        itemBuilder: (context, index) {
          final item = items[index];

          return InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => item["page"] as Widget,
                ),
              );
            },
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: item["colors"] as List<Color>,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (item["colors"] as List<Color>)[0]
                        .withValues(alpha: .35),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -20,
                    right: -20,
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .12),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .18),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item["icon"] as IconData,
                            color: Colors.white,
                            size: 34,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item["title"] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            letterSpacing: .8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ],
  );
}