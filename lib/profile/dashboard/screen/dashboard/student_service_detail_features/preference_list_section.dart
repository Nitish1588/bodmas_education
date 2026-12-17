import 'package:flutter/material.dart';

import 'service_theme.dart';

/// Displays the PDF documents returned by:
/// data.cutoffDocuments
///
/// Used by Bodmas Preference List rounds (round_one ... round_six).
/// The parent screen handles opening the URL so existing browser behavior
/// remains centralized in StudentServiceDetailScreen.
class PreferenceListSection extends StatelessWidget {
  const PreferenceListSection({
    super.key,
    required this.documents,
    required this.openServiceUrl,
  });

  static const String _storageBaseUrl =
      'https://bodmaseducation.com/storage/';

  final List<dynamic> documents;


  final Future<void> Function(String url, {required String title})
  openServiceUrl;

  bool _isActive(dynamic value) {
    if (value == null) return true;

    if (value == true || value == 1) return true;

    final normalized = value.toString().trim().toLowerCase();
    return normalized == '1' ||
        normalized == 'true' ||
        normalized == 'yes';
  }

  String _documentUrl(dynamic filePath) {
    final path = filePath?.toString().trim() ?? '';
    if (path.isEmpty) return '';

    if (path.startsWith('https://') || path.startsWith('http://')) {
      return path;
    }

    return '$_storageBaseUrl${path.replaceFirst(RegExp(r'^/+'), '')}';
  }

  List<Map<String, dynamic>> get _availableDocuments {
    return documents
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .where((item) => _isActive(item['is_active']))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final availableDocuments = _availableDocuments;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 36,
              width: 4,
              decoration: BoxDecoration(
                color: gold,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(width: 10),
            const Icon(
              Icons.workspace_premium_rounded,
              color: primaryGreen,
              size: 21,
            ),
            const SizedBox(width: 9),
            const Expanded(
              child: Text(
                'Your Preference List Documents',
                style: TextStyle(
                  color: textDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF5EF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${availableDocuments.length} Files',
                style: const TextStyle(
                  color: primaryGreen,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (availableDocuments.isEmpty)
          _emptyState()
        else
          ...availableDocuments.map(_documentCard),
      ],
    );
  }

  Widget _documentCard(Map<String, dynamic> document) {
    final title = document['title']?.toString().trim().isNotEmpty == true
        ? document['title'].toString().trim()
        : 'Preference List Document';

    final url = _documentUrl(document['file_path']);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primaryGreen.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: url.isEmpty
              ? null
              : () => openServiceUrl(url, title: title),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F0),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: Color(0xFFD94841),
                    size: 27,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Row(
                        children: [
                          Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 13,
                            color: textGrey,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'PDF Document',
                            style: TextStyle(
                              color: textGrey,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF5EF),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.open_in_new_rounded,
                    color: primaryGreen,
                    size: 19,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 28,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primaryGreen.withValues(alpha: 0.08),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.folder_open_rounded,
            color: textGrey,
            size: 38,
          ),
          SizedBox(height: 10),
          Text(
            'No Preference List Documents Yet',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textDark,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Your documents will appear here once they are uploaded.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textGrey,
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
