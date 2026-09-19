import 'package:flutter/material.dart';
import '../cutoff/cut_off.dart';

class HomeCutoffCard extends StatelessWidget {
  const HomeCutoffCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // HEADER
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: const BoxDecoration(
                  color: Color(0xFFE5F6F2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bar_chart_rounded,
                  color: Color(0xFF159A86),
                  size: 22,
                ),
              ),

              const SizedBox(width: 11),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Check Your Cutoff",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF202020),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Know where you stand",
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              // YEAR BADGE
              // Container(
              //   padding: const EdgeInsets.symmetric(
              //     horizontal: 8,
              //     vertical: 5,
              //   ),
              //   decoration: BoxDecoration(
              //     color: const Color(0xFFE5F6F2),
              //     borderRadius: BorderRadius.circular(7),
              //   ),
              //   child: const Text(
              //     "2023–25",
              //     style: TextStyle(
              //       fontSize: 9.5,
              //       fontWeight: FontWeight.w700,
              //       color: Color(0xFF159A86),
              //     ),
              //   ),
              // ),
            ],
          ),

          const SizedBox(height: 13),

          // CURIOSITY
          const Text(
            "Is your score enough for your dream college?",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF303030),
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            "Compare previous year cutoffs and find out "
                "which colleges you can target.",
            style: TextStyle(
              fontSize: 11.5,
              height: 1.4,
              color: Color(0xFF777777),
            ),
          ),

          const SizedBox(height: 11),

          // FEATURES
          Row(
            children: [
              _cutoffFeature(
                Icons.location_on_outlined,
                "State Wise",
              ),
              const SizedBox(width: 12),
              _cutoffFeature(
                Icons.school_outlined,
                "College Wise",
              ),
              const SizedBox(width: 12),
              _cutoffFeature(
                Icons.swap_vert_rounded,
                "Round Wise",
              ),
            ],
          ),

          const SizedBox(height: 14),

          // BUTTON
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CutOffScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF159A86),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Check Cutoff",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 17,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cutoffFeature(
      IconData icon,
      String title,
      ) {
    return Expanded(
      child: Row(
        children: [
          const SizedBox(width: 1),

          Icon(
            icon,
            color: const Color(0xFF159A86),
            size: 16,
          ),

          const SizedBox(width: 4),

          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                color: Color(0xFF555555),
              ),
            ),
          ),
        ],
      ),
    );
  }
}