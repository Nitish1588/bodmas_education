class NotificationModel {
  final int id;
  final int? stateId;
  final int? courseId;
  final int? noticeTypeId;

  final String? type;
  final String title;
  final String description;
  final String? file;
  final String? sourceUrl;

  final int? round;
  final int status;
  final bool sendNotification;

  final String? notificationSentAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? date;

  final CourseModel? course;
  final NoticeTypeModel? noticeType;
  final StateModel? state;

  const NotificationModel({
    required this.id,
    this.stateId,
    this.courseId,
    this.noticeTypeId,
    this.type,
    required this.title,
    required this.description,
    this.file,
    this.sourceUrl,
    this.round,
    required this.status,
    required this.sendNotification,
    this.notificationSentAt,
    this.createdAt,
    this.updatedAt,
    this.date,
    this.course,
    this.noticeType,
    this.state,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: _toInt(json['id']) ?? 0,
      stateId: _toInt(json['state_id']),
      courseId: _toInt(json['course_id']),
      noticeTypeId: _toInt(json['notice_type_id']),
      type: _toNullableString(json['type']),
      title: _toString(json['title']),
      description: _toString(json['description']),
      file: _toNullableString(json['file']),
      sourceUrl: _toNullableString(json['source_url']),
      round: _toInt(json['round']),
      status: _toInt(json['status']) ?? 0,
      sendNotification: _toBool(json['send_notification']),
      notificationSentAt: _toNullableString(json['notification_sent_at']),
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
      date: _toNullableString(json['date']),
      course: json['course'] is Map
          ? CourseModel.fromJson(Map<String, dynamic>.from(json['course']))
          : null,

      noticeType: json['notice_type'] is Map
          ? NoticeTypeModel.fromJson(
              Map<String, dynamic>.from(json['notice_type']),
            )
          : null,

      state: json['state'] is Map
          ? StateModel.fromJson(Map<String, dynamic>.from(json['state']))
          : null,
    );
  }

  String get displayType {
    if (course?.title != null && course!.title!.trim().isNotEmpty) {
      return course!.title!.trim();
    }
    if (type != null && type!.trim().isNotEmpty) {
      return type!.trim();
    }

    if (noticeType?.name != null && noticeType!.name!.trim().isNotEmpty) {
      return noticeType!.name!.trim();
    }

    return 'NOTICE';
  }

  String get fileExtension {
    if (file == null || file!.trim().isEmpty) {
      return '';
    }

    final cleanFile = file!.split('?').first.split('#').first.trim();

    final lastSlashIndex = cleanFile.lastIndexOf('/');
    final fileName = lastSlashIndex >= 0
        ? cleanFile.substring(lastSlashIndex + 1)
        : cleanFile;

    final lastDotIndex = fileName.lastIndexOf('.');

    if (lastDotIndex == -1 || lastDotIndex == fileName.length - 1) {
      return '';
    }

    return fileName.substring(lastDotIndex + 1).toLowerCase();
  }

  bool get hasFile {
    return file != null && file!.trim().isNotEmpty;
  }

  bool get isPdf => fileExtension == 'pdf';

  bool get isImage {
    return const ['jpg', 'jpeg', 'png', 'webp', 'gif'].contains(fileExtension);
  }

  static int? _toInt(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString());
  }

  static String _toString(dynamic value) {
    return value?.toString() ?? '';
  }

  static String? _toNullableString(dynamic value) {
    if (value == null) {
      return null;
    }

    final string = value.toString();

    return string.trim().isEmpty ? null : string;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) {
      return value;
    }

    if (value is int) {
      return value == 1;
    }

    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }

    return false;
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) {
      return null;
    }

    return DateTime.tryParse(value.toString());
  }
}

class CourseModel {
  final int id;
  final String? title;

  const CourseModel({required this.id, this.title});

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: _toInt(json['id']) ?? 0,
      title: json['title']?.toString(),
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '');
  }
}

class NoticeTypeModel {
  final int id;
  final String? name;

  const NoticeTypeModel({required this.id, this.name});

  factory NoticeTypeModel.fromJson(Map<String, dynamic> json) {
    return NoticeTypeModel(
      id: _toInt(json['id']) ?? 0,
      name: json['name']?.toString(),
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '');
  }
}

class StateModel {
  final int id;
  final String? name;

  const StateModel({required this.id, this.name});

