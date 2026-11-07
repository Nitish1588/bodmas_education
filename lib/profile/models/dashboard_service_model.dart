
class DashboardService {
  final int id;
  final String name;
  final String slug;
  final String? icon;
  final String? serviceType;
  final String? description;
  final double price;
  final bool isActive;

  const DashboardService({
    required this.id,
    required this.name,
    required this.slug,
    this.icon,
    this.serviceType,
    this.description,
    required this.price,
    required this.isActive,
  });

  factory DashboardService.fromJson(Map<String, dynamic> json) {
    return DashboardService(
      id: int.tryParse('${json['id']}') ?? 0,
      name: json['name']?.toString() ?? 'Untitled Service',
      slug: json['slug']?.toString() ?? '',
      icon: json['icon']?.toString(),
      serviceType: json['service_type']?.toString(),
      description: json['description']?.toString(),
      price: double.tryParse('${json['price']}') ?? 0,
      isActive: json['is_active'] == true ||
          json['is_active'].toString() == '1',
    );
  }


  String get formattedPrice {
    if (price == price.roundToDouble()) {
      return '₹${price.toStringAsFixed(0)}';
    }
    return '₹${price.toStringAsFixed(2)}';
  }
}

class StudentDashboard {
  final bool status;
  final String message;
  final List<DashboardService> services;
  final Set<int> unlockedIds;

  const StudentDashboard({
    required this.status,
    required this.message,
    required this.services,
    required this.unlockedIds,
  });

  factory StudentDashboard.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};

    final serviceList = data['services'] as List? ?? [];
    final unlockedList = data['unlocked'] as List? ?? [];

    final services = serviceList
        .whereType<Map>()
        .map((e) => DashboardService.fromJson(
      Map<String, dynamic>.from(e),
    ))
        .toList();

    final unlockedIds = <int>{};

    for (final item in unlockedList) {
      int? id;

      if (item is Map) {
        final nestedService = item['service'];

        id = int.tryParse(
          '${item['service_id'] ?? item['id'] ?? (nestedService is Map ? nestedService['id'] : null)}',
        );
      } else {
        id = int.tryParse(item.toString());
      }

      if (id != null) {
        unlockedIds.add(id);
      }
    }

    return StudentDashboard(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      services: services,
      unlockedIds: unlockedIds,
    );
  }

  bool isUnlocked(int serviceId) {
    return unlockedIds.contains(serviceId);
  }
}

class StudentServiceDetail {
  final DashboardService service;
  final Map<String, dynamic>? studentService;
  final String selectedView;
  final List<dynamic> packages;
  final List<dynamic> notices;
  final int remainingMeetings;
  final List<dynamic> consultations;
  final List<dynamic> cutoffDocuments;

  const StudentServiceDetail({
    required this.service,
    this.studentService,
    required this.selectedView,
    required this.packages,
    required this.notices,
    required this.remainingMeetings,
    required this.consultations,
    required this.cutoffDocuments,
  });
  static List<dynamic> _parseList(dynamic value) {
    if (value == null) return [];

    if (value is List) {
      return value;
    }

    if (value is Map) {
      // Handle nested list responses if present.
      for (final key in ['data', 'items', 'results']) {
        if (value[key] is List) {
          return value[key] as List<dynamic>;
        }
      }

      // Handle a single object response.
      return [Map<String, dynamic>.from(value)];
    }

    return [];
  }
  factory StudentServiceDetail.fromJson(
      Map<String, dynamic> json,
      ) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final serviceData =
        data['service'] as Map<String, dynamic>? ?? {};

    final studentServiceData = data['studentService'];

    return StudentServiceDetail(
      service: DashboardService.fromJson(serviceData),
      studentService: studentServiceData is Map
          ? Map<String, dynamic>.from(studentServiceData)
          : null,
      selectedView: data['selectedView']?.toString() ?? '',
      packages: _parseList(data['packages']),
      notices: _parseList(data['notices']),

      remainingMeetings:
      int.tryParse('${data['remainingMeetings']}') ?? 0,
      consultations: _parseList(data['consultations']),
      cutoffDocuments: _parseList(data['cutoffDocuments']),
    );
  }
}

class CouponApplyResult {
  final double discount;
  final double finalAmount;

  const CouponApplyResult({
    required this.discount,
    required this.finalAmount,
  });

  factory CouponApplyResult.fromJson(
      Map<String, dynamic> json,
      ) {
    final data = json['data'] as Map<String, dynamic>? ?? {};

    return CouponApplyResult(
      discount: double.tryParse('${data['discount']}') ?? 0,
      finalAmount:
      double.tryParse('${data['final_amount']}') ?? 0,
    );
  }
}
