
import 'package:bodmas_education/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:bodmas_education/meeting/field_widget.dart';
import 'package:bodmas_education/meeting/meeting_model.dart';

import 'dashboard_meeting_service.dart';

class DashboardMeetingBooking extends StatefulWidget {
  final int remainingMeetings;
  final Future<void> Function() onBookingSuccess;

  const DashboardMeetingBooking({
    super.key,
    required this.remainingMeetings,
    required this.onBookingSuccess,
  });

  @override
  State<DashboardMeetingBooking> createState() =>
      _DashboardMeetingBookingState();
}

class _DashboardMeetingBookingState
    extends State<DashboardMeetingBooking> {
  static const Color primaryGreen = Color(0xFF0B6E5D);
  static const Color gold = Color(0xFFF2C14E);

  DateTime selectedDate = DateTime.now();

  DashboardMeetingAvailability? availability;

  CourseModel? selectedCourse;
  TimeSlotModel? selectedSlot;

  bool loading = false;
  bool booking = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAvailability();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String get _dateString {
    return '${selectedDate.year.toString().padLeft(4, '0')}-'
        '${selectedDate.month.toString().padLeft(2, '0')}-'
        '${selectedDate.day.toString().padLeft(2, '0')}';
  }

  // Next 30 days for date dropdown.
  List<DateTime> get _availableDates {
    final today = DateTime.now();

    return List.generate(
      30,
          (index) => DateTime(
        today.year,
        today.month,
        today.day + index,
      ),
    );
  }

  Future<void> _loadAvailability() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      errorMessage = null;
      selectedSlot = null;
    });

    try {
      final result =
      await DashboardMeetingService.getAvailability(
        date: selectedDate,
      );

      if (!mounted) return;

      setState(() {
        availability = result;

        if (selectedCourse != null) {
          final matches = result.courses.where(
                (course) => course.id == selectedCourse!.id,
          );

          selectedCourse =
          matches.isEmpty ? null : matches.first;
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  // COURSE DROPDOWN - existing reusable field_widget.dart
  Widget _buildCourseDropdown(List<CourseModel> courses) {
    final items = courses.map((course) => course.name).toList();

    final values = courses.map((course) => course.id.toString()).toList();

    final selectedValue = selectedCourse?.id.toString();

    return dropdownField(
      label: 'Select Course',
      value: selectedValue,
      items: items,
      values: values,

      onChanged: (value) {
        if (value == null) return;

        final index = courses.indexWhere(
              (course) => course.id.toString() == value,
        );

        if (index == -1) return;

        setState(() {
          selectedCourse = courses[index];
          selectedSlot = null;
        });
      },
    );
  }

  // DATE DROPDOWN - existing reusable field_widget.dart
  Widget _buildDateDropdown() {
    final dates = _availableDates;

    final items = dates.map(_formatDate).toList();

    return dropdownField(
      label: 'Select Date',
      value: _formatDate(selectedDate),
      items: items,
      onChanged: (value) {
        if (value == null) return;

        final index = items.indexOf(value);

        if (index == -1) return;

        setState(() {
          selectedDate = dates[index];
          selectedSlot = null;
        });

        _loadAvailability();
      },
    );
  }

  // TIME SLOT DROPDOWN - existing reusable field_widget.dart
  Widget _buildTimeSlotDropdown(List<TimeSlotModel> slots) {
    final items = slots.map((slot) {
      return '${slot.startTime} - ${slot.endTime}';
    }).toList();

    final selectedValue = selectedSlot == null
        ? null
        : '${selectedSlot!.startTime} - ${selectedSlot!.endTime}';

    return dropdownField(
      label: 'Select Available Time Slot',
      value: selectedValue,
      items: items,
      onChanged: (value) {
        if (value == null) return;

        final index = items.indexOf(value);

        if (index == -1) return;

        setState(() {
          selectedSlot = slots[index];
        });
      },
    );
  }

  Widget _buildCourseDescription(CourseModel course) {
    bool isExpanded = false;

    return StatefulBuilder(
      builder: (context, setState) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F8F5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                course.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF263238),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '₹${course.price}',
                style: const TextStyle(
                  fontSize: 13,
                  color: primaryGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (course.description.trim().isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  course.description.trim(),
                  maxLines: isExpanded ? null : 2,
                  overflow: isExpanded
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Colors.black54,
                    height: 1.35,
                  ),
                ),
                if (course.description.trim().length > 70)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isExpanded = !isExpanded;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        isExpanded ? 'Read less' : 'Read more',
                        style: const TextStyle(
                          fontSize: 11,
                          color: primaryGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _bookMeeting() async {
    if (booking) return;

    if (widget.remainingMeetings <= 0) {
      AppSnackBar.show(context, message: 'No remaining meetings available.',
      type: SnackBarType.error);
      return;
    }

    if (selectedCourse == null) {
      AppSnackBar.show(context, message: 'Please select a course.',
          type: SnackBarType.error);

      return;
    }

    if (selectedSlot == null) {
      AppSnackBar.show(context, message: 'Please select a time slot.',
          type: SnackBarType.error);

      return;
    }

    if (availability?.mentorship.canBook == false) {
      AppSnackBar.show(context, message: 'Booking is not available under mentorship.',
          type: SnackBarType.error);
      return;
    }

    setState(() => booking = true);

    try {
      final result =
      await DashboardMeetingService.bookMeeting(
        courseId: selectedCourse!.id,
        date: _dateString,
        timeSlotId: selectedSlot!.id,
      );

      if (!mounted) return;

      AppSnackBar.show(context, message:  result['message']?.toString() ??
          'Meeting booked successfully!',
          type: SnackBarType.success);


      setState(() {
        selectedCourse = null;
        selectedSlot = null;
      });

      // Refresh dashboard service details.
      await widget.onBookingSuccess();

      if (!mounted) return;

      // Refresh available slots for the selected date.
      await _loadAvailability();
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.show(context, message:  e.toString().replaceFirst('Exception: ', ''),
          type: SnackBarType.error);


      await _loadAvailability();
    } finally {
      if (mounted) {
        setState(() => booking = false);
      }
    }
  }


  Widget _buildEmptySlots() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'No available slots for this date. Please select another date.',
        style: TextStyle(
          fontSize: 12,
          color: Colors.deepOrange,
        ),
      ),
    );
  }

  Widget _buildError() {
    return Column(
      children: [
        Text(
          errorMessage ?? 'Unable to load availability.',
          style: const TextStyle(color: Colors.red),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: loading ? null : _loadAvailability,
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final courses = availability?.courses ?? [];
    final slots = availability?.timeSlots ?? [];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: primaryGreen.withValues(alpha: 0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.video_call_rounded,
                color: primaryGreen,
                size: 25,
              ),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Book Meeting with Ashok Sir',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF263238),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Remaining meetings
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5EF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.confirmation_number_outlined,
                  color: primaryGreen,
                ),
                const SizedBox(width: 9),
                const Expanded(
                  child: Text(
                    'Remaining Meetings',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${widget.remainingMeetings}',
                  style: const TextStyle(
                    fontSize: 19,
                    color: primaryGreen,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          if (loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(
                  color: primaryGreen,
                ),
              ),
            )
          else if (errorMessage != null)
            _buildError()
          else ...[
              // 1. Course dropdown
              _buildCourseDropdown(courses),

              if (selectedCourse != null) ...[
                const SizedBox(height: 10),
                _buildCourseDescription(selectedCourse!),
              ],

              const SizedBox(height: 18),


// 2. Date & Time Slot Dropdown in Row
              Row(
                children: [
                  Expanded(
                    child: _buildDateDropdown(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: slots.isEmpty
                        ? _buildEmptySlots()
                        : _buildTimeSlotDropdown(slots),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Confirm booking
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: booking ||
                      loading ||
                      widget.remainingMeetings <= 0
                      ? null
                      : _bookMeeting,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey.shade400,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: booking
                      ? const SizedBox(
                    height: 21,
                    width: 21,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text(
                    'Confirm Meeting',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
        ],
      ),
    );
  }
}
