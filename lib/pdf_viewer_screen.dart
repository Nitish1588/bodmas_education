import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import '../../login/services/session.dart';

class PdfViewerScreen extends StatefulWidget {
  final String pdfUrl;
  final String title;

  const PdfViewerScreen({
    super.key,
    required this.pdfUrl,
    this.title = 'Document',
  });

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  String? _localPath;
  String? _error;
  bool _loading = true;
  int _totalPages = 0;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _downloadPdf();
  }


  Future<void> _downloadPdf() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
      _localPath = null;
    });

    try {
      final uri = Uri.tryParse(widget.pdfUrl);

      if (uri == null ||
          !uri.hasAuthority ||
          !['http', 'https'].contains(uri.scheme)) {
        throw Exception('Invalid PDF URL: ${widget.pdfUrl}');
      }

      final token = await Session.getToken();

      final directory = await getTemporaryDirectory();
      final filePath =
          '${directory.path}/bodmas_${DateTime.now().millisecondsSinceEpoch}.pdf';

      final headers = <String, dynamic>{
        'Accept': 'application/pdf, application/octet-stream, */*',
      };

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final dio = Dio();

      debugPrint('========== PDF DEBUG ==========');
      debugPrint('PDF URL: ${widget.pdfUrl}');
      debugPrint('TOKEN AVAILABLE: ${token != null && token.isNotEmpty}');

      final response = await dio.get<List<int>>(
        widget.pdfUrl,
        options: Options(
          headers: headers,
          responseType: ResponseType.bytes,
          followRedirects: true,
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 30),
          validateStatus: (status) =>
          status != null && status >= 200 && status < 300,
        ),
      );

      final bytes = response.data;

      debugPrint('PDF STATUS: ${response.statusCode}');
      debugPrint(
        'PDF CONTENT TYPE: ${response.headers.value('content-type')}',
      );
      debugPrint('PDF SIZE: ${bytes?.length ?? 0} bytes');

      if (bytes == null || bytes.isEmpty) {
        throw Exception('Server returned an empty PDF.');
      }

      final signature = String.fromCharCodes(
        bytes.take(5).toList(),
      );

      debugPrint('PDF SIGNATURE: $signature');

      if (signature != '%PDF-') {
        final preview = String.fromCharCodes(
          bytes.take(300).toList(),
        );

        debugPrint('INVALID PDF RESPONSE: $preview');

        throw Exception(
          'Server did not return a PDF. Check the PDF URL and API access.',
        );
      }

      final file = File(filePath);
      await file.writeAsBytes(bytes, flush: true);

      if (!mounted) return;

      setState(() {
        _localPath = filePath;
        _loading = false;
      });

      debugPrint('PDF SAVED: $filePath');
      debugPrint('========== PDF SUCCESS ==========');
    } on DioException catch (e) {
      debugPrint('========== PDF DIO ERROR ==========');
      debugPrint('ERROR TYPE: ${e.type}');
      debugPrint('ERROR MESSAGE: ${e.message}');
      debugPrint('ERROR URL: ${e.requestOptions.uri}');
      debugPrint('HTTP STATUS: ${e.response?.statusCode}');
      debugPrint('RESPONSE HEADERS: ${e.response?.headers}');
      debugPrint('RESPONSE DATA: ${e.response?.data}');
      debugPrint('========== PDF ERROR END ==========');

      if (!mounted) return;

      setState(() {
        _loading = false;
        _error =
        'PDF download failed (${e.response?.statusCode ?? e.type}). '
            'Check the debug logs.';
      });
    } catch (e, stack) {
      debugPrint('PDF ERROR: $e');
      debugPrint('$stack');

      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF4CAF50);
    const gold = Color(0xFFF2C14E);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F5),
      appBar: AppBar(

        title: Text(
          widget.title,
         
        ),
        actions: [
          if (_totalPages > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '${_currentPage + 1}/$_totalPages',
                  style: const TextStyle(
                    color: Color(0xffffffff),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF0B6E5D)),
            SizedBox(height: 16),
            Text('Loading document...'),
          ],
        ),
      )
          : _error != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.picture_as_pdf_outlined,
                size: 55,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _downloadPdf,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      )
          : _localPath != null
          ? PDFView(
        filePath: _localPath!,
        enableSwipe: true,
        swipeHorizontal: false,
        autoSpacing: true,
        pageFling: true,
        pageSnap: true,
        onRender: (pages) {
          if (!mounted) return;
          setState(() {
            _totalPages = pages ?? 0;
          });
        },
        onPageChanged: (page, total) {
          if (!mounted) return;
          setState(() {
            _currentPage = page ?? 0;
            _totalPages = total ?? _totalPages;
          });
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            _error = 'PDF rendering failed: $error';
          });
        },
      )
          : const SizedBox.shrink(),
    );
  }
}
