import 'package:flutter/material.dart';
import 'file_urls.dart';
import 'service_theme.dart';

// No changes to source-versus-file URL selection or button action.
class NotificationSection {
  static Widget noticeCard(
    dynamic rawItem, {
    required Future<void> Function(String url, {required String title}) openServiceUrl,
  }) {
    final item = rawItem is Map
        ? Map<String, dynamic>.from(rawItem)
        : <String, dynamic>{};

    final title = item['title']?.toString() ?? 'Notification';
    final description = item['description']?.toString() ?? '';
    final date = item['date']?.toString() ?? '';
    final round = item['round']?.toString() ?? '';

    final sourceUrl = item['source_url']?.toString().trim() ?? '';
    final fileUrl = ServiceFileUrls.join(
      ServiceFileUrls.noticeFileBase,
      item['file'],
    );
    final documentUrl = sourceUrl.isNotEmpty ? sourceUrl : fileUrl;
    final hasDocument = documentUrl.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5ECE7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 35,
                width: 35,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5EF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: primaryGreen,
                  size: 18,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  date,
                  style: const TextStyle(color: textGrey, fontSize: 10),
                ),
              ),
              if (round.isNotEmpty && round != 'null')
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF5DA),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Round $round',
                    style: const TextStyle(
                      color: Color(0xFFAD8300),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: textDark,
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (description.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              description,
              style: const TextStyle(
                color: textGrey,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ],
          if (hasDocument) ...[
            const SizedBox(height: 9),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => openServiceUrl(fileUrl, title: title),
                icon: const Icon(Icons.open_in_new_rounded, size: 15),
                label: Text(sourceUrl.isNotEmpty ? 'Open Notice' : 'View PDF'),
                style: TextButton.styleFrom(
                  foregroundColor: primaryGreen,
                  textStyle: const TextStyle(
                    fontSize: 11,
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
