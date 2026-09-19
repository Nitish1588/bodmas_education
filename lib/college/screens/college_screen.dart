import 'dart:async';

import 'package:flutter/material.dart';

import '../models/college_filter_model.dart';
import '../models/college_model.dart';
import '../services/college_api_service.dart';
import '../widgets/college_card.dart';
import '../widgets/college_filter_sheet.dart';
import '../widgets/college_skeleton.dart';
import 'college_detail_screen.dart';

class CollegeScreen extends StatefulWidget {
  const CollegeScreen({super.key});

  @override
  State<CollegeScreen> createState() => _CollegeScreenState();
}

class _CollegeScreenState extends State<CollegeScreen> {
  final CollegeApiService _api = CollegeApiService();

  final ScrollController _scrollController = ScrollController();

  final TextEditingController _searchController = TextEditingController();

  Timer? _searchDebounce;

  final List<CollegeModel> _colleges = [];

  // API filter data
  List<CollegeStateFilter> _states = [];
  List<CollegeCourseFilter> _courses = [];

  bool _isInitialLoading = true;
  bool _isRefreshing = false;
  bool _isLoadingMore = false;

  String? _errorMessage;

  int _currentPage = 1;
  bool _hasMorePages = false;

  // Selected filters
  int? _selectedStateId;
  int? _selectedCourseId;

  // All / Government / Private
  String _selectedType = 'All';

