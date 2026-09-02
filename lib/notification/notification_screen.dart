import 'package:bodmas_education/notification/state/notification_empty_state.dart';
import 'package:bodmas_education/notification/state/notification_error_state.dart';
import 'package:flutter/material.dart';
import 'filter/notification_filter_bar.dart';
import 'filter/notification_filter_section.dart';
import 'filter/notification_filter_sheet.dart';
import 'model/notification_model.dart';
import 'notification_service.dart';
import 'widgets/notification_card.dart';
import 'widgets/notification_skeleton.dart';
import 'package:bodmas_education/widgets/app_snackbar.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final ScrollController _scrollController = ScrollController();

  final List<NotificationModel> _notifications = [];

  // Loading
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;

  // Pagination
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;

  // Filter options
  List<NotificationFilterItem> _states = [];
  List<NotificationFilterItem> _courses = [];
  List<NotificationFilterItem> _noticeTypes = [];
  List<NotificationFilterItem> _rounds = [];

  // Selected filters
  final Set<int> _selectedStateIds = {};
  final Set<int> _selectedCourseIds = {};
  final Set<int> _selectedNoticeTypeIds = {};
  final Set<int> _selectedRoundIds = {};

  String? get _selectedStateName {
    if (_selectedStateIds.isEmpty) return null;

    final id = _selectedStateIds.first;

    for (final item in _states) {
      if (item.id == id) {
        return item.name;
      }
    }

    return null;
  }

  String? get _selectedCourseName {
    if (_selectedCourseIds.isEmpty) return null;

    final id = _selectedCourseIds.first;

    for (final item in _courses) {
      if (item.id == id) {
        return item.name;
      }
    }

    return null;
  }

  String? get _selectedNoticeTypeName {
    if (_selectedNoticeTypeIds.isEmpty) {
      return null;
    }

    final id = _selectedNoticeTypeIds.first;

    for (final item in _noticeTypes) {
      if (item.id == id) {
        return item.name;
      }
    }

    return null;
  }

  String? get _selectedRoundName {
    if (_selectedRoundIds.isEmpty) return null;

    final id = _selectedRoundIds.first;

    for (final item in _rounds) {
      if (item.id == id) {
        return item.name;
      }
    }

    return null;
  }

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);

    _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();

    super.dispose();
  }

  // ============================================================
  // PAGINATION
  // ============================================================

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;

    const double threshold = 250;

    final bool shouldLoadMore =
        position.pixels >= position.maxScrollExtent - threshold &&
        !_isLoadingMore &&
        !_isInitialLoading &&
        _currentPage < _lastPage;

    if (shouldLoadMore) {
      _loadNextPage();
    }
  }

  Future<void> _loadFirstPage() async {
    if (!mounted) return;

    setState(() {
      _isInitialLoading = true;
      _hasError = false;
      _currentPage = 1;
    });

    try {
      final result = await NotificationService.fetchNotifications(
        page: 1,
        stateIds: _selectedStateIds.toList(),
        courseIds: _selectedCourseIds.toList(),
        noticeTypeIds: _selectedNoticeTypeIds.toList(),
        roundIds: _selectedRoundIds.toList(),
      );

      if (!mounted) return;

      setState(() {
        _notifications
          ..clear()
          ..addAll(result.notifications);

        _currentPage = result.pagination.currentPage;

        _lastPage = result.pagination.lastPage;

        _total = result.pagination.total;

        _isInitialLoading = false;
        _hasError = false;
      });

      // ==========================================================
      // FILTER OPTIONS
      // ==========================================================
      //
      // Normal API -> filters available
      // Filter API -> filters absent
      //
      // So only update when filters actually exist.
      // ==========================================================

      if (result.filters != null) {
        _updateFilterOptions(result);
      }
    } catch (e) {
      debugPrint("Notification first page error: $e");

      if (!mounted) return;

      setState(() {
        _isInitialLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoadingMore || _currentPage >= _lastPage) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final int nextPage = _currentPage + 1;

      final result = await NotificationService.fetchNotifications(
        page: nextPage,
        stateIds: _selectedStateIds.toList(),
        courseIds: _selectedCourseIds.toList(),
        noticeTypeIds: _selectedNoticeTypeIds.toList(),
        roundIds: _selectedRoundIds.toList(),
      );

      if (!mounted) return;

      setState(() {
        _notifications.addAll(result.notifications);

        _currentPage = result.pagination.currentPage;

        _lastPage = result.pagination.lastPage;

        _total = result.pagination.total;

        _isLoadingMore = false;
      });
    } catch (e) {
      debugPrint("Notification pagination error: $e");

      if (!mounted) return;

      setState(() {
        _isLoadingMore = false;
      });

      AppSnackBar.show(
        context,
        message: "Unable to load more notices.",
        type: SnackBarType.error,
      );
    }
  }

  // ============================================================
  // FILTER OPTIONS
  // ============================================================

  void _updateFilterOptions(NotificationPage result) {
    final filters = result.filters;

    if (filters == null) {
      return;
    }

    setState(() {
      _states = filters.states
          .map((item) => NotificationFilterItem(id: item.id, name: item.name))
          .toList();

      _courses = filters.courses
          .map((item) => NotificationFilterItem(id: item.id, name: item.title))
          .toList();

      _noticeTypes = filters.noticeTypes
          .map((item) =>
                NotificationFilterItem(id: item.id, name: item.name.trim()),
          ).toList();

      _rounds = filters.rounds
          .map((item) =>
                NotificationFilterItem(id: item.id, name: item.name.trim()),
          ).toList();
    });
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> _refresh() async {
    await _loadFirstPage();
  }

  // ============================================================
  // FILTER
  // ============================================================

  bool get _hasActiveFilters {
    return _selectedStateIds.isNotEmpty ||
        _selectedCourseIds.isNotEmpty ||
        _selectedNoticeTypeIds.isNotEmpty ||
        _selectedRoundIds.isNotEmpty;
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return NotificationFilterSheet(
          states: _states,
          courses: _courses,
          noticeTypes: _noticeTypes,
          rounds: _rounds,
          selectedStateIds: Set<int>.from(_selectedStateIds),
          selectedCourseIds: Set<int>.from(_selectedCourseIds),
          selectedNoticeTypeIds: Set<int>.from(_selectedNoticeTypeIds),
          selectedRoundIds: Set<int>.from(_selectedRoundIds),
          onApply: _onFiltersApplied,
        );
      },
    );
  }

  Future<void> _onFiltersApplied({
    required Set<int> stateIds,
    required Set<int> courseIds,
    required Set<int> noticeTypeIds,
    required Set<int> roundIds,
  }) async {
    setState(() {
      _selectedStateIds
        ..clear()
        ..addAll(stateIds);

      _selectedCourseIds
        ..clear()
        ..addAll(courseIds);

      _selectedNoticeTypeIds
        ..clear()
        ..addAll(noticeTypeIds);

      _selectedRoundIds
        ..clear()
        ..addAll(roundIds);
    });

    Navigator.pop(context);

    await _loadFirstPage();
  }

  Future<void> _clearFilters() async {
    final bool hadFilters = _hasActiveFilters;

    setState(() {
      _selectedStateIds.clear();
      _selectedCourseIds.clear();
      _selectedNoticeTypeIds.clear();
      _selectedRoundIds.clear();
    });

    if (hadFilters) {
      await _loadFirstPage();
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          NotificationFilterBar(
            stateName: _selectedStateName,
            courseName: _selectedCourseName,
            noticeTypeName: _selectedNoticeTypeName,
            roundName: _selectedRoundName,
            onFilterTap: _openFilterSheet,
            onClear: _clearFilters,
          ),

          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text("Notifications"),
      actions: [
       // _buildFilterButton(),
        _buildTotalCount()],
    );
  }

  Widget _buildFilterButton() {
    return IconButton(
      onPressed: _openFilterSheet,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.tune_rounded),
          if (_hasActiveFilters)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTotalCount() {
    if (_isInitialLoading || _total <= 0) {
      return const SizedBox.shrink();
    }

    return Center(
      child: Container(
        margin: const EdgeInsets.only(right: 14),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFEFFFF8),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          "$_total notices",
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF19191B),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BODY
  // ============================================================

  Widget _buildBody() {
    if (_isInitialLoading) {return const NotificationSkeletonList(itemCount: 6);}
    if (_hasError && _notifications.isEmpty) {return NotificationErrorState(onRetry: _loadFirstPage);}
    if (_notifications.isEmpty) {return const NotificationEmptyState();}

    return RefreshIndicator(
      color: Color(0xFF0B6E5D),
      onRefresh: _refresh,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 0, bottom: 14),
        itemCount: _notifications.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _notifications.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: NotificationSkeleton(),
            );
          }

          return NotificationCard(notification: _notifications[index]);
        },
      ),
    );
  }
}
