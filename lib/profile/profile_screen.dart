import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../cutoff/model/purchased_cutoff_model.dart';
import '../cutoff/service/purchased_cutoff_service.dart';
import '../cutoff/widgets/purchased_cutoff_card.dart';
import '../login/login_screen.dart';
import '../login/services/auth_service.dart';
import '../login/services/session.dart';
import '../notification-service.dart';
import '../notification/notification_screen.dart';
import '../widgets/app_snackbar.dart';
import 'booking/booked_model.dart';
import 'booking/booking_controller.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final BookingController bookingController = BookingController();
  List<BookingModel> bookings = [];
  bool isLoading = true;

  List<PurchasedCutoffModel> purchasedCutoffs = [];

  bool isCutoffLoading = true;

  @override
  void initState() {
    super.initState();
    loadBookings();
    loadPurchasedCutoffs();
  }

  Future<void> openMap(String location) async {
    final Uri url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(location)}',
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> loadBookings() async {
    setState(() {
      isLoading = true;
    });

    try {
      bookings = await bookingController.getBookings();

      for (var booking in bookings) {
        /// Meeting datetime
        DateTime meetingDateTime = DateFormat(
          "yyyy-MM-dd hh:mm a",
        ).parse("${booking.date} ${booking.time}");

        /// Past meetings skip
        if (meetingDateTime.isAfter(DateTime.now())) {
          await NotificationService.scheduleMeetingReminder(
            id: booking.id,
            meetingTime: meetingDateTime,
            course: booking.course,
          );
        }
      }
    } catch (e) {
      print("LOAD ERROR: $e");
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> loadPurchasedCutoffs() async {
    try {
      final token = await Session.getToken();

      if (token == null) return;

      final data = await PurchasedCutoffService().getPurchasedCutoffs(
        token: token,
      );

      setState(() {
        purchasedCutoffs = data;
      });
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() {
        isCutoffLoading = false;
      });
    }
  }

  Widget buildViewTile(String label, String value, IconData icon) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.blue),
      title: Text(label),
      subtitle: Text(value),
    );
  }

  /// Purchase Tile UI
  Widget buildBookingCard(BookingModel item) {
    final isOnline = item.type.toLowerCase() == "online";

    Color statusColor = item.status.toLowerCase() == "confirmed"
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
        border: Border.all(color: Color(0xFFD7EEE8)),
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
          ///================ HEADER =================
          Row(
            children: [
              /// COURSE ICON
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

              /// TITLE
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

              /// STATUS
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

          ///================ TIME & TYPE =================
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

          ///================ LOCATION =================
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

          ///================ JOIN BUTTON =================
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

  Future<void> _refreshData() async {
    setState(() {
      isLoading = true;
      isCutoffLoading = true;
    });

    await Future.wait([loadBookings(), loadPurchasedCutoffs()]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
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
      body: RefreshIndicator(
        color: const Color(0xFF0B6E5D),
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// 🔥 Top Card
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
                                (Session.user?["name"] ?? "U")
                                    .toString()
                                    .substring(0, 2)
                                    .toUpperCase(),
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

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Session.user?["name"] ?? "",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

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

                          const SizedBox(height: 6),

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
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              /// 🔥 Details Section
              if ((Session.user?["address"] ?? "").toString().isNotEmpty ||
                  (Session.user?["gender"] ?? "").toString().isNotEmpty ||
                  (Session.user?["dob"] ?? "").toString().isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 15),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      if ((Session.user?["address"] ?? "")
                          .toString()
                          .isNotEmpty)
                        buildViewTile(
                          "Address",
                          Session.user?["address"],
                          Icons.location_on,
                        ),

                      if ((Session.user?["gender"] ?? "").toString().isNotEmpty)
                        buildViewTile(
                          "About",
                          Session.user?["gender"],
                          Icons.info,
                        ),

                      if ((Session.user?["dob"] ?? "").toString().isNotEmpty)
                        buildViewTile(
                          "DOB",
                          Session.user?["dob"],
                          Icons.calendar_today,
                        ),
                    ],
                  ),
                ),

              // const SizedBox(height: 16),
              //   Container(
              //     padding: const EdgeInsets.all(16),
              //     decoration: BoxDecoration(
              //       color: Colors.white,
              //       borderRadius: BorderRadius.circular(16),
              //       boxShadow: const [
              //         BoxShadow(
              //           color: Colors.black12,
              //           blurRadius: 10,
              //           offset: Offset(0, 4),
              //         )
              //       ],
              //     ),
              //     child: Column(
              //       children: [
              //
              //           buildViewTile("Address", Session.user?["address"]?? "Not Available"  , Icons.location_on,),
              //
              //
              //           buildViewTile("About",Session.user?["gender"] ?? "Not Available",Icons.info,),
              //
              //
              //           buildViewTile("DOB",Session.user?["dob"] ?? "Not Available",Icons.calendar_today,),
              //       ],
              //     ),
              //   ),
              const SizedBox(height: 20),

              /// My Purchases Section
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
                  border: Border.all(color: Color(0xFFD7EEE8)),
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
                      ///================ HEADER =================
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

                      ///================ TABS =================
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

                      ///================ TAB VIEWS =================
                      Expanded(
                        child: TabBarView(
                          children: [
                            ///================ MEETINGS =================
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

                            ///================ CUTOFFS =================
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

             // const SizedBox(height: 15),

              /// Help & Privacy
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: const Text("Help"),
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.white,
                          isScrollControlled: false,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                          builder: (context) {
                            return SafeArea(
                              child: Material(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(24),
                                  ),

                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(height: 10),

                                    // Drag Handle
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
                                      style: TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 18),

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
                                        style: TextStyle(
                                            fontWeight: FontWeight.w600),
                                      ),
                                      subtitle: const Text(
                                        "App, Login, Payment, Bug etc.",
                                      ),
                                      trailing: const Icon(
                                          Icons.arrow_forward_ios, size: 16),
                                      onTap: () async {
                                        Navigator.pop(context);

                                        final Uri url = Uri.parse(
                                          "https://wa.me/919205328795?text=${Uri
                                              .encodeComponent(
                                              "Hi, I need help regarding a technical issue.")}",
                                        );

                                        await launchUrl(
                                          url,
                                          mode: LaunchMode.externalApplication,
                                        );
                                      },
                                    ),

                                    const Divider(height: 1),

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
                                        style: TextStyle(
                                            fontWeight: FontWeight.w600),
                                      ),
                                      subtitle: const Text(
                                        "Admission, Courses & Career Guidance",
                                      ),
                                      trailing: const Icon(
                                          Icons.arrow_forward_ios, size: 16),
                                      onTap: () async {
                                        Navigator.pop(context);

                                        final Uri url = Uri.parse(
                                          "https://wa.me/919311209952?text=${Uri
                                              .encodeComponent(
                                              "Hi, I need counselling regarding admission/courses.")}",
                                        );

                                        await launchUrl(
                                          url,
                                          mode: LaunchMode.externalApplication,
                                        );
                                      },
                                    ),

                                    const SizedBox(height: 16),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const Divider(height: 1),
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

              /// Logout Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    String? token = await Session.getToken();

                    if (token != null) {
                      await AuthService.logout(token);
                    }

                    await Session.clear(); // 🔥 VERY IMPORTANT

                    AppSnackBar.show(
                      context,
                      message: "Log-Out Successfully",
                      type: SnackBarType.success,
                    );

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text("Logout"),
                ),
              ),

              //               const SizedBox(height: 20),
              //               SizedBox(
              //                 width: double.infinity,
              //                 child: ElevatedButton(
              //                   onPressed: () async {
              //                     await NotificationService.showTestNotification();
              // await NotificationService.showTestNotificationAfter5Sec();
              //
              //                   },
              //                   style: ElevatedButton.styleFrom(
              //                     foregroundColor: Colors.white,
              //                     backgroundColor: Colors.red,
              //                     padding: const EdgeInsets.symmetric(vertical: 14),
              //                   ),
              //                   child: const Text("demo check"),
              //                 ),
              //               ),
            ],
          ),
        ),
      ),
    );
  }
}
