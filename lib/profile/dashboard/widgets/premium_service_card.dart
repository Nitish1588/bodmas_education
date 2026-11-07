
import 'package:flutter/material.dart';
import '../../models/dashboard_service_model.dart';

class PremiumServiceCard extends StatelessWidget {
  final DashboardService service;
  final bool unlocked;
  final VoidCallback onTap;

  const PremiumServiceCard({
    super.key,
    required this.service,
    required this.unlocked,
    required this.onTap,
  });

  static const Color primaryGreen = Color(0xFF0B6E5D);
  static const Color gold = Color(0xFFF2C14E);
  static const Color textDark = Color(0xFF263238);
  static const Color textGrey = Color(0xFF78909C);

  IconData get serviceIcon {
    switch (service.slug) {
      case 'cut-off':
        return Icons.analytics_rounded;
      case 'notification-alert':
        return Icons.notifications_active_rounded;
      case 'video-meeting-with-ashok-sir':
        return Icons.video_camera_front_rounded;
      case 'mock-test':
        return Icons.assignment_rounded;
      case 'form-filling-support':
        return Icons.description_rounded;
      case 'round_one':
        return Icons.looks_one_rounded;
      case 'round_two':
        return Icons.looks_two_rounded;
      case 'round_third':
        return Icons.looks_3_rounded;
      case 'round_four':
        return Icons.looks_4_rounded;
      case 'round_five':
        return Icons.looks_5_rounded;
      case 'round_six':
        return Icons.looks_6_rounded;
      default:
        return Icons.workspace_premium_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: unlocked
                  ? primaryGreen.withValues(alpha: 0.30)
                  : const Color(0xFFE8EEE9),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.035),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 43,
                    width: 43,
                    decoration: BoxDecoration(
                      color: unlocked
                          ? primaryGreen.withValues(alpha: 0.10)
                          : gold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      serviceIcon,
                      color: primaryGreen,
                      size: 23,
                    ),
                  ),
                  _statusBadge,
                ],
              ),
              const SizedBox(height: 13),
              Text(
                service.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textDark,
                  fontSize: 13,
                  height: 1.3,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Expanded(
                child: Text(
                  service.description?.trim().isNotEmpty == true
                      ? service.description!
                      : 'Explore this exclusive Bodmas service.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textGrey,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 36,
                child: ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: unlocked ? gold : primaryGreen,
                    foregroundColor: unlocked ? textDark : Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          unlocked
                              ? 'Access Now'
                              : 'Unlock • ${service.formattedPrice}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        unlocked
                            ? Icons.arrow_forward_rounded
                            : Icons.lock_open_rounded,
                        size: 13,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget get _statusBadge {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: unlocked
            ? const Color(0xFFE8F5E9)
            : const Color(0xFFFFF5DA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            unlocked ? Icons.check_circle_rounded : Icons.lock_rounded,
            size: 10,
            color: unlocked ? primaryGreen : const Color(0xFFAD8300),
          ),
          const SizedBox(width: 3),
          Text(
            unlocked ? 'ACTIVE' : 'LOCKED',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: unlocked ? primaryGreen : const Color(0xFFAD8300),
            ),
          ),
        ],
      ),
    );
  }
}
