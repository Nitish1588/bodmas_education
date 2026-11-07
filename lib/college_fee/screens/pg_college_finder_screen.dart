import 'package:flutter/material.dart';

import 'package:bodmas_education/widgets/app_dropdown.dart';
import 'package:bodmas_education/widgets/app_primary_button.dart';
import 'package:bodmas_education/widgets/app_theme.dart';
import 'package:bodmas_education/widgets/section_card.dart';
import 'package:bodmas_education/widgets/widget_ui.dart';

import '../services/college_fee_service.dart';
import 'college_fee_results_screen.dart';

class PgCollegeFinderScreen extends StatefulWidget {
  const PgCollegeFinderScreen({super.key});

  @override
  State<PgCollegeFinderScreen> createState() => _PgCollegeFinderScreenState();
}

class _PgCollegeFinderScreenState extends State<PgCollegeFinderScreen> {
  final CollegeFeeService _service = CollegeFeeService();

  bool _filtersLoading = true;
  bool _openingResults = false;

  String? _filterError;
  Map<String, dynamic> _filterData = {};

  final Map<String, String> _selected = {
    'state': 'All States',
    'city': 'All Cities',
    'college': 'All Colleges',
    'college_type': 'All Types',
    'quota': 'All Quotas',
    'category': 'All Categories',
    'seat_type': 'All Seat Types',
    'course_type': 'All Courses',
    'branch': 'All Specialities',
    'academic_year': 'All Years',
  };

  final Map<String, bool> _expanded = {};

  int _scholarship = 0;
  double _maxTuition = 10000000;

  @override
  void initState() {
    super.initState();
    _loadFilters();
  }

  // ------------------------------------------------------------
  // FILTER API
  // ------------------------------------------------------------

