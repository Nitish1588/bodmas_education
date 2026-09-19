import 'package:flutter/material.dart';

import '../models/college_filter_model.dart';

class CollegeFilterSheet extends StatefulWidget {
  final List<CollegeStateFilter> states;
  final List<CollegeCourseFilter> courses;

  final int? selectedStateId;
  final int? selectedCourseId;
  final String selectedType;

  const CollegeFilterSheet({
    super.key,
    required this.states,
    required this.courses,
    this.selectedStateId,
    this.selectedCourseId,
    this.selectedType = 'All',
  });

  @override
  State<CollegeFilterSheet> createState() => _CollegeFilterSheetState();
}

class _CollegeFilterSheetState extends State<CollegeFilterSheet> {
  // ============================================================
  // COLORS
  // ============================================================

  static const Color primary = Color(0xFF0B6E5D);
  static const Color primaryLight = Color(0xFFEAF5F2);
  static const Color background = Color(0xFFF8FAF9);
  static const Color textDark = Color(0xFF29332E);
  static const Color textMedium = Color(0xFF68736D);
  static const Color textLight = Color(0xFF98A19C);
  static const Color border = Color(0xFFE2E9E5);

  // ============================================================
  // STATE
  // ============================================================

  int? selectedStateId;
  int? selectedCourseId;

  late String selectedType;

  bool isStateExpanded = false;
  bool isCourseExpanded = false;

  @override
  void initState() {
    super.initState();

    selectedStateId = widget.selectedStateId;
    selectedCourseId = widget.selectedCourseId;
    selectedType = widget.selectedType;
  }

  // ============================================================
  // RESET
  // ============================================================

  void reset() {
    setState(() {
      selectedStateId = null;
      selectedCourseId = null;
      selectedType = 'All';

      isStateExpanded = false;
      isCourseExpanded = false;
    });
  }

  // ============================================================
  // APPLY
  // ============================================================

