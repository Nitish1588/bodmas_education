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
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : <String, dynamic>{};

    final serviceList = data['services'] is List
        ? data['services'] as List
        : const [];

    final unlockedList = data['unlocked'] is List
        ? data['unlocked'] as List
        : const [];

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
          '${item['service_id'] ??
              item['id'] ??
              (nestedService is Map ? nestedService['id'] : null)}',
        );
      } else {
        id = int.tryParse(item.toString());
      }

      if (id != null) unlockedIds.add(id);
    }

    return StudentDashboard(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      services: services,
      unlockedIds: unlockedIds,
    );
  }

  bool isUnlocked(int serviceId) => unlockedIds.contains(serviceId);
}

/// Pagination metadata returned by Laravel paginator responses.
class ServicePagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final String? nextPageUrl;
  final String? previousPageUrl;

  const ServicePagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.nextPageUrl,
    this.previousPageUrl,
  });

  factory ServicePagination.fromJson(Map<String, dynamic> json) {
    return ServicePagination(
      currentPage: int.tryParse('${json['current_page']}') ?? 1,
      lastPage: int.tryParse('${json['last_page']}') ?? 1,
      perPage: int.tryParse('${json['per_page']}') ?? 0,
      total: int.tryParse('${json['total']}') ?? 0,
      nextPageUrl: json['next_page_url']?.toString(),
      previousPageUrl: json['prev_page_url']?.toString(),
    );
  }

  bool get hasMorePages => nextPageUrl != null && nextPageUrl!.isNotEmpty;
}

class StudentServiceDetail {
  final DashboardService service;
  final Map<String, dynamic>? studentService;
  final Map<String, dynamic>? access;
  final bool hasAccess;
  final String selectedView;

  final List<dynamic> packages;
  final List<dynamic> notices;
  final int remainingMeetings;
  final List<dynamic> consultations;
  final List<dynamic> cutoffDocuments;

  final ServicePagination? packagesPagination;
  final ServicePagination? noticesPagination;

  const StudentServiceDetail({
    required this.service,
    this.studentService,
    this.access,
    this.hasAccess = false,
    required this.selectedView,
    required this.packages,
    required this.notices,
    required this.remainingMeetings,
    required this.consultations,
    required this.cutoffDocuments,
    this.packagesPagination,
    this.noticesPagination,
  });

  /// Handles both a plain List and Laravel's paginated {data: [...]} object.
  /// A paginator map is never mistakenly treated as a single document.
  static List<dynamic> _parseList(dynamic value) {
    if (value == null) return <dynamic>[];

    if (value is List) {
      return value
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    if (value is Map) {
      final items = value['data'] ?? value['items'] ?? value['results'];

      if (items is List) {
        return items
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }

      // A paginator with non-list data should not become a fake document.
      if (value.containsKey('current_page') ||
          value.containsKey('last_page') ||
          value.containsKey('per_page')) {
        return <dynamic>[];
      }

      // Support a genuine single-object response.
      return <dynamic>[Map<String, dynamic>.from(value)];
    }

    return <dynamic>[];
  }

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static bool _toBool(dynamic value) {
    if (value == true || value == 1) return true;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'yes';
    }
    return false;
  }

  factory StudentServiceDetail.fromJson(Map<String, dynamic> json) {
    final data = _asMap(json['data']) ?? <String, dynamic>{};
    final serviceData = _asMap(data['service']) ?? <String, dynamic>{};
    final studentServiceData = _asMap(data['studentService']);
    final accessData = _asMap(data['access']);

    final studentStatus =
    studentServiceData?['status']?.toString().toLowerCase();

    // API may expose access in all three places. Accept any authoritative
    // positive signal so an already-paid student is never shown payment again.
    final unlocked = _toBool(data['hasAccess']) ||
        _toBool(accessData?['has_access']) ||
        studentStatus == 'unlocked' ||
        studentStatus == 'active';

    final packagesRaw = data['packages'];
    final noticesRaw = data['notices'];

    return StudentServiceDetail(
      service: DashboardService.fromJson(serviceData),
      studentService: studentServiceData,
      access: accessData,
      hasAccess: unlocked,
      selectedView: data['selectedView']?.toString() ?? '',
      packages: _parseList(packagesRaw),
      notices: _parseList(noticesRaw),
      remainingMeetings:
      int.tryParse('${data['remainingMeetings']}') ?? 0,
      consultations: _parseList(data['consultations']),
      cutoffDocuments: _parseList(data['cutoffDocuments']),
      packagesPagination: packagesRaw is Map &&
          (packagesRaw.containsKey('current_page') ||
              packagesRaw.containsKey('last_page'))
          ? ServicePagination.fromJson(Map<String, dynamic>.from(packagesRaw))
          : null,
      noticesPagination: noticesRaw is Map &&
          (noticesRaw.containsKey('current_page') ||
              noticesRaw.containsKey('last_page'))
          ? ServicePagination.fromJson(Map<String, dynamic>.from(noticesRaw))
          : null,
    );
  }

  String? get activatedAt => studentService?['activated_at']?.toString();

  String? get expiryDate =>
      access?['expiry_date']?.toString() ??
          studentService?['expiry_date']?.toString();
}

class CouponApplyResult {
  final double discount;
  final double finalAmount;

  const CouponApplyResult({
    required this.discount,
    required this.finalAmount,
  });

  factory CouponApplyResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : <String, dynamic>{};

    return CouponApplyResult(
      discount: double.tryParse('${data['discount']}') ?? 0,
      finalAmount: double.tryParse('${data['final_amount']}') ?? 0,
    );
  }
}