  Future<void> _loadFilters() async {
    if (!mounted) return;

    setState(() {
      _filtersLoading = true;
      _filterError = null;
    });

    try {
      final data = await _service.fetchFilters();

      if (!mounted) return;

      setState(() {
        _filterData = data;
        _filtersLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _filtersLoading = false;
        _filterError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // ------------------------------------------------------------
  // FILTER OPTIONS
  // ------------------------------------------------------------

  List<String> _stringOptions(String key, String allLabel) {
    final values = _filterData[key];
    final result = <String>[allLabel];

    if (values is List) {
      for (final value in values) {
        String? text;

        if (value is String || value is num) {
          text = value.toString();
        } else if (value is Map) {
          text = value['name']?.toString();
        }

        if (text != null && text.trim().isNotEmpty && !result.contains(text)) {
          result.add(text);
        }
      }
    }

    return result;
  }

  List<String> get _stateOptions => _stringOptions('states', 'All States');

  List<String> get _cityOptions {
    final selectedState = _selected['state'];

    if (selectedState == null || selectedState == 'All States') {
      return _stringOptions('cities', 'All Cities');
    }

    final colleges = _filterData['colleges'];
    if (colleges is! List) {
      return ['All Cities'];
    }

    final cities = <String>{};

    for (final item in colleges) {
      if (item is! Map) continue;

      if (item['state']?.toString() == selectedState) {
        final city = item['city']?.toString();

        if (city != null && city.trim().isNotEmpty) {
          cities.add(city);
        }
      }
    }

    final sortedCities = cities.toList()..sort();

    return ['All Cities', ...sortedCities];
  }

  List<String> get _collegeOptions {
    final items = _filterData['colleges'];

    if (items is! List) {
      return ['All Colleges'];
    }

    final selectedState = _selected['state'];
    final selectedCity = _selected['city'];
    final names = <String>[];

    for (final item in items) {
      if (item is! Map) continue;

      if (selectedState != 'All States' &&
          item['state']?.toString() != selectedState) {
        continue;
      }

      if (selectedCity != 'All Cities' &&
          item['city']?.toString() != selectedCity) {
        continue;
      }

      final name = item['name']?.toString();

      if (name != null && name.trim().isNotEmpty && !names.contains(name)) {
        names.add(name);
      }
    }

    names.sort();

    return ['All Colleges', ...names];
  }

  List<String> get _typeOptions => _stringOptions('college_types', 'All Types');

  List<String> get _quotaOptions => _stringOptions('quotas', 'All Quotas');

  List<String> get _categoryOptions =>
      _stringOptions('categories', 'All Categories');

  List<String> get _seatTypeOptions =>
      _stringOptions('seat_types', 'All Seat Types');

  List<String> get _courseOptions =>
      _stringOptions('course_types', 'All Courses');

  List<String> get _branchOptions =>
      _stringOptions('branches', 'All Specialities');

  List<String> get _yearOptions =>
      _stringOptions('academic_years', 'All Years');

  // ------------------------------------------------------------
  // FILTER COUNTER & DEFAULTS
  // ------------------------------------------------------------

  int get _activeFilters {
    final selectedCount = _selected.entries.where((entry) {
      return entry.value != _defaultValue(entry.key);
    }).length;

    return selectedCount +
        (_scholarship > 0 ? 1 : 0) +
        (_maxTuition < 10000000 ? 1 : 0);
  }

  String _defaultValue(String key) {
    switch (key) {
      case 'state':
        return 'All States';
      case 'city':
        return 'All Cities';
      case 'college':
        return 'All Colleges';
      case 'college_type':
        return 'All Types';
      case 'quota':
        return 'All Quotas';
      case 'category':
        return 'All Categories';
      case 'seat_type':
        return 'All Seat Types';
      case 'course_type':
        return 'All Courses';
      case 'branch':
        return 'All Specialities';
      case 'academic_year':
        return 'All Years';
      default:
        return '';
    }
  }

  // ------------------------------------------------------------
  // BUILD API FILTERS
  // ------------------------------------------------------------

  Map<String, dynamic> _buildApiFilters() {
    final result = <String, dynamic>{};

    void add(String selectedKey, String apiKey, String allValue) {
      final value = _selected[selectedKey];

      if (value != null && value != allValue) {
        result[apiKey] = value;
      }
    }

    add('state', 'state', 'All States');
    add('city', 'city', 'All Cities');
    add('college_type', 'college_type', 'All Types');
    add('quota', 'quota', 'All Quotas');
    add('category', 'category', 'All Categories');
    add('seat_type', 'seat_type', 'All Seat Types');
    add('course_type', 'course_type', 'All Courses');
    add('branch', 'branch', 'All Specialities');
    add('academic_year', 'academic_year', 'All Years');

    // API ko college name ke bajay college ID bhejo.
    final collegeName = _selected['college'];

    if (collegeName != null && collegeName != 'All Colleges') {
      final items = _filterData['colleges'];

      if (items is List) {
        for (final item in items) {
          if (item is Map && item['name']?.toString() == collegeName) {
            final id = item['id'];

            if (id != null) {
              result['college_id'] = id;
            }

            break;
          }
        }
      }
    }

    if (_scholarship > 0) {
      result['scholarship_percentage'] = _scholarship;
    }

    if (_maxTuition < 10000000) {
      result['max_tuition'] = _maxTuition.round();
    }

    return result;
  }

  // ------------------------------------------------------------
  // SEARCH: OPEN SEPARATE RESULTS SCREEN
  // ------------------------------------------------------------

  Future<void> _openResults() async {
    if (_openingResults) return;

    FocusScope.of(context).unfocus();

    if (_filtersLoading) return;

    if (_filterError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please load the filters before searching.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _openingResults = true);

    try {
      final selectedFilters = _buildApiFilters();

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CollegeFeeResultsScreen(filters: selectedFilters),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _openingResults = false);
      }
    }
  }

  // ------------------------------------------------------------
  // RESET & SELECTION
  // ------------------------------------------------------------

  void _reset() {
    setState(() {
      _selected.updateAll((key, value) => _defaultValue(key));

      _expanded.clear();
      _scholarship = 0;
      _maxTuition = 10000000;
    });
  }

  void _select(String key, String value) {
    setState(() {
      _selected[key] = value;
      _expanded[key] = false;

      if (key == 'state') {
        _selected['city'] = 'All Cities';
        _selected['college'] = 'All Colleges';
      } else if (key == 'city') {
        _selected['college'] = 'All Colleges';
      }
    });
  }

  // ------------------------------------------------------------
  // REUSABLE DROPDOWN
  // ------------------------------------------------------------

  Widget _dropdown({
    required String keyName,
    required String title,
    required IconData icon,
    required String value,
    required List<String> options,
  }) {
    final isExpanded = _expanded[keyName] ?? false;

    // Agar parent filter change hone se selected option hat gaya,
    // dropdown mein default value show karo.
    final safeValue = options.contains(value) ? value : _defaultValue(keyName);

    return AppDropdown(
      title: title,
      icon: icon,
      selectedText: safeValue,
      selected: safeValue != _defaultValue(keyName),
      expanded: isExpanded,
      onTap: () {
        setState(() {
          _expanded[keyName] = !isExpanded;
        });
      },
      child: DropdownOptions(
        items: options,
        selectedValue: safeValue,
        onSelected: (v) => _select(keyName, v),
      ),
    );
  }

  // ------------------------------------------------------------
  // FORMATTING
  // ------------------------------------------------------------

  String _money(double value) {
    final digits = value.round().toString();
    final formatted = StringBuffer();

    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        formatted.write(',');
      }

      formatted.write(digits[i]);
    }

    return '₹${formatted.toString()}';
  }

