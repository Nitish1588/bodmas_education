import 'package:flutter/material.dart';
import 'package:bodmas_education/profile/dashboard/meeting/dashboard_meeting_booking.dart';
import 'package:bodmas_education/profile/models/dashboard_service_model.dart';
import 'package:bodmas_education/profile/models/student_payment_model.dart';
import 'common_ui.dart';
import 'cutoff_section.dart';
import 'notification_section.dart';
import 'payment_section.dart';
import 'video_meeting_section.dart';
import 'service_theme.dart';

// Entry point for the original slugs/access-based view composition.
// Stateless: all existing screen state and callbacks stay in the parent.
class ServiceContent extends StatelessWidget {
  final StudentServiceDetail detail;
  final String serviceSlug;
  final Future<void> Function() onRefresh;
  final TextEditingController couponController;
  final CouponApplyResult? couponResult;
  final bool applyingCoupon;
  final bool creatingOrder;
  final bool verifyingPayment;
  final VoidCallback invalidateCoupon;
  final Future<void> Function() applyCoupon;
  final Future<void> Function() startPayment;
  final Future<void> Function(String url, {required String title}) openServiceUrl;
  final Map<int, String> courseNames;
  final bool Function() isMounted;

  const ServiceContent({
    super.key,
    required this.detail,
    required this.serviceSlug,
    required this.onRefresh,
    required this.couponController,
    required this.couponResult,
    required this.applyingCoupon,
    required this.creatingOrder,
    required this.verifyingPayment,
    required this.invalidateCoupon,
    required this.applyCoupon,
    required this.startPayment,
    required this.openServiceUrl,
    required this.courseNames,
    required this.isMounted,
  });

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    final service = detail.service;
    final isUnlocked = detail.hasAccess;

    final slug = serviceSlug.toLowerCase();

    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ServiceUi.serviceCard(service, isUnlocked: isUnlocked),

            const SizedBox(height: 20),

            // PAYMENT SECTION ONLY FOR LOCKED SERVICES.
            if (!isUnlocked) ...[
              PaymentSection(
                couponController: couponController,
                couponResult: couponResult,
                applyingCoupon: applyingCoupon,
                creatingOrder: creatingOrder,
                verifyingPayment: verifyingPayment,
                applyCoupon: applyCoupon,
                startPayment: startPayment,
                invalidateCoupon: invalidateCoupon,
              ).couponCard(service),
              const SizedBox(height: 20),
            ],

            // Only expose paid content after the backend confirms access.
            if (isUnlocked) ...[
              if (slug == 'cut-off') ...[
                ServiceUi.sectionHeading(
                  'Available Cut-Off Documents',
                  Icons.inventory_2_outlined,
                ),
                const SizedBox(height: 12),
                if (detail.packages.isNotEmpty)
                  ...detail.packages.map(
                    (item) => CutoffSection.documentCard(
                      item,
                      openServiceUrl: openServiceUrl,
                    ),
                  )
                else if (detail.cutoffDocuments.isNotEmpty)
                  ...detail.cutoffDocuments.map(
                    (item) => CutoffSection.documentCard(
                      item,
                      openServiceUrl: openServiceUrl,
                    ),
                  )
                else
                  ServiceUi.emptySection(
                    'No cut-off documents available right now.',
                  ),
              ] else if (slug == 'notification-alert') ...[
                ServiceUi.sectionHeading(
                  'Latest Notifications',
                  Icons.notifications_active_outlined,
                ),
                const SizedBox(height: 12),
                if (detail.notices.isNotEmpty)
                  ...detail.notices.map(
                    (item) => NotificationSection.noticeCard(
                      item,
                      openServiceUrl: openServiceUrl,
                    ),
                  )
                else
                  ServiceUi.emptySection('No notifications available right now.'),
                if (detail.noticesPagination != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Showing ${detail.notices.length} of '
                      '${detail.noticesPagination!.total} notices'
                      '${detail.noticesPagination!.hasMorePages ? ' • More available' : ''}',
                      style: const TextStyle(color: textGrey, fontSize: 10),
                    ),
                  ),
                ],
              ] else ...[
                if (detail.packages.isNotEmpty) ...[
                  ServiceUi.dynamicSection(
                    title: 'Available Packages',
                    icon: Icons.inventory_2_outlined,
                    items: detail.packages,
                  ),
                  const SizedBox(height: 20),
                ],
                if (detail.notices.isNotEmpty) ...[
                  ServiceUi.dynamicSection(
                    title: 'Important Notices',
                    icon: Icons.notifications_active_outlined,
                    items: detail.notices,
                  ),
                  const SizedBox(height: 20),
                ],
              ],
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: gold.withValues(alpha: 0.45)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, color: Color(0xFFAD8300)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Unlock this service to access its documents and updates.',
                        style: TextStyle(
                          color: textGrey,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // VIDEO MEETING BOOKING - DASHBOARD FLOW
            if (slug == 'video-meeting-with-ashok-sir' &&
                isUnlocked) ...[
              const SizedBox(height: 20),

              DashboardMeetingBooking(
                remainingMeetings: detail.remainingMeetings,
                onBookingSuccess: onRefresh,
              ),

              // Consultation history
              const SizedBox(height: 20),

              ServiceUi.sectionHeading(
                'Consultation History',
                Icons.history_rounded,
              ),

              const SizedBox(height: 12),

              if (slug == 'video-meeting-with-ashok-sir') ...[
                const SizedBox(height: 20),

                if (detail.consultations.isNotEmpty)
                  MeetingSection(
                    context: context,
                    courseNames: courseNames,
                    isMounted: isMounted,
                  ).history(detail.consultations)
                else
                  ServiceUi.emptySection('No meetings booked yet.'),
              ] else if (detail.consultations.isNotEmpty) ...[
                const SizedBox(height: 20),
                ServiceUi.dynamicSection(
                  title: 'Consultations',
                  icon: Icons.support_agent_rounded,
                  items: detail.consultations,
                ),
              ],


              if (detail.remainingMeetings > 0) ...[
                const SizedBox(height: 20),
                MeetingSection(
                  context: context,
                  courseNames: courseNames,
                  isMounted: isMounted,
                ).remainingMeetings(detail.remainingMeetings),
              ],
            ],

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
