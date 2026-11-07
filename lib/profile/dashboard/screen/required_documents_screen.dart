import 'package:flutter/material.dart';

class RequiredDocumentsScreen extends StatefulWidget {
  const RequiredDocumentsScreen({super.key});

  @override
  State<RequiredDocumentsScreen> createState() =>
      _RequiredDocumentsScreenState();
}

class _RequiredDocumentsScreenState extends State<RequiredDocumentsScreen> {
  static const Color primaryGreen = Color(0xFF0B6E5D);
  static const Color gold = Color(0xFFF2C14E);
  static const Color background = Color(0xFFF7F9F7);

  final List<String> requiredDocuments = [
    '10th Marksheet',
    '12th Marksheet',
    'NEET Scorecard',
    'NEET Admit Card',
    'Aadhaar Card',
    'Passport Size Photograph',
    'Category Certificate',
    'Domicile Certificate',
  ];

  final List<String> uploadedDocuments = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(title: const Text('Documents')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),

              const SizedBox(height: 16),

              _requiredDocuments(),

              const SizedBox(height: 16),

              _uploadSection(),

              const SizedBox(height: 18),

              _uploadedSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryGreen, Color(0xFF66BB6A)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.description_rounded,
              color: primaryGreen,
              size: 27,
            ),
          ),
          SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upload Required Documents',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Keep your documents clear and readable.',
                  style: TextStyle(color: Colors.white, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _requiredDocuments() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F7E5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryGreen.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Required Documents',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: Color(0xFF263238),
            ),
          ),
          const SizedBox(height: 12),
          ...requiredDocuments.map(
            (document) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: primaryGreen,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      document,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF455A64),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE4E9E4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Documents',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: Color(0xFF263238),
            ),
          ),
          const SizedBox(height: 12),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAF8),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFFDDE5DD)),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.cloud_upload_outlined,
                  size: 36,
                  color: primaryGreen,
                ),
                SizedBox(height: 7),
                Text(
                  'Choose files',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF455A64),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'PDF, JPG, PNG • Max 2 MB per file',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Color(0xFF78909C)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 13),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: () {
                // TODO: File picker
              },
              icon: const Icon(Icons.upload_rounded, size: 20),
              label: const Text(
                'Upload Documents',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadedSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE4E9E4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Uploaded Documents',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF263238),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${uploadedDocuments.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF9A7100),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (uploadedDocuments.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Icon(
                      Icons.folder_open_outlined,
                      size: 38,
                      color: Color(0xFFB0BEC5),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'No documents uploaded yet.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF78909C)),
                    ),
                  ],
                ),
              ),
            )
          else
            ...uploadedDocuments.map(
              (document) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(Icons.description_outlined, color: primaryGreen),
                ),
                title: Text(document),
                trailing: const Icon(Icons.check_circle, color: primaryGreen),
              ),
            ),
        ],
      ),
    );
  }
}