  String _tuitionLabel(double value) {
    if (value >= 10000000) return 'No limit';

    if (value >= 100000) {
      final lakh = value / 100000;

      return '₹${lakh.toStringAsFixed(lakh == lakh.roundToDouble() ? 0 : 1)} lakh';
    }

    return _money(value);
  }

  // ------------------------------------------------------------
  // MAIN UI
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: const Text(
          'College Fee Calculator',
        ),
        actions: [
          TextButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: const Text('Reset'),
            style: TextButton.styleFrom(foregroundColor: AppTheme.primaryLight),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: _filtersLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              )
            : RefreshIndicator(
                color: AppTheme.primary,
                onRefresh: _loadFilters,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  children: [
                    _hero(),
                    const SizedBox(height: 18),

                    if (_filterError != null) ...[
                      _filterErrorWidget(),
                      const SizedBox(height: 12),
                    ],

                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Refine your search',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.text,
                            ),
                          ),
                        ),
                        if (_activeFilters > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.goldLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '$_activeFilters selected',
                              style: const TextStyle(
                                color: AppTheme.primaryDark,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // COLLEGE PREFERENCES
                    SectionCard(
                      title: 'College preferences',
                      subtitle: 'Choose your preferred location and college',
                      icon: Icons.location_city_rounded,
                      child: Column(
                        children: [
                          _dropdown(
                            keyName: 'state',
                            title: 'State',
                            icon: Icons.map_outlined,
                            value: _selected['state']!,
                            options: _stateOptions,
                          ),
                          const SizedBox(height: 10),
                          _dropdown(
                            keyName: 'city',
                            title: 'City',
                            icon: Icons.location_on_outlined,
                            value: _selected['city']!,
                            options: _cityOptions,
                          ),
                          const SizedBox(height: 10),
                          _dropdown(
                            keyName: 'college',
                            title: 'College Name',
                            icon: Icons.school_outlined,
                            value: _selected['college']!,
                            options: _collegeOptions,
                          ),
                          const SizedBox(height: 10),
                          _dropdown(
                            keyName: 'college_type',
                            title: 'College Type',
                            icon: Icons.apartment_rounded,
                            value: _selected['college_type']!,
                            options: _typeOptions,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // COURSE & ADMISSION
                    SectionCard(
                      title: 'Course & admission',
                      subtitle: 'Select course, speciality and seat details',
                      icon: Icons.menu_book_rounded,
                      child: Column(
                        children: [
                          _dropdown(
                            keyName: 'quota',
                            title: 'Quota',
                            icon: Icons.verified_user_outlined,
                            value: _selected['quota']!,
                            options: _quotaOptions,
                          ),
                          const SizedBox(height: 10),
                          _dropdown(
                            keyName: 'category',
                            title: 'Category',
                            icon: Icons.category_outlined,
                            value: _selected['category']!,
                            options: _categoryOptions,
                          ),
                          const SizedBox(height: 10),
                          _dropdown(
                            keyName: 'seat_type',
                            title: 'Seat Type',
                            icon: Icons.event_seat_outlined,
                            value: _selected['seat_type']!,
                            options: _seatTypeOptions,
                          ),
                          const SizedBox(height: 10),
                          _dropdown(
                            keyName: 'course_type',
                            title: 'Course',
                            icon: Icons.school_outlined,
                            value: _selected['course_type']!,
                            options: _courseOptions,
                          ),
                          const SizedBox(height: 10),
                          _dropdown(
                            keyName: 'branch',
                            title: 'Speciality',
                            icon: Icons.medical_services_outlined,
                            value: _selected['branch']!,
                            options: _branchOptions,
                          ),
                          const SizedBox(height: 10),
                          _dropdown(
                            keyName: 'academic_year',
                            title: 'Academic Year',
                            icon: Icons.calendar_month_outlined,
                            value: _selected['academic_year']!,
                            options: _yearOptions,
                          ),

                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // BUDGET & SCHOLARSHIP
                    SectionCard(
                      title: 'Budget & scholarship',
                      subtitle: 'Set your preferred fee range',
                      icon: Icons.account_balance_wallet_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Estimated scholarship',
                            style: TextStyle(
                              color: AppTheme.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Choose the discount you want to consider.',
                            style: TextStyle(
                              color: AppTheme.muted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [0, 10, 20, 30, 40, 50].map((value) {
                              final selected = _scholarship == value;

                              return ChoiceChip(
                                label: Text(
                                  value == 0 ? 'No Discount' : '$value% off',
                                ),
                                selected: selected,
                                showCheckmark: false,
                                onSelected: (_) {
                                  setState(() => _scholarship = value);
                                },
                                selectedColor: AppTheme.primary,
                                backgroundColor: AppTheme.background,
                                side: BorderSide(
                                  color: selected
                                      ? AppTheme.primary
                                      : AppTheme.border,
                                ),
                                labelStyle: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : AppTheme.text,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 18),

                          GlobalSlider(
                            label: 'Maximum annual tuition fee',
                            value: _maxTuition,
                            min: 0,
                            max: 10000000,
                            divisions: 100,
                            valueLabel: _tuitionLabel(_maxTuition),
                            onChanged: (value) {
                              setState(() => _maxTuition = value);
                            },
                          ),

                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '₹0',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.muted,
                                ),
                              ),
                              Text(
                                '₹50 lakh',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.muted,
                                ),
                              ),
                              Text(
                                '₹1 Cr+',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.muted,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.goldLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  color: AppTheme.primaryDark,
                                  size: 18,
                                ),
                                SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    'Fees are indicative. Confirm the latest '
                                    'fee structure and scholarship eligibility '
                                    'with the college.',
                                    style: TextStyle(
                                      color: AppTheme.primaryDark,
                                      fontSize: 12,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // SEARCH BUTTON
                    AppPrimaryButton(
                      label: _openingResults
                          ? 'Opening Results...'
                          : 'Search Colleges',
                      icon: Icons.search_rounded,
                      isLoading: _openingResults,
                      onPressed: _openingResults || _filtersLoading
                          ? null
                          : _openResults,
                    ),

                    const SizedBox(height: 10),

                    const Center(
                      child: Text(
                        'Compare available colleges and fee details',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.muted, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  // ------------------------------------------------------------
  // HERO SECTION
  // ------------------------------------------------------------

  Widget _hero() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryDark, AppTheme.primary, Color(0xFF168574)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: .15),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.school_rounded, color: AppTheme.gold, size: 18),
              SizedBox(width: 7),
              Text(
                'PG MEDICAL ADMISSIONS',
                style: TextStyle(
                  color: AppTheme.gold,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .8,
                ),
              ),
            ],
          ),
          SizedBox(height: 13),
          Text(
            'Find your Dream\nPG medical college',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              height: 1.15,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 9),
          Text(
            'Compare fee information and explore colleges '
            'that match your preferences.',
            style: TextStyle(color: Colors.white70, height: 1.45, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // FILTER ERROR
  // ------------------------------------------------------------

  Widget _filterErrorWidget() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.red.withValues(alpha: .15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filters could not be loaded',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _filterError ?? 'Please try again.',
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                TextButton.icon(
                  onPressed: _filtersLoading ? null : _loadFilters,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
