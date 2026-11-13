// Original file paths are unchanged. URL logic is shared by cut-offs and notices.
class ServiceFileUrls {
  static const String packageImageBase = 'https://bodmaseducation.com/storage/package/';
  static const String packagePdfBase = 'https://bodmaseducation.com/storage/package/package_pdf/';
  static const String noticeFileBase = 'https://bodmaseducation.com/storage/notices/';

  static String join(String base, dynamic file) {
    final value = file?.toString().trim() ?? '';
    if (value.isEmpty) return '';
    if (value.startsWith('https://') || value.startsWith('http://')) {
      return value;
    }
    return '$base${value.replaceFirst(RegExp(r'^/+'), '')}';
  }
}
