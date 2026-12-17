import 'package:bodmas_education/profile/dashboard/screen/dashboard/student_service_detail_screen.dart';
import 'package:flutter/material.dart';
import '../../../../services/student_dashboard_service.dart';
import '../../../models/dashboard_service_model.dart';
import '../../widgets/premium_service_card.dart';
import '../../widgets/premium_services_header.dart';

class PremiumServicesScreen extends StatefulWidget {
  final ValueChanged<DashboardService>? onServiceTap;

  const PremiumServicesScreen({super.key, this.onServiceTap});

  @override
  State<PremiumServicesScreen> createState() => _PremiumServicesScreenState();
}

class _PremiumServicesScreenState extends State<PremiumServicesScreen> {
  static const Color primaryGreen = Color(0xFF0B6E5D);
  static const Color gold = Color(0xFFF2C14E);
  static const Color textDark = Color(0xFF263238);
  static const Color textGrey = Color(0xFF78909C);

  late Future<StudentDashboard> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  void _loadDashboard() {
    _dashboardFuture = StudentDashboardService.getDashboard();
  }

  Future<void> _refresh() async {
    setState(_loadDashboard);

    try {
      await _dashboardFuture;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(title: const Text('Premium Services')),
      body: SafeArea(
        child: FutureBuilder<StudentDashboard>(
          future: _dashboardFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: primaryGreen),
              );
            }

            if (snapshot.hasError) {
              return _buildError(snapshot.error.toString());
            }

            if (!snapshot.hasData) {
              return _buildError('Unable to load services.');
            }

            return _buildServices(snapshot.data!);
          },
        ),
      ),
    );
  }

  // SERVICES CONTENT

  Widget _buildServices(StudentDashboard dashboard) {
    final hiddenSlugs = {
      'mock-test',
      'form-filling-support',
    };

    final services = dashboard.services.where((service) {
      return service.isActive &&
          !hiddenSlugs.contains(service.slug.toLowerCase());
    }).toList();
    final unlockedCount = services
        .where((service) => dashboard.isUnlocked(service.id))
        .length;

    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PremiumServicesHeader(
              totalServices: services.length,
              unlockedServices: unlockedCount,
            ),

            const SizedBox(height: 24),

            _sectionHeading(services.length),

            const SizedBox(height: 14),

            if (services.isEmpty)
              _buildEmptyState()
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 650 ? 3 : 2;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: services.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 210,
                    ),
                    itemBuilder: (context, index) {
                      final service = services[index];
                      final unlocked = dashboard.isUnlocked(service.id);

                      return PremiumServiceCard(
                        service: service,
                        unlocked: unlocked,
                        onTap: () => _handleServiceTap(service, unlocked),
                      );
                    },
                  );
                },
              ),

            const SizedBox(height: 18),

            _buildBottomInfo(),
          ],
        ),
      ),
    );
  }

  // SECTION HEADING

  Widget _sectionHeading(int count) {
    return Row(
      children: [
        Container(
          height: 35,
          width: 4,
          decoration: BoxDecoration(
            color: gold,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            'Explore Services',
            style: TextStyle(
              color: textDark,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF5EF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count Available',
            style: const TextStyle(
              color: primaryGreen,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  // SERVICE ACTION

  void _handleServiceTap(DashboardService service, bool unlocked) {
    // Existing unlocked-service navigation preserved.
    if (unlocked && widget.onServiceTap != null) {
      widget.onServiceTap!(service);
      return;
    }

    // Open details using the selected service's actual slug.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentServiceDetailScreen(slug: service.slug),
      ),
    );
  }

  // BOTTOM INFORMATION

  Widget _buildBottomInfo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: primaryGreen.withValues(alpha: 0.10)),
      ),
      child: const Row(
        children: [
          Icon(Icons.verified_user_rounded, color: primaryGreen, size: 23),
          SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bodmas Education',
                  style: TextStyle(
                    color: textDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Explore our services and take the next step towards your goals.',
                  style: TextStyle(color: textGrey, fontSize: 10, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY STATE

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(Icons.inventory_2_outlined, size: 45, color: textGrey),
          SizedBox(height: 12),
          Text(
            'No Services Available',
            style: TextStyle(
              color: textDark,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Please check again later.',
            style: TextStyle(color: textGrey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ERROR STATE

  Widget _buildError(String error) {
    final message = error.replaceFirst('Exception: ', '');

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 75,
              width: 75,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: Colors.redAccent,
                size: 35,
              ),
            ),
            const SizedBox(height: 17),
            const Text(
              'Unable to Load Services',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: textGrey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                setState(_loadDashboard);
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