  String _search = '';

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);

    _loadColleges();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();

    super.dispose();
  }

  // ============================================================
  // LOAD COLLEGES
  // ============================================================

  Future<void> _loadColleges({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _isRefreshing = true;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isInitialLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await _api.getColleges(
        page: 1,
        search: _search,
        stateId: _selectedStateId,
        courseId: _selectedCourseId,

        // Government / Private API filter
        type: _selectedType == 'All' ? null : _selectedType,
      );

      if (!mounted) return;

      setState(() {
        _colleges
          ..clear()
          ..addAll(response.colleges);

        // Update filters received from API
        _states = response.states;
        _courses = response.courses;

        _currentPage = response.currentPage;
        _hasMorePages = response.hasMorePages;

        _isInitialLoading = false;
        _isRefreshing = false;
      });
    } on CollegeApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _isInitialLoading = false;
        _isRefreshing = false;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isInitialLoading = false;
        _isRefreshing = false;
        _errorMessage = 'Something went wrong.';
      });
    }
  }

  // ============================================================
  // LOAD MORE
  // ============================================================

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMorePages) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final response = await _api.getColleges(
        page: _currentPage + 1,
        search: _search,
        stateId: _selectedStateId,
        courseId: _selectedCourseId,

        // IMPORTANT:
        // Same type filter must go with pagination also.
        type: _selectedType == 'All' ? null : _selectedType,
      );

      if (!mounted) return;

      setState(() {
        _colleges.addAll(response.colleges);

        _currentPage = response.currentPage;
        _hasMorePages = response.hasMorePages;

        _isLoadingMore = false;
      });
    } on CollegeApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingMore = false;
      });

      _showSnackBar(e.message);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingMore = false;
      });

      _showSnackBar('Unable to load more colleges.');
    }
  }

  // ============================================================
  // SCROLL
  // ============================================================

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 400) {
      _loadMore();
    }
  }

  // ============================================================
  // SEARCH
  // ============================================================

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      setState(() {
        _search = value.trim();
      });

      _loadColleges();
    });
  }

  // ============================================================
  // OPEN FILTERS
  // ============================================================

  Future<void> _openFilters() async {
    final result = await showModalBottomSheet<CollegeFilterResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return CollegeFilterSheet(
          states: _states,
          courses: _courses,
          selectedStateId: _selectedStateId,
          selectedCourseId: _selectedCourseId,
          selectedType: _selectedType,
        );
      },
    );

    if (result == null) {
      return;
    }

    setState(() {
      _selectedStateId = result.stateId;
      _selectedCourseId = result.courseId;
      _selectedType = result.type;
    });

    await _loadColleges();
  }

  // ============================================================
  // CLEAR FILTERS
  // ============================================================

  void _clearFilters() {
    setState(() {
      _selectedStateId = null;
      _selectedCourseId = null;
      _selectedType = 'All';
    });

    _loadColleges();
  }

  // ============================================================
  // OPEN DETAILS
  // ============================================================

  void _openDetails(CollegeModel college) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          return CollegeDetailScreen(
            slug: college.slug,
            initialCollege: college,
          );
        },
      ),
    );
  }

  // ============================================================
  // SNACKBAR
  // ============================================================

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(title: const Text('Colleges'), actions: [_filterButton()]),
      body: _buildBody(),
    );
  }

  // ============================================================
  // FILTER BUTTON
  // ============================================================

  Widget _filterButton() {
    final hasFilter =
        _selectedStateId != null ||
        _selectedCourseId != null ||
        _selectedType != 'All';

    return Padding(
      padding: const EdgeInsets.only(right: 15),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _openFilters,
              borderRadius: BorderRadius.circular(9),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FAF9),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: const Color(0xFFE3E9E5),
                    width: 1,
                  ),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  size: 19,
                  color: Color(0xFF0B6E5D),
                ),
              ),
            ),
          ),

          if (hasFilter)
            Positioned(
              right: -1,
              top: -1,
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 1.2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

  }

  // ============================================================
  // BODY
  // ============================================================

  Widget _buildBody() {
    if (_isInitialLoading) {
      return Column(
        children: [
          _searchBar(),
          const Expanded(child: CollegeSkeleton()),
        ],
      );
    }

    if (_errorMessage != null && _colleges.isEmpty) {
      return _errorView();
    }

    return RefreshIndicator(
      color: const Color(0xFF0B6E5D),
      onRefresh: () {
        return _loadColleges(refresh: true);
      },
      child: Column(
        children: [
          _searchBar(),
          _resultHeader(),

          Expanded(
            child: _colleges.isEmpty
                ? _emptyView()
                : ListView.builder(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
                    itemCount: _colleges.length + (_isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _colleges.length) {
                        return const CollegeSkeleton(single: true);
                      }

                      final college = _colleges[index];

                      return CollegeCard(
                        college: college,
                        onTap: () {
                          _openDetails(college);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SEARCH BAR
  // ============================================================

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 5, 15, 10),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE3E9E5)),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            border: InputBorder.none,

            prefixIcon: const Icon(
              Icons.search_rounded,
              color: Color(0xFF69736D),
            ),

            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      _searchController.clear();

                      setState(() {
                        _search = '';
                      });

                      _loadColleges();
                    },
                    icon: const Icon(Icons.close_rounded, size: 19),
                  )
                : null,

            hintText: 'Search college, city or state',

            hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9AA19D)),

            contentPadding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // RESULT HEADER
  // ============================================================

  Widget _resultHeader() {
    final hasFilter =
        _selectedStateId != null ||
        _selectedCourseId != null ||
        _selectedType != 'All';

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
      child: Row(
        children: [
          Text(

            '${_colleges.length} Colleges',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFF59615C),
            ),
          ),

          const Spacer(),

          if (hasFilter)
            GestureDetector(
              onTap: _clearFilters,
              child: const Text(
                'Clear filters',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFD33939),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // EMPTY VIEW
  // ============================================================

  Widget _emptyView() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * .35),

        const Icon(
          Icons.account_balance_outlined,
          size: 58,
          color: Color(0xFFB8C0BA),
        ),

        const SizedBox(height: 14),

        const Center(
          child: Text(
            'No colleges found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF5D665F),
            ),
          ),
        ),

        const SizedBox(height: 6),

        const Center(
          child: Text(
            'Try another search or filter.',
            style: TextStyle(fontSize: 12, color: Color(0xFF8A928C)),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // ERROR VIEW
  // ============================================================

  Widget _errorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 60,
              color: Color(0xFFB8C0BA),
            ),

            const SizedBox(height: 15),

            const Text(
              'Unable to load colleges',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
            ),

            const SizedBox(height: 7),

            Text(
              _errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Color(0xFF777F79)),
            ),

            const SizedBox(height: 18),

            ElevatedButton.icon(
              onPressed: _loadColleges,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
