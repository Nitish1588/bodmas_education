import 'package:flutter/material.dart';

import 'notification_filter_section.dart';

class NotificationFilterSheet extends StatefulWidget {
  final List<NotificationFilterItem> states;
  final List<NotificationFilterItem> courses;
  final List<NotificationFilterItem> noticeTypes;
  final List<NotificationFilterItem> rounds;

  final Set<int> selectedStateIds;
  final Set<int> selectedCourseIds;
  final Set<int> selectedNoticeTypeIds;
  final Set<int> selectedRoundIds;

  final Future<void> Function({
    required Set<int> stateIds,
    required Set<int> courseIds,
    required Set<int> noticeTypeIds,
    required Set<int> roundIds,
  })
  onApply;

  const NotificationFilterSheet({
    super.key,
    required this.states,
    required this.courses,
    required this.noticeTypes,
    required this.rounds,
    required this.selectedStateIds,
    required this.selectedCourseIds,
    required this.selectedNoticeTypeIds,
    required this.selectedRoundIds,
    required this.onApply,
  });

  @override
  State<NotificationFilterSheet> createState() =>
      _NotificationFilterSheetState();
}

class _NotificationFilterSheetState extends State<NotificationFilterSheet> {
  int? _stateId;
  int? _courseId;
  int? _noticeTypeId;
  int? _roundId;

  final ScrollController _stateScrollController = ScrollController();

  final ScrollController _courseScrollController = ScrollController();

  final ScrollController _noticeTypeScrollController = ScrollController();

  final ScrollController _roundScrollController = ScrollController();

  bool _stateExpanded = false;
  bool _courseExpanded = false;
  bool _noticeTypeExpanded = false;
  bool _roundExpanded = false;

  @override
  void initState() {
    super.initState();

    _stateId = widget.selectedStateIds.isNotEmpty
        ? widget.selectedStateIds.first
        : null;

    _courseId = widget.selectedCourseIds.isNotEmpty
        ? widget.selectedCourseIds.first
        : null;

    _noticeTypeId = widget.selectedNoticeTypeIds.isNotEmpty
        ? widget.selectedNoticeTypeIds.first
        : null;

    _roundId = widget.selectedRoundIds.isNotEmpty
        ? widget.selectedRoundIds.first
        : null;
  }

  void _clearAll() {
    setState(() {
      _stateId = null;
      _courseId = null;
      _noticeTypeId = null;
      _roundId = null;
    });
  }

  Future<void> _apply() async {
    await widget.onApply(
      stateIds: _stateId == null ? {} : {_stateId!},

      courseIds: _courseId == null ? {} : {_courseId!},

      noticeTypeIds: _noticeTypeId == null ? {} : {_noticeTypeId!},

      roundIds: _roundId == null ? {} : {_roundId!},
    );
  }

  @override
  void dispose() {
    _stateScrollController.dispose();
    _courseScrollController.dispose();
    _noticeTypeScrollController.dispose();
    _roundScrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * .82,
      ),
      padding: EdgeInsets.only(bottom: bottom),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAF9),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        children: [
          _buildHandle(),
          _buildHeader(),
          _buildFilterList(),
          _buildApplyButton(),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Column(
      children: [
        const SizedBox(height: 10),
        Container(
          width: 42,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFFCBD5E1),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18,vertical: 3),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF63C5B5), Color(0xFF2D8C7C)],
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.tune_rounded,
              color: Colors.white,
              size: 21,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Filter Notifications",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  "Choose one option from each filter",
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),

          TextButton(
            onPressed: _clearAll,
            child: const Text(
              "Clear",
              style: TextStyle(
                color: Color(0xFFDC2626),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterList() {
    return Expanded(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 14,vertical: 5),
        children: [
          NotificationFilterSection(
            title: "State",
            icon: Icons.location_on_outlined,
            items: widget.states,
            selectedId: _stateId,
            expanded: _stateExpanded,
            scrollController: _stateScrollController,
            onExpansionChanged: (value) {
              setState(() {
                _stateExpanded = value;
              });
            },
            onSelectionChanged: (id) {
              setState(() {
                _stateId = id;
              });
            },
          ),
          NotificationFilterSection(
            title: "Course",
            icon: Icons.school_outlined,
            items: widget.courses,
            selectedId: _courseId,
            expanded: _courseExpanded,
            scrollController: _courseScrollController,
            onExpansionChanged: (value) {
              setState(() {
                _courseExpanded = value;
              });
            },
            onSelectionChanged: (id) {
              setState(() {
                _courseId = id;
              });
            },
          ),

          NotificationFilterSection(
            title: "Notice Type",
            icon: Icons.category_outlined,
            items: widget.noticeTypes,
            selectedId: _noticeTypeId,
            expanded: _noticeTypeExpanded,
            scrollController: _noticeTypeScrollController,
            onExpansionChanged: (value) {
              setState(() {
                _noticeTypeExpanded = value;
              });
            },
            onSelectionChanged: (id) {
              setState(() {
                _noticeTypeId = id;
              });
            },
          ),

          NotificationFilterSection(
            title: "Round",
            icon: Icons.layers_outlined,
            items: widget.rounds,
            selectedId: _roundId,
            expanded: _roundExpanded,
            scrollController: _roundScrollController,
            onExpansionChanged: (value) {
              setState(() {
                _roundExpanded = value;
              });
            },
            onSelectionChanged: (id) {
              setState(() {
                _roundId = id;
              });
            },
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildApplyButton() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _apply,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2D8C7C),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              "Apply Filters",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
