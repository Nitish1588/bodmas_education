import 'package:bodmas_education/profile/widgets/complete_profile_sheet.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../cutoff/model/purchased_cutoff_model.dart';
import '../cutoff/service/purchased_cutoff_service.dart';
import '../cutoff/widgets/purchased_cutoff_card.dart';
import '../login/login_screen.dart';
import '../login/services/auth_service.dart';
import '../login/services/session.dart';
import '../services/notification_service.dart';
import '../notification/notification_screen.dart';
import '../widgets/app_snackbar.dart';
import 'booking/booked_model.dart';
import 'booking/booking_controller.dart';
import 'dashboard/screen/payment_history_screen.dart';
import 'dashboard/screen/dashboard/premium_services_screen.dart';
import 'dashboard/screen/required_documents_screen.dart';
import 'dashboard/screen/terms_conditions_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // ============================================================
  // CONTROLLERS
  // ============================================================

  final BookingController bookingController = BookingController();

  // ============================================================
  // PROFILE / BOOKING / PURCHASE DATA
  // ============================================================

  List<BookingModel> bookings = [];
  List<PurchasedCutoffModel> purchasedCutoffs = [];

  // ============================================================
  // LOADING STATES
  // ============================================================

  bool isLoading = true;
  bool isCutoffLoading = true;
  bool isAgreeTermsLoading = true;

  // User's terms/profile completion status
  bool? agreeTerms;

  // ============================================================
  // LIFECYCLE
  // ============================================================

  @override
  void initState() {
    super.initState();

    // Load all profile-related data when screen opens.
    loadBookings();
    loadPurchasedCutoffs();
    loadProfileStatus();
  }

  // ============================================================
  // PROFILE STATUS
  // ============================================================

  /// Fetches the logged-in user's profile status.
  ///
  /// Used to determine whether the "Complete Your Profile"
  /// card should be displayed.
  Future<void> loadProfileStatus() async {
    try {
      final token = await Session.getToken();

      if (token == null) return;

      final response = await AuthService.getMe(token);

      if (response != null && response["status"] == true) {
        final student = response["student"];

        if (student is Map<String, dynamic>) {
          if (!mounted) return;

          setState(() {
            agreeTerms = student["agree_terms"] as bool?;
          });
        }
      }
    } catch (e) {
      debugPrint("PROFILE STATUS ERROR: $e");
    } finally {
      if (!mounted) return;

      setState(() {
        isAgreeTermsLoading = false;
      });
    }
  }

  // ============================================================
  // USER INITIALS
  // ============================================================

  /// Generates initials from the user's name.
  ///
  /// Examples:
  /// "Rahul Kumar" -> RK
  /// "Rahul"       -> RA
  /// "R"           -> R
  /// Empty         -> U
  String _getInitials(dynamic value) {
    final name = value?.toString().trim() ?? "";

    if (name.isEmpty) {
      return "U";
    }

    final words = name.split(RegExp(r'\s+'));

    if (words.length >= 2) {
      final first = words[0].isNotEmpty ? words[0][0] : "";
      final last = words[1].isNotEmpty ? words[1][0] : "";

      return "$first$last".toUpperCase();
    }

    if (name.length == 1) {
      return name.toUpperCase();
    }

    return name.substring(0, 2).toUpperCase();
  }

  // ============================================================
  // OPEN GOOGLE MAP
  // ============================================================

  /// Opens the given location in Google Maps.
  Future<void> openMap(String location) async {
    final Uri url = Uri.parse(
      'https://www.google.com/maps/search/?api=1'
      '&query=${Uri.encodeComponent(location)}',
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  // ============================================================
  // LOAD BOOKINGS
  // ============================================================

  /// Fetches user's booked meetings.
  ///
  /// Also schedules a notification reminder for future meetings.
  Future<void> loadBookings() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      bookings = await bookingController.getBookings();

      // Schedule reminders only for future meetings.
      for (final booking in bookings) {
        final meetingDateTime = DateFormat(
          "yyyy-MM-dd hh:mm a",
        ).parse("${booking.date} ${booking.time}");

        if (meetingDateTime.isAfter(DateTime.now())) {
          await NotificationService.scheduleMeetingReminder(
            id: booking.id,
            meetingTime: meetingDateTime,
            course: booking.course,
          );
        }
      }
    } catch (e) {
      debugPrint("LOAD BOOKINGS ERROR: $e");
    } finally {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  // ============================================================
  // LOAD PURCHASED CUTOFFS
  // ============================================================

  /// Fetches all premium cutoff purchases of the logged-in user.
  Future<void> loadPurchasedCutoffs() async {
    try {
      final token = await Session.getToken();

      if (token == null) return;

      final data = await PurchasedCutoffService().getPurchasedCutoffs(
        token: token,
      );

      if (!mounted) return;

      setState(() {
        purchasedCutoffs = data;
      });
    } catch (e) {
      debugPrint("LOAD PURCHASED CUTOFF ERROR: $e");
    } finally {
      if (!mounted) return;

      setState(() {
        isCutoffLoading = false;
      });
    }
  }

  Widget _profileOption(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget screen,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8EEE8)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          child: Row(
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF7EB),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 18, color: const Color(0xFF0B6E5D)),
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF263238),
                  ),
                ),
              ),

              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Color(0xFF9EAAA3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BOOKING CARD
  // ============================================================

  /// Builds a single booking/meeting card.
  Widget buildBookingCard(BookingModel item) {
    final bool isOnline = item.type.toLowerCase() == "online";

    // Determine status color.
    final Color statusColor = item.status.toLowerCase() == "confirmed"
        ? const Color(0xFF16A34A)
        : item.status.toLowerCase() == "pending"
        ? const Color(0xFFF59E0B)
        : const Color(0xFF64748B);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF5FCFA), Color(0xFFEAF8F5)],
        ),
        border: Border.all(color: const Color(0xFFD7EEE8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D8C7C).withValues(alpha: .08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ------------------------------------------------------
          // BOOKING HEADER
          // ------------------------------------------------------
          Row(
            children: [
              // Course icon
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF63C5B5), Color(0xFF2D8C7C)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2D8C7C).withValues(alpha: .25),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),

              const SizedBox(width: 14),

              // Course title and booking date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.course,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: Color(0xFF1E293B),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF8F5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.calendar_month_rounded,
                            size: 14,
                            color: Color(0xFF2D8C7C),
                          ),
                        ),

                        const SizedBox(width: 6),

                        Expanded(
                          child: Text(
                            "Booked on ${DateFormat('dd MMM yyyy').format(DateTime.parse(item.createdAt).toLocal())}",
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Booking status
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: statusColor.withValues(alpha: .35)),
                ),
                child: Text(
                  item.status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: .5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // ------------------------------------------------------
          // MEETING TIME & TYPE
          // ------------------------------------------------------
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FCFB),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFD7EEE8)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time_filled_rounded,
                        size: 17,
                        color: Color(0xFF2D8C7C),
                      ),

                      const SizedBox(width: 6),

                      Expanded(
                        child: Text(
                          "${item.date} • ${item.time}",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Online / Offline badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isOnline
                        ? const [Color(0xFF3B82F6), Color(0xFF2563EB)]
                        : const [Color(0xFFF59E0B), Color(0xFFEA580C)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isOnline ? Icons.wifi_rounded : Icons.location_on_rounded,
                      color: Colors.white,
                      size: 16,
                    ),

                    const SizedBox(width: 5),

                    Text(
                      item.type,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ------------------------------------------------------
          // OFFLINE MEETING LOCATION
          // ------------------------------------------------------
          if (!isOnline) ...[
            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBF5),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.place_rounded, color: Color(0xFFF59E0B)),

                  const SizedBox(width: 8),

                  Expanded(
                    child: InkWell(
                      onTap: () => openMap('28°35\'55.4"N 77°20\'37.4"E'),
                      child: Text(
                        item.location,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF2563EB),
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // ------------------------------------------------------
          // JOIN ONLINE MEETING
          // ------------------------------------------------------
          if (item.zoomLink != null && item.zoomLink!.trim().isNotEmpty) ...[
            const SizedBox(height: 18),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    "Join Online Meeting",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),

                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () async {
                    final Uri url = Uri.parse(item.zoomLink!);

                    if (await canLaunchUrl(url)) {
                      await launchUrl(
                        url,
                        mode: LaunchMode.externalApplication,
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF63C5B5), Color(0xFF2D8C7C)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2D8C7C).withValues(alpha: .25),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.videocam_rounded,
                          color: Colors.white,
                          size: 18,
                        ),

                        SizedBox(width: 6),

                        Text(
                          "Join",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // REFRESH ALL DATA
  // ============================================================

  /// Refreshes bookings, purchased cutoffs and profile status.
  Future<void> _refreshData() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        isCutoffLoading = true;
        isAgreeTermsLoading = true;
      });
    }

    await Future.wait([
      loadBookings(),
      loadPurchasedCutoffs(),
      loadProfileStatus(),
    ]);
  }

  // ============================================================
  // COMPLETE PROFILE CARD
  // ============================================================

  /// Shows the profile completion prompt when terms are not agreed.
  Widget _buildCompleteProfileCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF7EA), Colors.white],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF4CAF50).withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFF2C14E).withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.person_add_alt_1_rounded,
              color: Color(0xFF2E7D32),
              size: 27,
            ),
          ),

          const SizedBox(width: 14),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Complete Your Profile',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F2937),
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  'Add your details and personalize your notifications.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          IconButton(
            onPressed: () {
              CompleteProfileSheet.show(
                context: context,
                token: Session.token ?? '',
              );
            },
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 20),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HELP BOTTOM SHEET
  // ============================================================

  /// Displays technical and counselling support options.
  void _showHelpSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Material(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),

                // Bottom sheet drag handle
                Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  "How can we help?",
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 18),

                // Technical support
                ListTile(
                  leading: CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.green.shade50,
                    child: const Icon(
                      Icons.build_outlined,
                      color: Colors.green,
                    ),
                  ),
                  title: const Text(
                    "Technical Issue",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text("App, Login, Payment, Bug etc."),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () async {
                    Navigator.pop(context);

                    final Uri url = Uri.parse(
                      "https://wa.me/919205328795"
                      "?text=${Uri.encodeComponent("Hi, I need help regarding a technical issue.")}",
                    );

                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  },
                ),

                const Divider(height: 1),

                // Counselling support
                ListTile(
                  leading: CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.blue.shade50,
                    child: const Icon(
                      Icons.school_outlined,
                      color: Colors.blue,
                    ),
                  ),
                  title: const Text(
                    "Counselling Issue",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text("Admission, Courses & Career Guidance"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () async {
                    Navigator.pop(context);

                    final Uri url = Uri.parse(
                      "https://wa.me/919311209952"
                      "?text=${Uri.encodeComponent("Hi, I need counselling regarding admission/courses.")}",
                    );

                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  },
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  /// Logs out the user and clears local session.
  Future<void> _logout() async {
    try {
      final token = await Session.getToken();

      if (token != null) {
        await AuthService.logout(token);
      }

      // Clear all locally stored session data.
      await Session.clear();

      if (!mounted) return;

      AppSnackBar.show(
        context,
        message: "Log-Out Successfully",
        type: SnackBarType.success,
      );

      // Navigate to login and remove previous routes.
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      debugPrint("LOGOUT ERROR: $e");
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),

      // ----------------------------------------------------------
      // APP BAR
      // ----------------------------------------------------------
      appBar: AppBar(
        title: const Text("Profile"),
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
      ),

      // ----------------------------------------------------------
      // MAIN CONTENT
      // ----------------------------------------------------------
      body: RefreshIndicator(
        color: const Color(0xFF0B6E5D),
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ==================================================
              // PROFILE HEADER CARD
              // ==================================================
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF2D8C7C),
                      Color(0xFF4CB8A5),
                      Color(0xFF63C5B5),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2D8C7C).withValues(alpha: .25),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // User profile image / initials
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: .95),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .12),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white,
                        backgroundImage:
                            Session.user?["profile_photo"] != null &&
                                Session.user!["profile_photo"]
                                    .toString()
                                    .isNotEmpty
                            ? NetworkImage(Session.user!["profile_photo"])
                            : null,
                        child:
                            Session.user?["profile_photo"] == null ||
                                Session.user!["profile_photo"]
                                    .toString()
                                    .isEmpty
                            ? Text(
                                _getInitials(Session.user?["name"]),
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2D8C7C),
                                ),
                              )
                            : null,
                      ),
                    ),

                    const SizedBox(width: 18),

                    // User information
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name
                          Text(
                            Session.user?["name"] ?? "",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Mobile number
                          Row(
                            children: [
                              const Icon(
                                Icons.phone_rounded,
                                color: Colors.white,
                                size: 17,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  Session.user?["number"] ?? "",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 4),

                          // Email
                          Row(
                            children: [
                              const Icon(
                                Icons.email_rounded,
                                color: Colors.white,
                                size: 17,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  Session.user?["email"] ?? "",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 4),

                          // Course
                          if ((Session.user?["course_type"]?["name"]
                                      ?.toString() ??
                                  "")
                              .isNotEmpty)
                            Row(
                              children: [
                                const Icon(
                                  Icons.school_rounded,
                                  color: Colors.white,
                                  size: 17,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    Session.user?["course_type"]?["name"]
                                            ?.toString() ??
                                        "",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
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
              ),

              // ==================================================
              // COMPLETE PROFILE
              // ==================================================
              if (agreeTerms != true) _buildCompleteProfileCard(),
              _buildCompleteProfileCard(),
              const SizedBox(height: 8),
              Column(
                children: [
                  _profileOption(
                    context,
                    title: 'Profile Services',
                    icon: Icons.workspace_premium_outlined,
                    screen: const PremiumServicesScreen(),
                  ),

                  _profileOption(
                    context,
                    title: 'Documents',
                    icon: Icons.description_outlined,
                    screen: const RequiredDocumentsScreen(),
                  ),

                  _profileOption(
                    context,
                    title: 'Payments',
                    icon: Icons.receipt_long_outlined,
                    screen: const PaymentHistoryScreen(),
                  ),
                  _profileOption(
                    context,
                    title: 'Terms',
                    icon: Icons.gavel_outlined,
                    screen: const TermsConditionsScreen(),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // ==================================================
              // MY PURCHASES
              // ==================================================
              Container(
                height: 420,
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFFFFF),
                      Color(0xFFF6FBFA),
                      Color(0xFFEAF8F5),
                    ],
                  ),
                  border: Border.all(color: const Color(0xFFD7EEE8)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2D8C7C).withValues(alpha: .08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: DefaultTabController(
                  length: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ------------------------------------------------
                      // PURCHASE HEADER
                      // ------------------------------------------------
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF63C5B5), Color(0xFF2D8C7C)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF2D8C7C,
                                  ).withValues(alpha: .25),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.shopping_bag_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),

                          const SizedBox(width: 14),

                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "My Purchases",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "Meetings & Premium Cutoffs",
                                  style: TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // ------------------------------------------------
                      // PURCHASE TABS
                      // ------------------------------------------------
                      Container(
                        height: 56,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFD7EEE8)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: .03),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: TabBar(
                          dividerColor: Colors.transparent,

                          indicator: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF63C5B5), Color(0xFF2D8C7C)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF2D8C7C,
                                ).withValues(alpha: .25),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),

                          labelColor: Colors.white,

                          unselectedLabelColor: const Color(0xFF64748B),

                          labelStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),

                          tabs: const [
                            Tab(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.video_call_rounded, size: 18),
                                  SizedBox(width: 6),
                                  Text("Meetings"),
                                ],
                              ),
                            ),
                            Tab(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.workspace_premium_rounded,
                                    size: 18,
                                  ),
                                  SizedBox(width: 6),
                                  Text("Cutoffs"),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ------------------------------------------------
                      // TAB CONTENT
                      // ------------------------------------------------
                      Expanded(
                        child: TabBarView(
                          children: [
                            // ==========================================
                            // MEETINGS TAB
                            // ==========================================
                            isLoading
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      color: Color(0xFF2D8C7C),
                                    ),
                                  )
                                : bookings.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: const [
                                        Icon(
                                          Icons.video_call_outlined,
                                          size: 60,
                                          color: Color(0xFFB0BEC5),
                                        ),
                                        SizedBox(height: 12),
                                        Text(
                                          "No meetings booked yet",
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: Color(0xFF64748B),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : Scrollbar(
                                    radius: const Radius.circular(10),
                                    child: SingleChildScrollView(
                                      physics: const BouncingScrollPhysics(),
                                      child: Column(
                                        children: bookings
                                            .map(
                                              (item) => buildBookingCard(item),
                                            )
                                            .toList(),
                                      ),
                                    ),
                                  ),

                            // ==========================================
                            // CUTOFFS TAB
                            // ==========================================
                            isCutoffLoading
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      color: Color(0xFF2D8C7C),
                                    ),
                                  )
                                : purchasedCutoffs.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: const [
                                        Icon(
                                          Icons.workspace_premium_outlined,
                                          size: 60,
                                          color: Color(0xFFB0BEC5),
                                        ),
                                        SizedBox(height: 12),
                                        Text(
                                          "No premium cutoffs purchased",
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: Color(0xFF64748B),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : Scrollbar(
                                    radius: const Radius.circular(10),
                                    child: SingleChildScrollView(
                                      physics: const BouncingScrollPhysics(),
                                      child: Column(
                                        children: purchasedCutoffs.map((item) {
                                          return PurchasedCutoffCard(
                                            item: item,
                                            token: Session.token ?? '',
                                            downloadUrl:
                                                PurchasedCutoffService()
                                                    .downloadUrl(
                                                      item.packageId,
                                                    ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ==================================================
              // HELP & PRIVACY
              // ==================================================
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    // Help
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: const Text("Help"),
                      onTap: _showHelpSheet,
                    ),

                    const Divider(height: 1),

                    // Privacy policy
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text("Privacy Policy"),
                      onTap: () async {
                        final Uri url = Uri.parse(
                          "https://bodmaseducation.com/privacy-policy",
                        );

                        await launchUrl(url);
                      },
                    ),

                    const Divider(height: 1),

                    // Terms and conditions
                    ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: const Text("Terms & Conditions"),
                      onTap: () async {
                        final Uri url = Uri.parse(
                          "https://bodmaseducation.com/terms-conditions",
                        );

                        await launchUrl(url);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // ==================================================
              // LOGOUT BUTTON
              // ==================================================
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _logout,
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text("Logout"),
                ),
              ),
              // SizedBox(
              //   width: double.infinity,
              //   child: ElevatedButton(
              //     onPressed: () {
              //       Navigator.push(
              //         context,
              //         MaterialPageRoute(
              //           builder: (_) => const EducationLoanEligibilityScreen(),
              //         ),
              //       );
              //     },
              //     style: ElevatedButton.styleFrom(
              //       foregroundColor: Colors.white,
              //       backgroundColor: Colors.red,
              //       padding: const EdgeInsets.symmetric(vertical: 14),
              //     ),
              //     child: const Text("test"),
              //   ),
              // ),
              //
            ],
          ),
        ),
      ),
    );
  }
}
