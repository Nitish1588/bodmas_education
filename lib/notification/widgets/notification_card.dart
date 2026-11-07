import 'dart:io';
import 'package:bodmas_education/widgets/app_snackbar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../model/notification_model.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';

class NotificationCard extends StatefulWidget {
  final NotificationModel notification;

  const NotificationCard({super.key, required this.notification});

  @override
  State<NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<NotificationCard> {
  bool isOpening = false;


  bool isSharing = false;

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
  // BUILD FILE URL
  // ============================================================

  String _getFileUrl(String file) {
    final value = file.trim();

    final uri = Uri.tryParse(value);

    // Already a complete URL
    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http')) {
      return value;
    }

    // Remove duplicate storage path
    String path = value.replaceAll('\\', '/');

    path = path.replaceFirst(RegExp(r'^/+'), '');

    if (path.startsWith('storage/notices/')) {
      path = path.substring('storage/notices/'.length);
    } else if (path.startsWith('notices/')) {
      path = path.substring('notices/'.length);
    }

    final encodedPath = path
        .split('/')
        .map((part) => Uri.encodeComponent(part))
        .join('/');

    return '$storageBaseUrl/$encodedPath';
  }

// ============================================================
// SHARE NOTIFICATION
// ============================================================

  Future<void> shareNotice() async {
    if (isSharing) return;

    setState(() => isSharing = true);

    try {
      final notification = widget.notification;

      // Prepare title and description
      final String title = notification.title.trim();
      final String description = notification.description.trim();

      final StringBuffer shareText = StringBuffer();

      shareText.writeln(title);
      shareText.writeln();

      if (description.isNotEmpty) {
        shareText.writeln(description);
      }

      // Add source URL
      if (hasSourceUrl) {
        shareText.writeln();
        shareText.writeln('Read More:');
        shareText.writeln(notification.sourceUrl!.trim());
      }

      List<XFile> files = [];

      // Download PDF / Image
      if (hasFile) {
        final file = notification.file!.trim();
        final fileUrl = _getFileUrl(file);

        final uri = Uri.parse(fileUrl);

        final fileName = uri.pathSegments.isNotEmpty
            ? uri.pathSegments.last
            : 'notice.pdf';

        final dir = await getTemporaryDirectory();

        final filePath = '${dir.path}/$fileName';

        await Dio().download(
          fileUrl,
          filePath,
          options: Options(
            followRedirects: true,
            validateStatus: (status) =>
            status != null && status >= 200 && status < 300,
          ),
        );

        final downloadedFile = File(filePath);

        if (!await downloadedFile.exists() ||
            await downloadedFile.length() == 0) {
          throw Exception('File download failed');
        }

        files.add(
          XFile(
            filePath,
            name: fileName,
          ),
        );
      }

      // ============================================================
      // SHARE TITLE + DESCRIPTION + FILE / LINK
      // ============================================================

      final params = ShareParams(
        subject: title,
        text: shareText.toString(),

        // Empty files list kabhi pass mat karo
        files: files.isNotEmpty ? files : null,
      );

      await SharePlus.instance.share(params);

    } catch (e, stackTrace) {
      debugPrint('SHARE ERROR: $e');
      debugPrint('$stackTrace');

      if (!mounted) return;

      AppSnackBar.show(
        context,
        message: 'Unable to share notification.',
        type: SnackBarType.error,
      );

    } finally {
      if (mounted) {
        setState(() => isSharing = false);
      }
    }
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


              const SizedBox(width: 8),

              // SHARE ICON - TOP RIGHT
              Material(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: isSharing ? null : shareNotice,
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 34,
                    height: 34,
                    child: Center(
                      child: isSharing
                          ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF15803D),
                        ),
                      )
                          : const Icon(
                        Icons.share_rounded,
                        size: 18,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ),
                ),
              ),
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