  void apply() {
    Navigator.pop(
      context,
      CollegeFilterResult(
        stateId: selectedStateId,
        courseId: selectedCourseId,
        type: selectedType,
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.52,
      minChildSize: 0.46,
      maxChildSize: 0.90,
      snap: true,
      snapSizes: const [0.52, 0.90],
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              _dragHandle(),
              _header(),

              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle(
                        'College Type',
                        Icons.business_rounded,
                      ),

                      const SizedBox(height: 8),

                      _typeSelector(),

                      const SizedBox(height: 18),

                      _sectionTitle(
                        'College Location & Course',
                        Icons.tune_rounded,
                      ),

                      const SizedBox(height: 8),

                      _expandableFilter(
                        title: 'State',
                        icon: Icons.location_on_rounded,
                        selectedText: _selectedStateText(),
                        selected: selectedStateId != null,
                        expanded: isStateExpanded,
                        onTap: () {
                          setState(() {
                            isStateExpanded = !isStateExpanded;

                            // Close course when state opens
                            if (isStateExpanded) {
                              isCourseExpanded = false;
                            }
                          });
                        },
                        child: _stateList(),
                      ),

                      const SizedBox(height: 8),

                      _expandableFilter(
                        title: 'Course',
                        icon: Icons.school_rounded,
                        selectedText: _selectedCourseText(),
                        selected: selectedCourseId != null,
                        expanded: isCourseExpanded,
                        onTap: () {
                          setState(() {
                            isCourseExpanded = !isCourseExpanded;

                            // Close state when course opens
                            if (isCourseExpanded) {
                              isStateExpanded = false;
                            }
                          });
                        },
                        child: _courseList(),
                      ),

                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),

              _bottomButtons(),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // DRAG HANDLE
  // ============================================================

  Widget _dragHandle() {
    return Padding(
      padding: const EdgeInsets.only(top: 9, bottom: 2),
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: const Color(0xFFD3DAD6),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 10, 10),
      child: Row(
        children: [
          // Small icon
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: primaryLight,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.tune_rounded,
              color: primary,
              size: 20,
            ),
          ),

          const SizedBox(width: 10),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter Colleges',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                    height: 1.1,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Choose your preferred options',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: textLight,
                  ),
                ),
              ],
            ),
          ),

          // Close button
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F4F2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 19,
                  color: textMedium,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: primary,
        ),

        const SizedBox(width: 6),

        Text(
          title,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: textDark,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // TYPE SELECTOR
  // ============================================================

  Widget _typeSelector() {
    const types = [
      'All',
      'Government',
      'Private',
    ];

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE4EAE6),
        ),
      ),
      child: Row(
        children: types.map((type) {
          final bool selected = selectedType == type;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedType = type;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                height: 38,
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: selected
                      ? Border.all(
                    color: const Color(0xFFE0E8E4),
                  )
                      : null,
                  boxShadow: selected
                      ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .035),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ]
                      : null,
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (selected)
                        const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: primary,
                        ),

                      if (selected)
                        const SizedBox(width: 4),

                      Text(
                        type,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? primary
                              : textMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ============================================================
  // EXPANDABLE FILTER
  // ============================================================

  Widget _expandableFilter({
    required String title,
    required IconData icon,
    required String selectedText,
    required bool selected,
    required bool expanded,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: selected
              ? primary.withValues(alpha: .30)
              : border,
          width: 1,
        ),
        boxShadow: expanded
            ? [
          BoxShadow(
            color: primary.withValues(alpha: .035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ]
            : null,
      ),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(13),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    // Icon
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: selected
                            ? primaryLight
                            : const Color(0xFFF4F6F5),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        icon,
                        size: 17,
                        color: selected
                            ? primary
                            : const Color(0xFF7C8580),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: textDark,
                            ),
                          ),

                          const SizedBox(height: 2),

                          Text(
                            selected
                                ? selectedText
                                : 'Select $title',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: selected
                                  ? primary
                                  : textLight,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Arrow
                    AnimatedRotation(
                      turns: expanded ? .5 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 21,
                        color: Color(0xFF7B847E),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          AnimatedCrossFade(
            firstChild: const SizedBox(
              width: double.infinity,
            ),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(
                10,
                0,
                10,
                10,
              ),
              child: child,
            ),
            crossFadeState: expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 180),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STATE LIST
  // ============================================================

  Widget _stateList() {
    if (widget.states.isEmpty) {
      return _emptyResult(
        Icons.location_off_outlined,
        'No states available',
      );
    }

    return _scrollableOptionList(
      itemCount: widget.states.length,
      itemBuilder: (context, index) {
        final state = widget.states[index];

        return _radioTile(
          title: state.name,
          selected: selectedStateId == state.id,
          onTap: () {
            setState(() {
              selectedStateId =
              selectedStateId == state.id
                  ? null
                  : state.id;
            });
          },
        );
      },
    );
  }

  // ============================================================
  // COURSE LIST
  // ============================================================

  Widget _courseList() {
    if (widget.courses.isEmpty) {
      return _emptyResult(
        Icons.school_outlined,
        'No courses available',
      );
    }

    return _scrollableOptionList(
      itemCount: widget.courses.length,
      itemBuilder: (context, index) {
        final course = widget.courses[index];

        return _radioTile(
          title: course.title.trim(),
          selected: selectedCourseId == course.id,
          onTap: () {
            setState(() {
              selectedCourseId =
              selectedCourseId == course.id
                  ? null
                  : course.id;
            });
          },
        );
      },
    );
  }

  // ============================================================
  // OPTION LIST
  // ============================================================

  Widget _scrollableOptionList({
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
  }) {
    return Container(
      constraints: const BoxConstraints(
        maxHeight: 190,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFBFCFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE6ECE8),
        ),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          vertical: 2,
        ),
        itemCount: itemCount,
        separatorBuilder: (_, __) {
          return const Divider(
            height: 1,
            indent: 43,
            endIndent: 8,
            color: Color(0xFFEDF1EE),
          );
        },
        itemBuilder: itemBuilder,
      ),
    );
  }

  // ============================================================
  // RADIO TILE
  // ============================================================

  Widget _radioTile({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 9,
            vertical: 8,
          ),
          child: Row(
            children: [
              // Radio
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 19,
                height: 19,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? primary
                      : Colors.transparent,
                  border: Border.all(
                    color: selected
                        ? primary
                        : const Color(0xFFC9D1CC),
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? const Icon(
                  Icons.check_rounded,
                  size: 12,
                  color: Colors.white,
                )
                    : null,
              ),

              const SizedBox(width: 10),

              // Title
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected
                        ? FontWeight.w700
                        : FontWeight.w600,
                    color: selected
                        ? primary
                        : const Color(0xFF58615B),
                  ),
                ),
              ),

              if (selected)
                const Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: primary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY RESULT
  // ============================================================

  Widget _emptyResult(
      IconData icon,
      String text,
      ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 16,
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 25,
            color: const Color(0xFFB9C2BC),
          ),
          const SizedBox(height: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: textLight,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SELECTED STATE TEXT
  // ============================================================

  String _selectedStateText() {
    if (selectedStateId == null) {
      return 'Select State';
    }

    for (final state in widget.states) {
      if (state.id == selectedStateId) {
        return state.name;
      }
    }

    return 'State selected';
  }

  // ============================================================
  // SELECTED COURSE TEXT
  // ============================================================

  String _selectedCourseText() {
    if (selectedCourseId == null) {
      return 'Select Course';
    }

    for (final course in widget.courses) {
      if (course.id == selectedCourseId) {
        return course.title.trim();
      }
    }

    return 'Course selected';
  }

  // ============================================================
  // BOTTOM BUTTONS
  // ============================================================

  Widget _bottomButtons() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        16,
        9,
        16,
        12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(
            color: Color(0xFFE8EDEA),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .035),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // RESET
            Expanded(
              child: OutlinedButton(
                onPressed: reset,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(45),
                  backgroundColor: const Color(0xFFFAFBFA),
                  side: const BorderSide(
                    color: Color(0xFFDDE5E0),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.zero,
                ),
                child: const Text(
                  'Reset',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: textMedium,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 9),

            // APPLY
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: apply,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size.fromHeight(45),
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Apply Filters',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
