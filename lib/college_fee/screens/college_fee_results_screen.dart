import 'package:flutter/material.dart';

import '../models/college_fee_model.dart';
import '../services/college_fee_service.dart';

class CollegeFeeResultsScreen extends StatefulWidget {
  const CollegeFeeResultsScreen({super.key, required this.filters});

  final Map<String, dynamic> filters;

  @override
  State<CollegeFeeResultsScreen> createState() =>
      _CollegeFeeResultsScreenState();
}

class _CollegeFeeResultsScreenState extends State<CollegeFeeResultsScreen> {
  static const Color green = Color(0xFF2E7D32);
  static const Color darkGreen = Color(0xFF174D32);
  static const Color gold = Color(0xFFF2C14E);
  static const Color background = Color(0xFFF5F8F5);
  static const Color textColor = Color(0xFF203126);
  static const Color muted = Color(0xFF718078);

  final CollegeFeeService _service = CollegeFeeService();

  List<CollegeFeeRecord> _records = [];

  bool _loading = true;
  String? _error;

  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;
  final int _perPage = 15;

  @override
  void initState() {
    super.initState();
    _loadResults(page: 1);
  }

  Future<void> _loadResults({required int page}) async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await _service.fetchCollegeFees(
        filters: widget.filters,
        page: page,
        perPage: _perPage,
      );

      if (!mounted) return;

