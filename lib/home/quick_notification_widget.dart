import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import '../notification/notification_service.dart';
import '../widgets/rotating_waves.dart';

class QuickNotificationSection extends StatefulWidget {
  final VoidCallback? onViewAll;

  const QuickNotificationSection({super.key, this.onViewAll});

  @override
  State<QuickNotificationSection> createState() =>
      _QuickNotificationSectionState();
}

class _QuickNotificationSectionState extends State<QuickNotificationSection> {
  final ScrollController _scrollController = ScrollController();

  List<dynamic> notifications = [];

  Timer? autoScrollTimer;

  bool isUserScrolling = false;
  bool isLoading = true;
  bool hasError = false;
  String errorMessage = "";
  @override
  void initState() {
    super.initState();

    fetchNotifications();

    _scrollController.addListener(() {
      /// user manually scroll
      if (_scrollController.position.isScrollingNotifier.value) {
        pauseAutoScroll();
      }
    });
  }

  Future<void> downloadAndOpenPDF(String url) async {
    try {
      final dir = await getTemporaryDirectory();

      final filePath = "${dir.path}/${url.split('/').last}";

      await Dio().download(url, filePath);

      await OpenFile.open(filePath);
    } catch (e) {
      debugPrint("PDF Error: $e");
    }
  }

  Future<void> fetchNotifications() async {
    try {
      setState(() {
        isLoading = true;
        hasError = false;
        errorMessage = "";
      });

      final data = await NotificationService.fetchNotifications();

      data.sort((a, b) {
        return DateTime.parse(
          b['created_at'],
        ).compareTo(DateTime.parse(a['created_at']));
      });

      if (mounted) {
        setState(() {
          notifications = data;
          isLoading = false;
        });

        startAutoScroll();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
          hasError = true;
          errorMessage = "No internet connection or server error";
        });
      }
    }
  }

  /// AUTO SCROLL
  void startAutoScroll() {
    autoScrollTimer?.cancel();

    autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_scrollController.hasClients) return;

      if (isUserScrolling) return;

      double current = _scrollController.offset;

      double max = _scrollController.position.maxScrollExtent;

      double next = current + 70;

      if (next >= max) {
        next = 0;
      }

      _scrollController.animateTo(
        next,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
      );
    });
  }

  /// USER SCROLL HANDLE
  void pauseAutoScroll() {
    isUserScrolling = true;

    Future.delayed(const Duration(seconds: 3), () {
      isUserScrolling = false;
    });
  }

  @override
  void dispose() {
    autoScrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SizedBox(
        height: 160,
        child: Center(
          child: RotatingWaves(
            size: 150,
            color: Color(0xFF2D8C7C),
            centered: true,
          ),
        ),
      );
    }

    if (hasError) {
      return SizedBox(
        height: 160,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 42, color: Colors.grey),
              const SizedBox(height: 10),
              const Text(
                "You're offline",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 5),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D8C7C),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: fetchNotifications,
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    if (notifications.isEmpty) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            children: [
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
                      blurRadius: 12,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),

              const SizedBox(width: 15),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Notifications",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Latest announcements & updates",
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),

              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: widget.onViewAll,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEAF8F5), Color(0xFFD8F3EC)],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: const Color(0xFFBFE8DF)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "View All",
                        style: TextStyle(
                          color: Color(0xFF2D8C7C),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 3),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 13,
                        color: Color(0xFF2D8C7C),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          /// LIST
          SizedBox(
            height: 165,
            child: NotificationListener<UserScrollNotification>(
              onNotification: (notification) {
                if (notification.direction != ScrollDirection.idle) {
                  pauseAutoScroll();
                }
                return true;
              },
              child: ListView.builder(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final item = notifications[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// Timeline
                        Column(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF2D8C7C),
                              ),
                            ),
                            Container(
                              width: 1.5,
                              height: 58,
                              color: const Color(0xFFD6ECE7),
                            ),
                          ],
                        ),

                        const SizedBox(width: 14),

                        /// Notification Card
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white,
                                  Color(0xFFF7FCFB),
                                  Color(0xFFEAF8F5),
                                ],
                              ),
                              border: Border.all(
                                color: const Color(0xFFD7EEE8),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF2D8C7C,
                                  ).withValues(alpha: .08),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item["title"] ?? "",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      height: 1.4,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 10),

                                if (item["file"] != null &&
                                    item["file"].toString().isNotEmpty)
                                  InkWell(
                                    onTap: () {
                                      final pdfUrl =
                                          "https://bodmaseducation.com/storage/notices/${item['file']}";

                                      downloadAndOpenPDF(pdfUrl);
                                    },
                                    borderRadius: BorderRadius.circular(25),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFF63C5B5),
                                            Color(0xFF2D8C7C),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.picture_as_pdf_rounded,
                                            color: Colors.white,
                                            size: 15,
                                          ),
                                          SizedBox(width: 5),
                                          Text(
                                            "View",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
