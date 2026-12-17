import 'package:bodmas_education/profile/dashboard/screen/dashboard/student_service_detail_features/preference_list_section.dart';
import 'package:bodmas_education/services/student_dashboard_service.dart';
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
class ServiceContent extends StatefulWidget {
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
  State<ServiceContent> createState() => _ServiceContentState();
}

class _ServiceContentState extends State<ServiceContent> {
  late final ScrollController _scrollController;

  late List<dynamic> _notices;

  int _currentPage = 1;
  int _lastPage = 1;
  int _totalNotices = 0;

  bool _loadingMore = false;

  // Existing ServiceContent fields ko same names se access karne ke liye.
  StudentServiceDetail get detail => widget.detail;
  String get serviceSlug => widget.serviceSlug;
  Future<void> Function() get onRefresh => widget.onRefresh;
  TextEditingController get couponController => widget.couponController;
  CouponApplyResult? get couponResult => widget.couponResult;
  bool get applyingCoupon => widget.applyingCoupon;
  bool get creatingOrder => widget.creatingOrder;
  bool get verifyingPayment => widget.verifyingPayment;
  VoidCallback get invalidateCoupon => widget.invalidateCoupon;
  Future<void> Function() get applyCoupon => widget.applyCoupon;
  Future<void> Function() get startPayment => widget.startPayment;
  Future<void> Function(String url, {required String title})
  get openServiceUrl => widget.openServiceUrl;
  Map<int, String> get courseNames => widget.courseNames;
  bool Function() get isMounted => widget.isMounted;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    _resetNotices(widget.detail);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadIfContentIsShort();
    });
  }

  void _resetNotices(StudentServiceDetail data) {
    _notices = List<dynamic>.from(data.notices);

    final pagination = data.noticesPagination;

    _currentPage = pagination?.currentPage ?? 1;
    _lastPage = pagination?.lastPage ?? 1;
    _totalNotices = pagination?.total ?? _notices.length;
  }


  @override
  void didUpdateWidget(covariant ServiceContent oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.detail != widget.detail) {
      setState(() {
        _resetNotices(widget.detail);
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadIfContentIsShort();
      });
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.extentAfter < 300) {
      _loadMoreNotices();
    }
  }

  // Agar first page screen ki height se chhota hai,
  // to scroll karne ka wait kiye bina next page load hoga.
  void _loadIfContentIsShort() {
    if (!mounted || !_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 300) {
      _loadMoreNotices();
    }
  }

  Future<void> _loadMoreNotices() async {
    if (!mounted || _loadingMore || _currentPage >= _lastPage) {
      return;
    }

    final nextPage = _currentPage + 1;

    setState(() {
      _loadingMore = true;
    });

    try {
      final pagination =
      await StudentDashboardService.getServiceNoticesPage(
        serviceSlug,
        nextPage,
      );

      final rawItems = pagination['data'];

      final List<dynamic> newItems = rawItems is List
          ? rawItems.whereType<Map>().map(
            (item) => Map<String, dynamic>.from(item),
      ).toList()
          : <dynamic>[];

      if (!mounted) return;

      setState(() {
        // Duplicate notices avoid karo.
        final existingIds = _notices
            .whereType<Map>()
            .map((item) => item['id']?.toString())
            .whereType<String>()
            .toSet();

        for (final item in newItems) {
          final id = item['id']?.toString();

          if (id == null || !existingIds.contains(id)) {
            _notices.add(item);
            if (id != null) existingIds.add(id);
          }
        }

        _currentPage =
            int.tryParse('${pagination['current_page']}') ?? nextPage;

        _lastPage =
            int.tryParse('${pagination['last_page']}') ?? _lastPage;

        _totalNotices =
            int.tryParse('${pagination['total']}') ?? _totalNotices;
      });
    } catch (e) {
      debugPrint('NOTICE PAGINATION ERROR: $e');
    } finally {
      if (mounted) {
        setState(() {
          _loadingMore = false;
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadIfContentIsShort();
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }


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
        controller: _scrollController,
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
                  //else if and the of the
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
                if (_notices.isNotEmpty)
                  ..._notices.map(
                        (item) => NotificationSection.noticeCard(
                      item,
                      openServiceUrl: openServiceUrl,
                    ),
                  )
                else
                  ServiceUi.emptySection('No notifications available right now.'),
                if (detail.noticesPagination != null) ...[
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_loadingMore) ...[
                        const SizedBox(
                          height: 17,
                          width: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: primaryGreen,
                          ),
                        ),
                        const SizedBox(width: 9),
                        const Text(
                          'Loading more notifications...',
                          style: TextStyle(
                            color: textGrey,
                            fontSize: 11,
                          ),
                        ),
                      ] else if (_currentPage < _lastPage) ...[
                        const Text(
                          'Scroll down to load more',
                          style: TextStyle(
                            color: textGrey,
                            fontSize: 11,
                          ),
                        ),
                      ] else ...[
                        const Text(
                          'All notifications loaded',
                          style: TextStyle(
                            color: textGrey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 5),

                  Center(
                    child: Text(
                      'Showing ${_notices.length} of $_totalNotices notices',
                      style: const TextStyle(
                        color: textGrey,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ] else if (
              slug.startsWith('round_') ||
                  service.serviceType?.toLowerCase() == 'round_cutoff'
              ) ...[
                  // PREFERENCE LIST SERVICES (ROUND 1 TO ROUND 6)
                  PreferenceListSection(
                    documents: detail.cutoffDocuments,
                    openServiceUrl: openServiceUrl,
                  ),

                ] else ...[
                  // EXISTING OTHER SERVICES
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
            ]
            else ...[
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


              // if (detail.remainingMeetings > 0) ...[
              //   const SizedBox(height: 20),
              //   MeetingSection(
              //     context: context,
              //     courseNames: courseNames,
              //     isMounted: isMounted,
              //   ).remainingMeetings(detail.remainingMeetings),
              // ],
            ],

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