      setState(() {
        _records = response.data;
        _currentPage = response.meta.currentPage;
        _lastPage = response.meta.lastPage;
        _total = response.meta.total;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  String _money(dynamic value) {
    if (value == null) return 'Not available';

    final number = value is num
        ? value.toDouble()
        : double.tryParse(value.toString());

    if (number == null) return 'Not available';

    if (number >= 10000000) {
      final crore = number / 10000000;
      return '₹${crore.toStringAsFixed(crore == crore.roundToDouble() ? 0 : 2)} Cr';
    }

    if (number >= 100000) {
      final lakh = number / 100000;
      return '₹${lakh.toStringAsFixed(lakh == lakh.roundToDouble() ? 0 : 2)} L';
    }

    return '₹${number.toStringAsFixed(0)}';
  }

  String _value(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Not available';
    }
    return value;
  }

  String _courseTitle(CollegeFeeRecord item) {
    final course = item.courseName;
    final branch = item.branchName;

    if (course != 'Not available' &&
        branch != 'Not available' &&
        course.toLowerCase() != branch.toLowerCase()) {
      return '$course • $branch';
    }

    if (course != 'Not available') return course;
    return branch;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('College Results'),
        actions: [
          IconButton(
            tooltip: 'Refresh results',
            onPressed: _loading ? null : () => _loadResults(page: _currentPage),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? _loadingView()
            : _error != null
            ? _errorView()
            : _records.isEmpty
            ? _emptyView()
            : _resultsView(),
      ),
    );
  }

  Widget _loadingView() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 42,
            height: 42,
            child: CircularProgressIndicator(color: green, strokeWidth: 3),
          ),
          SizedBox(height: 18),
          Text(
            'Finding matching colleges...',
            style: TextStyle(
              color: textColor,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Please wait while we load fee details.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _errorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 76,
              width: 76,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: .08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: Colors.redAccent,
                size: 36,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Could not load results',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w800,
                fontSize: 19,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => _loadResults(page: _currentPage),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
              style: FilledButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 92,
              width: 92,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F3E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                color: green,
                size: 44,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No colleges found',
              style: TextStyle(
                color: textColor,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Try changing your filters to find more colleges.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.tune_rounded),
              label: const Text('Change filters'),
              style: OutlinedButton.styleFrom(
                foregroundColor: green,
                side: const BorderSide(color: green),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultsView() {
    return RefreshIndicator(
      color: green,
      onRefresh: () => _loadResults(page: _currentPage),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(15, 12, 15, 20),
        children: [
          _summaryCard(),
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Matching colleges',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F2E5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$_total found',
                  style: const TextStyle(
                    color: darkGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          const Text(
            'Review college information and available fee details.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          ..._records.asMap().entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _collegeCard(entry.value, entry.key),
            ),
          ),
          if (_lastPage > 1) ...[const SizedBox(height: 4), _pagination()],
        ],
      ),
    );
  }

  Widget _summaryCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [darkGreen, green],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: green.withValues(alpha: .18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: .2)),
            ),
            child: const Icon(Icons.school_rounded, color: gold, size: 25),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your college matches',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  '$_total colleges available',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 21,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Page $_currentPage of $_lastPage',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(Icons.verified_rounded, color: gold, size: 25),
        ],
      ),
    );
  }

  Widget _collegeCard(CollegeFeeRecord item, int index) {
    final collegeName = _value(item.collegeName);
    final city = _value(item.cityName);
    final state = _value(item.stateName);
    final type = _value(item.collegeType);
    final course = _courseTitle(item);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5ECE6)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF183C25).withValues(alpha: .045),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 15, 15, 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F3E9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    color: green,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        collegeName,
                        style: const TextStyle(
                          color: textColor,
                          fontSize: 14,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: green,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              '$city, $state',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 11,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEDF1ED)),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    _tag(type, const Color(0xFFE8F3E9), darkGreen),
                    _tag(
                      _value(item.academicYear),
                      const Color(0xFFFFF4D8),
                      const Color(0xFF785A00),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'COURSE & ADMISSION',
                  style: TextStyle(
                    color: muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .8,
                  ),
                ),
                const SizedBox(height: 7),
                _detailRow(Icons.menu_book_outlined, 'Course', course),
                _detailRow(
                  Icons.confirmation_number_outlined,
                  'Quota',
                  _value(item.quota),
                ),
                _detailRow(
                  Icons.category_outlined,
                  'Category',
                  _value(item.category),
                ),
                _detailRow(
                  Icons.event_seat_outlined,
                  'Seat type',
                  _value(item.seatType),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F9F6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE8EEE8)),
                  ),
                  child: Column(
                    children: [
                      _feeRow(
                        'Tuition fee',
                        _money(item.tuitionFee),
                        highlight: true,
                      ),
                      const SizedBox(height: 8),
                      _feeRow('Hostel fee', _money(item.hostelFee)),
                      const SizedBox(height: 8),
                      _feeRow(
                        'Total course expenses',
                        _money(item.totalCourseExpenses),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(height: 1, color: Color(0xFFDCE5DC)),
                      ),
                      _feeRow(
                        'Net cost',
                        _money(item.netCost),
                        highlight: true,
                        netCost: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 15,
                      color: muted,
                    ),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'Verify final fees with the college.',
                        style: TextStyle(color: muted, fontSize: 10),
                      ),
                    ),
                    Text(
                      '#${index + 1 + ((_currentPage - 1) * _perPage)}',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: green),
          const SizedBox(width: 8),
          SizedBox(
            width: 76,
            child: Text(
              label,
              style: const TextStyle(color: muted, fontSize: 11),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: textColor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _feeRow(
    String label,
    String value, {
    bool highlight = false,
    bool netCost = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: highlight ? darkGreen : muted,
              fontSize: highlight ? 12 : 11,
              fontWeight: highlight ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: netCost ? green : textColor,
              fontSize: highlight ? 14 : 12,
              fontWeight: highlight ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _pagination() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5ECE6)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _currentPage > 1
                  ? () => _loadResults(page: _currentPage - 1)
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
              label: const Text('Previous'),
              style: OutlinedButton.styleFrom(
                foregroundColor: green,
                side: const BorderSide(color: Color(0xFFD7E4D8)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                Text(
                  '$_currentPage / $_lastPage',
                  style: const TextStyle(
                    color: darkGreen,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
                const Text(
                  'Page',
                  style: TextStyle(color: muted, fontSize: 10),
                ),
              ],
            ),
          ),
          Expanded(
            child: FilledButton.icon(
              onPressed: _currentPage < _lastPage
                  ? () => _loadResults(page: _currentPage + 1)
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
              label: const Text('Next'),
              iconAlignment: IconAlignment.end,
              style: FilledButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
