import 'dart:async';
import 'package:bodmas_education/event/event_screen.dart';
import 'package:bodmas_education/home/carousel/premium_carousel_widget.dart';
import 'package:bodmas_education/home/blog/quick_blog_section.dart';
import 'package:bodmas_education/home/quick_event.dart';
import 'package:bodmas_education/home/quick_notification_widget.dart';
import 'package:bodmas_education/notification/notification_screen.dart';
import 'package:flutter/material.dart';
import '../college/screens/college_screen.dart';
import 'college_home_section.dart';
import 'home_cutoff_card.dart';
import 'home_services_section.dart';
import '../mainmenu/main_menu.dart';
import '../starts/services/update_service.dart';
import 'carousel/carousel_model.dart';
import 'carousel/carousel_service.dart';
import 'package:upgrader/upgrader.dart';
import 'mentor_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<CarouselModel> banners = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBanners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      UpdateService.checkForUpdate(context);
    });
  }

  Future<void> loadBanners() async {
    try {
      banners = await CarouselService.fetchBanners();
    } catch (e) {
      debugPrint(e.toString());
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return UpgradeAlert(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAF9),
        //appBar: AppBar(title: const Text("Home")),
        appBar: AppBar(
          title: Row(
            children: [Image.asset('assets/images/logo.webp', height: 40)],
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
        ),

        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(1),

            child: Column(
              children: [
                isLoading
                    ? const SizedBox(
                        height: 150,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : PremiumCarouselWidget(data: banners),

                const SizedBox(height: 20),

                QuickNotificationSection(
                  onViewAll: () {
                    /// Navigate Notification Screen
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MainMenu(initialIndex: 2),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 40),

                HomeServicesSection(),

                const SizedBox(height: 30),

                QuickBlogSection(
                  onViewAll: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MainMenu(initialIndex: 6),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                const MentorCard(),

                const SizedBox(height: 30),

                CollegeHomeSection(
                  onViewAll: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CollegeScreen()),
                    );
                  },
                ),

                const SizedBox(height: 30),

                const HomeCutoffCard(),

                const SizedBox(height: 30),
                QuickEventSection(
                  onViewAll: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const EventScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
