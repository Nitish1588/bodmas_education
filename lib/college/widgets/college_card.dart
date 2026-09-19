import 'package:flutter/material.dart';

import '../models/college_model.dart';
import 'college_logo.dart';

class CollegeCard extends StatelessWidget {
  final CollegeModel college;
  final VoidCallback onTap;

  const CollegeCard({super.key, required this.college, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5EBE7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .045),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CollegeLogo(
                      imageUrl: college.imageUrl,
                      title: college.name,
                      size: 78,
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  college.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    height: 1.25,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF202522),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 5),

                              _TypeBadge(text: college.type ?? 'College'),
                            ],
                          ),

                          const SizedBox(height: 5),

                          Row(
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                size: 15,
                                color: Color(0xFF0B6E5D).withValues(alpha: 0.75),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  college.displayLocation,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    height: 1.3,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF737A76),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Container(
                  width: double.infinity,
                  height: 1,
                  color: const Color(0xFFF0F2F1),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: _InfoItem(
                        icon: Icons.school_rounded,
                        title: 'Course',
                        value: _courseName(),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: _InfoItem(
                        icon: Icons.location_on_rounded,
                        title: 'State',
                        value: college.state?.name ?? 'N/A',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F8F6),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFF0B6E5D).withValues(alpha: 0.18),
                      width: 1,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(14),
                      splashColor: const Color(0xFF0B6E5D).withValues(alpha: 0.08),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'View College Details',
                              style: TextStyle(
                                color: Color(0xFF0B6E5D),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B6E5D).withValues(alpha: 0.10),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_forward_rounded,
                                size: 15,
                                color: Color(0xFF0B6E5D),
                              ),
                            ),
                          ],
                        ),
                      ),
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

  String _courseName() {
    switch (college.courseId) {
      case 1:
        return 'MBBS';
      case 2:
        return 'BDS';
      case 3:
        return 'BAMS';
      case 4:
        return 'IIT';
      case 5:
        return 'IIIT';
      case 6:
        return 'GFIT';
      case 7:
        return 'NIT';
      case 8:
        return 'CSAB SPECIAL ROUND';
      case 9:
        return 'DASA';
      case 10:
        return 'UP';
      case 11:
        return 'WBJEE';
      case 12:
        return 'AICTE';
      case 14:
        return 'Engineering';
      case 15:
        return 'MD/MS';
      case 16:
        return 'MDS';
      case 17:
        return 'AYUSH (BAMS/BHMS/BUMS)';
      case 18:
        return 'BUMS';
      case 19:
        return 'BHMS';
      case 20:
        return 'VETERINARY';
      case 21:
        return 'DNB';
      case 22:
        return 'NBE DIPLOMA';
      case 23:
        return 'DM MCH';
      case 25:
        return 'Consultant Neet UG';
      case 26:
        return 'Consultant Neet PG';
      case 28:
        return 'Neet PG Counselling';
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
        return 'BE/B.TECH';
      case 35:
        return 'BsC Nursing';

      default:
        return college.courseId != null
            ? 'Course ${college.courseId}'
            : 'Multiple';
    }
  }

}

class _TypeBadge extends StatelessWidget {
  final String text;

  const _TypeBadge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 80),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF6EC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: Color(0xFF2E7D5B),
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 43,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9F7),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFE9EEEA)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF0B6E5D).withValues(alpha: 0.75)),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 8.5,
                    color: Color(0xFF8A918D),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3F4742),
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
