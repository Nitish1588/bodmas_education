import 'package:flutter/material.dart';
import 'file_urls.dart';
import 'service_theme.dart';

// PDF cards: uses the original route callback supplied by the screen.
class CutoffSection {
  static Widget documentCard(
    dynamic rawItem, {
    required Future<void> Function(String url, {required String title}) openServiceUrl,
  }) {
    final item = rawItem is Map
        ? Map<String, dynamic>.from(rawItem)
        : <String, dynamic>{};

    final title =
        item['product_name']?.toString() ??
        item['title']?.toString() ??
        'Cut-Off Document';
    final description = item['description']?.toString() ?? '';
    final year = item['year']?.toString() ?? '';
    final imageUrl = ServiceFileUrls.join(
      ServiceFileUrls.packageImageBase,
      item['images'],
    );
    final pdfUrl = ServiceFileUrls.join(
      ServiceFileUrls.packagePdfBase,
      item['file'],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5ECE7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: SizedBox(
              width: 76,
              height: 100,
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _documentPlaceholder(),
                    )
                  : _documentPlaceholder(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 12.5,
                    height: 1.35,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (year.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Year: $year',
                    style: const TextStyle(color: textGrey, fontSize: 10),
                  ),
                ],
                if (description.trim().isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: textGrey,
                      fontSize: 10,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 9),
                Row(
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      color: primaryGreen,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Unlocked',
                      style: TextStyle(
                        color: primaryGreen,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                if (pdfUrl.isNotEmpty) ...[
                  const SizedBox(height: 9),
                  SizedBox(
                    height: 35,
                    child: ElevatedButton.icon(
                      onPressed: () => openServiceUrl(pdfUrl, title: title),
                      icon: const Icon(Icons.picture_as_pdf_rounded, size: 15),
                      label: const Text('View PDF'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: textDark,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        textStyle: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _documentPlaceholder() {
    return Container(
      color: const Color(0xFFEAF5EF),
      alignment: Alignment.center,
      child: const Icon(
        Icons.picture_as_pdf_rounded,
        color: primaryGreen,
        size: 31,
      ),
    );
  }
}
