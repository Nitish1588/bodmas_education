import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'common_ui.dart';
import 'service_theme.dart';

// Original fallbacks and Zoom interaction retained.
class MeetingSection {
  final BuildContext context;
  final Map<int, String> courseNames;
  final bool Function() isMounted;

  MeetingSection({
    required this.context,
    required this.courseNames,
    required this.isMounted,
  });

  static const String _defaultZoomLink =
      'https://us04web.zoom.us/j/7586268996';
  static const String _defaultZoomPassword = 'BES654321';

  String _meetingDate(dynamic value) {
    final raw = value?.toString().trim() ?? '';
    if (raw.isEmpty) return 'Not available';

    final date = DateTime.tryParse(raw);
    if (date == null) return raw;

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }

  String _meetingStatus(dynamic value) {
    final status = value?.toString().trim() ?? '';
    return status.isEmpty
        ? 'PENDING'
        : status.replaceAll('_', ' ').toUpperCase();
  }

  Color _meetingStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return const Color(0xFF16845B);
      case 'cancelled':
      case 'canceled':
      case 'failed':
        return const Color(0xFFD04444);
      case 'completed':
        return const Color(0xFF2767A5);
      default:
        return const Color(0xFFB7791F);
    }
  }

  String _meetingField(
      Map<String, dynamic> item,
      List<String> keys,
      String fallback,
      ) {
    for (final key in keys) {
      final value = item[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return fallback;
  }

  Widget history(List<dynamic> consultations) {
    final meetings = consultations.whereType<Map>().toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ServiceUi.sectionHeading(
          'Meeting History',
          Icons.video_camera_front_rounded,
        ),
        const SizedBox(height: 8),
        if (meetings.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'No meetings found.',
              style: TextStyle(color: textGrey, fontSize: 12),
            ),
          ),
        ...meetings.map((raw) {
          final item = Map<String, dynamic>.from(raw);
          final rawSlot = item['slot'];
          final slot = rawSlot is Map
              ? Map<String, dynamic>.from(rawSlot)
              : <String, dynamic>{};

          final meetingId = item['id']?.toString() ?? '-';
          final date = _meetingDate(item['date']);
          final start = slot['start_time']?.toString().trim() ?? '';
          final end = slot['end_time']?.toString().trim() ?? '';
          final slotTime = start.isEmpty
              ? 'Not available'
              : end.isEmpty
              ? start
              : '$start - $end';

          final courseId = int.tryParse(item['course_id']?.toString() ?? '');
          final course = courseNames[courseId] ?? 'Course unavailable';
          final status = _meetingStatus(item['status']);
          final statusColor = _meetingStatusColor(status);
          final zoomLink = _meetingField(
            item,
            const ['zoom_link', 'zoom_url', 'meeting_link', 'join_url'],
            _defaultZoomLink,
          );
          final zoomPassword = _meetingField(
            item,
            const ['zoom_password', 'password', 'meeting_password'],
            _defaultZoomPassword,
          );

          return Container(
            margin: const EdgeInsets.only(bottom: 9),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE3EBE6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: title + status
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF5EF),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.video_call_rounded,
                        color: primaryGreen,
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Meeting #$meetingId',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 125),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Date and slot on a single row
                Row(
                  children: [
                    Expanded(
                      child: _meetingInfo(
                        icon: Icons.calendar_month_rounded,
                        label: 'DATE',
                        value: date,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _meetingInfo(
                        icon: Icons.access_time_rounded,
                        label: 'TIME SLOT',
                        value: slotTime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    const Icon(
                      Icons.school_outlined,
                      color: primaryGreen,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Course: ',
                      style: TextStyle(color: textGrey, fontSize: 11),
                    ),
                    Expanded(
                      child: Text(
                        course,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Compact Zoom section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F7F3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.videocam_rounded,
                            color: primaryGreen,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              zoomLink,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: primaryGreen,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          _meetingCopyButton(
                            tooltip: 'Copy meeting link',
                            value: zoomLink,
                            confirmation: 'Meeting link copied.',
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            color: primaryGreen,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Password: ',
                            style: TextStyle(color: textGrey, fontSize: 10.5),
                          ),
                          Expanded(
                            child: Text(
                              zoomPassword,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: textDark,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          _meetingCopyButton(
                            tooltip: 'Copy meeting password',
                            value: zoomPassword,
                            confirmation: 'Meeting password copied.',
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      SizedBox(
                        width: double.infinity,
                        height: 36,
                        child: ElevatedButton.icon(
                          onPressed: () => _joinMeeting(zoomLink),
                          icon: const Icon(
                            Icons.video_camera_front_rounded,
                            size: 16,
                          ),
                          label: const Text(
                            'Join Zoom Meeting',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGreen,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _meetingInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: primaryGreen),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: textGrey,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textDark,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _meetingCopyButton({
    required String tooltip,
    required String value,
    required String confirmation,
  }) {
    return SizedBox(
      width: 32,
      height: 30,
      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
        icon: const Icon(Icons.copy_rounded, size: 15, color: primaryGreen),
        onPressed: () async {
          try {
            await Clipboard.setData(ClipboardData(text: value));
            _showMeetingMessage(confirmation, success: true);
          } catch (_) {
            _showMeetingMessage('Unable to copy.');
          }
        },
      ),
    );
  }

  Future<void> _joinMeeting(String zoomLink) async {
    final uri = Uri.tryParse(zoomLink);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      _showMeetingMessage('Invalid meeting link.');
      return;
    }

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened) _showMeetingMessage('Unable to open Zoom meeting.');
    } catch (_) {
      _showMeetingMessage('Unable to open Zoom meeting.');
    }
  }

  void _showMeetingMessage(String message, {bool success = false}) {
    if (!isMounted()) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: success ? primaryGreen : Colors.red.shade700,
      ),
    );
  }

  Widget remainingMeetings(int count) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.video_call_rounded, color: primaryGreen, size: 25),
          const SizedBox(width: 11),
          const Expanded(
            child: Text(
              'Remaining Meetings',
              style: TextStyle(
                color: textDark,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '$count',
            style: const TextStyle(
              color: primaryGreen,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