  factory StateModel.fromJson(Map<String, dynamic> json) {
    return StateModel(
      id: _toInt(json['id']) ?? 0,
      name: json['name']?.toString(),
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '');
  }
}

class NotificationPagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int from;
  final int to;

  const NotificationPagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.from,
    required this.to,
  });

  factory NotificationPagination.fromJson(Map<String, dynamic> json) {
    return NotificationPagination(
      currentPage: _toInt(json['current_page']) ?? 1,
      lastPage: _toInt(json['last_page']) ?? 1,
      perPage: _toInt(json['per_page']) ?? 20,
      total: _toInt(json['total']) ?? 0,
      from: _toInt(json['from']) ?? 0,
      to: _toInt(json['to']) ?? 0,
    );
  }

  bool get hasNextPage {
    return currentPage < lastPage;
  }

  static int? _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '');
  }
}

class NotificationPage {
  final List<NotificationModel> notifications;
  final NotificationPagination pagination;
  final NotificationFilters? filters;

  const NotificationPage({
    required this.notifications,
    required this.pagination,
    this.filters,
  });

  factory NotificationPage.fromJson(Map<String, dynamic> json) {
    final List<dynamic> data = json['data'] is List
        ? List<dynamic>.from(json['data'])
        : [];

    final paginationJson = json['pagination'] is Map
        ? Map<String, dynamic>.from(json['pagination'])
        : <String, dynamic>{};

    final NotificationFilters? filters = json['filters'] is Map
        ? NotificationFilters.fromJson(
            Map<String, dynamic>.from(json['filters']),
          )
        : null;

    return NotificationPage(
      notifications: data
          .whereType<Map>()
          .map(
            (item) =>
                NotificationModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),

      pagination: NotificationPagination.fromJson(paginationJson),

      filters: filters,
    );
  }
}

class NotificationFilters {
  final List<FilterStateModel> states;
  final List<FilterCourseModel> courses;
  final List<FilterNoticeTypeModel> noticeTypes;
  final List<FilterRoundModel> rounds;

  const NotificationFilters({
    required this.states,
    required this.courses,
    required this.noticeTypes,
    required this.rounds,
  });

  factory NotificationFilters.fromJson(Map<String, dynamic> json) {
    return NotificationFilters(
      states: _parseList(
        json['states'],
        (json) => FilterStateModel.fromJson(json),
      ),

      courses: _parseList(
        json['courses'],
        (json) => FilterCourseModel.fromJson(json),
      ),

      noticeTypes: _parseList(
        json['notice_types'],
        (json) => FilterNoticeTypeModel.fromJson(json),
      ),

      rounds: _parseList(
        json['rounds'],
        (json) => FilterRoundModel.fromJson(json),
      ),
    );
  }

  static List<T> _parseList<T>(
    dynamic value,
    T Function(Map<String, dynamic>) parser,
  ) {
    if (value is! List) {
      return [];
    }

    return value
        .whereType<Map>()
        .map((item) => parser(Map<String, dynamic>.from(item)))
        .toList();
  }
}

class FilterStateModel {
  final int id;
  final String name;

  const FilterStateModel({required this.id, required this.name});

  factory FilterStateModel.fromJson(Map<String, dynamic> json) {
    return FilterStateModel(
      id: _toInt(json['id']) ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '');
  }
}

class FilterCourseModel {
  final int id;
  final String title;

  const FilterCourseModel({required this.id, required this.title});

  factory FilterCourseModel.fromJson(Map<String, dynamic> json) {
    return FilterCourseModel(
      id: _toInt(json['id']) ?? 0,
      title: json['title']?.toString() ?? '',
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '');
  }
}

class FilterNoticeTypeModel {
  final int id;
  final String name;

  const FilterNoticeTypeModel({required this.id, required this.name});

  factory FilterNoticeTypeModel.fromJson(Map<String, dynamic> json) {
    return FilterNoticeTypeModel(
      id: _toInt(json['id']) ?? 0,
      name: json['name']?.toString().trim() ?? '',
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '');
  }
}

class FilterRoundModel {
  final int id;
  final String name;

  const FilterRoundModel({required this.id, required this.name});

  factory FilterRoundModel.fromJson(Map<String, dynamic> json) {
    return FilterRoundModel(
      id: _toInt(json['id']) ?? 0,
      name: json['name']?.toString().trim() ?? '',
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '');
  }
}
