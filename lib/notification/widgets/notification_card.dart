import 'package:bodmas_education/widgets/app_snackbar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../model/notification_model.dart';

class NotificationCard extends StatefulWidget {
  final NotificationModel notification;

  const NotificationCard({super.key, required this.notification});

  @override
  State<NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<NotificationCard> {
  bool isOpening = false;

  static const String storageBaseUrl =
      "https://bodmaseducation.com/storage/notices";

  // ============================================================
  // CHECK SOURCE URL
  // ============================================================

  bool get hasSourceUrl {
    final sourceUrl = widget.notification.sourceUrl;

    return sourceUrl != null && sourceUrl.trim().isNotEmpty;
  }

  // ============================================================
  // CHECK FILE
  // ============================================================

  bool get hasFile {
    final file = widget.notification.file;

    return file != null && file.trim().isNotEmpty;
  }

  // ============================================================
  // OPEN NOTICE
  //
  // Priority:
  // 1. source_url
  // 2. file
  // ============================================================

  Future<void> openNotice() async {
    if (isOpening) return;

    if (!hasSourceUrl && !hasFile) {
      AppSnackBar.show(
        context,
        message: "Notice file is not available.",
        type: SnackBarType.error,
      );

      return;
    }

    setState(() {
      isOpening = true;
    });

    try {
      // ========================================================
      // EXTERNAL WEBSITE
      // ========================================================

      if (hasSourceUrl) {
        await _openExternalUrl(widget.notification.sourceUrl!.trim());

        return;
      }

      // ========================================================
      // INTERNAL FILE
      // ========================================================

      await _openFile(widget.notification.file!.trim());
    } catch (e) {
      debugPrint("Notification open error: $e");

      if (!mounted) return;

      AppSnackBar.show(
        context,
        message: "Unable to open the notice.",
        type: SnackBarType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          isOpening = false;
        });
      }
    }
  }

  // ============================================================
  // OPEN EXTERNAL URL
  // ============================================================

  Future<void> _openExternalUrl(String url) async {
    final uri = Uri.tryParse(url);

    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw Exception("Invalid source URL");
    }

    final bool launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched) {
      throw Exception("Could not launch source URL");
    }
  }
  // fgja;t if (json==notjeson && jeson ==!json
  // ============================================================
  // DOWNLOAD + OPEN FILE
  // ============================================================

  Future<void> _openFile(String fileName) async {
    final url = "$storageBaseUrl/$fileName";

    final dir = await getTemporaryDirectory();

    final filePath = "${dir.path}/$fileName";

    await Dio().download(url, filePath);

    if (!mounted) return;

    await OpenFile.open(filePath);
  }

  // ============================================================
  // TODAY
  // ============================================================

  bool get isToday {
    final createdAt = widget.notification.createdAt;

    if (createdAt == null) {
      return false;
    }

    final now = DateTime.now();

    return createdAt.year == now.year &&
        createdAt.month == now.month &&
        createdAt.day == now.day;
  }

  // ============================================================
  // DATE
  // ============================================================

  String formatDate(DateTime? date) {
    if (date == null) {
      return '';
    }

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return "$day/$month/${date.year}";
  }

  // ============================================================
  // NOTICE ICON
  // ============================================================

  IconData get noticeIcon {
    if (hasSourceUrl) {
      return Icons.open_in_new_rounded;
    }

    if (widget.notification.isImage) {
      return Icons.image_rounded;
    }

    return Icons.picture_as_pdf_rounded;
  }

  // ============================================================
  // NOTICE ICON COLOR
  // ============================================================

  Color get noticeIconColor {
    if (hasSourceUrl) {
      return const Color(0xFF2563EB);
    }

    if (widget.notification.isImage) {
      return const Color(0xFF2563EB);
    }

    return const Color(0xFFDC2626);
  }

  // ============================================================
  // NOTICE BACKGROUND
  // ============================================================

  Color get noticeBackgroundColor {
    if (hasSourceUrl) {
      return const Color(0xFFDBEAFE);
    }

    if (widget.notification.isImage) {
      return const Color(0xFFDBEAFE);
    }

    return const Color(0xFFFEE2E2);
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final notification = widget.notification;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ====================================================
          // TOP INFORMATION
          // ====================================================
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ==================================================
              // TODAY INDICATOR
              // ==================================================
              if (isToday) ...[
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 7),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEF4444),
                    shape: BoxShape.circle,
                  ),
                ),
              ],

              // ==================================================
              // TYPE
              // ==================================================
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      notification.displayType.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF15803D),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .3,
                      ),
                    ),
                  ),
                ),
              ),

              // ==================================================
              // DATE
              // ==================================================
              if (notification.createdAt != null) ...[
                const SizedBox(width: 8),

                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: Color(0xFF94A3B8),
                    ),

                    const SizedBox(width: 4),

                    Text(
                      formatDate(notification.createdAt),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],

              // ==================================================
              // NOTICE ACTION BUTTON
              // ==================================================
              if (hasSourceUrl || hasFile) ...[
                const SizedBox(width: 8),

                InkWell(
                  onTap: openNotice,
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: noticeBackgroundColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: isOpening
                        ? const Padding(
                            padding: EdgeInsets.all(8),
                            child: CircularProgressIndicator(
                              color: Color(0xFF0B6E5D),
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(noticeIcon, color: noticeIconColor, size: 18),
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 10),

          // ====================================================
          // TITLE
          // ====================================================
          Text(
            notification.title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
              height: 1.2,
            ),
          ),

          const SizedBox(height: 4),

          // ====================================================
          // DESCRIPTION
          // ====================================================
          Text(
            notification.description,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
              height: 1.4,
            ),
          ),

          const SizedBox(height: 8),

          // ====================================================
          // BOTTOM META
          // ====================================================
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              // ==================================================
              // STATE
              // ==================================================
              if (notification.state?.name != null &&
                  notification.state!.name!.trim().isNotEmpty)
                _MetaChip(
                  icon: Icons.location_on_outlined,
                  label: notification.state!.name!,
                ),

              // ==================================================
              // ROUND
              // ==================================================
              if (notification.round != null)
                _MetaChip(
                  icon: Icons.layers_outlined,
                  label: "Round ${notification.round}",
                ),

              // ==================================================
              // NOTICE TYPE
              // ==================================================
              if (notification.noticeType?.name != null &&
                  notification.noticeType!.name!.trim().isNotEmpty)
                _MetaChip(
                  icon: Icons.category_outlined,
                  label: notification.noticeType!.name!,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ================================================================
// META CHIP
// ================================================================

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF64748B)),

          const SizedBox(width: 4),

          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF475569),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
