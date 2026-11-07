import 'package:bodmas_education/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/profile_service.dart';
import '../../widgets/app_dropdown.dart';
import '../models/india_states.dart';

class CompleteProfileSheet extends StatefulWidget {
  final String token;

  const CompleteProfileSheet({super.key, required this.token});

  static Future<bool?> show({
    required BuildContext context,
    required String token,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) {
        return CompleteProfileSheet(token: token);
      },
    );
  }

  @override
  State<CompleteProfileSheet> createState() => _CompleteProfileSheetState();
}

class _CompleteProfileSheetState extends State<CompleteProfileSheet> {
  final ProfileService _profileService = ProfileService();

  // ============================================================
  // COLORS
  // ============================================================

  static const Color primary = Color(0xFF0B6E5D);
  static const Color primaryLight = Color(0xFFEAF5F2);
  static const Color background = Color(0xFFF8FAF9);
  static const Color textDark = Color(0xFF29332E);
  static const Color textMedium = Color(0xFF68736D);
  static const Color textLight = Color(0xFF98A19C);
  static const Color border = Color(0xFFE2E9E5);

  // ============================================================
  // STEP
  // ============================================================

  int currentStep = 0;

  // ============================================================
  // STEP 1
  // ============================================================

  int? selectedStateId;
  String? selectedStateName;

  String? selectedCategory;
  final TextEditingController fatherNameController =
  TextEditingController();

  final TextEditingController fatherOccupationController =
  TextEditingController();

  bool isStateExpanded = false;
  bool isCategoryExpanded = false;

  String? otherCategory;

  // ============================================================
  // STEP 2
  // ============================================================

  String? selectedGender;

  final List<int> selectedNotificationStateIds = [];

  bool isNotificationStateExpanded = false;

  bool termsAccepted = false;

  bool isLoading = false;

  // ============================================================
  // CATEGORY
  // ============================================================

  final List<String> categories = const [
    'General',
    'OBC',
    'SC',
    'ST',
    'EWS',
    'Other',
  ];

  // ============================================================
  // GENDER
  // ============================================================

  final List<String> genders = const ['Male', 'Female', 'Other'];

  // ============================================================
  // SCROLLBAR THEME
  // ============================================================

  ScrollbarThemeData _scrollbarTheme({double minThumbLength = 35}) {
    return ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(primary.withValues(alpha: .55)),
      trackColor: WidgetStateProperty.all(primary.withValues(alpha: .06)),
      trackBorderColor: WidgetStateProperty.all(Colors.transparent),
      thickness: WidgetStateProperty.all(4),
      radius: const Radius.circular(20),
      minThumbLength: minThumbLength,
      crossAxisMargin: 2,
      mainAxisMargin: 3,
    );
  }

  // ============================================================
  // STEP 1 API
  // ============================================================

  Future<void> saveStep1() async {
    if (selectedStateId == null) {
      _showMessage('Please select your state.');
      return;
    }

    if (selectedCategory == null) {
      _showMessage('Please select your category.');
      return;
    }

    final category = selectedCategory == 'Other'
        ? otherCategory?.trim()
        : selectedCategory;

    if (selectedCategory == 'Other' && (category == null || category.isEmpty)) {
      _showMessage('Please enter your category.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final success = await _profileService.saveStep1(
        token: widget.token,
        stateId: selectedStateId!,
        category: category!,
        fatherName: fatherNameController.text.trim(),
        fatherOccupation: fatherOccupationController.text.trim(),
      );

      if (!mounted) return;

      if (success) {
        setState(() {
          currentStep = 1;
          isStateExpanded = false;
          isCategoryExpanded = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // STEP 2 API
  // ============================================================

  Future<void> saveStep2() async {
    if (selectedGender == null) {
      _showMessage('Please select your gender.');
      return;
    }

    if (selectedNotificationStateIds.isEmpty) {
      _showMessage('Please select at least one notification state.');
      return;
    }

    if (!termsAccepted) {
      _showMessage('Please accept Terms & Conditions.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final success = await _profileService.saveStep2(
        token: widget.token,
        gender: selectedGender!.toLowerCase(),
        notificationStateIds: selectedNotificationStateIds,
      );

      if (!mounted) return;

      if (success) {
        Navigator.pop(context, true);

        AppSnackBar.show(
          context,
          message: 'Profile completed successfully.',
          type: SnackBarType.success,
        );
      }
    } catch (e) {
      if (!mounted) return;

      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
  @override
  void dispose() {
    fatherNameController.dispose();
    fatherOccupationController.dispose();
    super.dispose();
  }
  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // STATE SELECTOR
  // ============================================================

  Future<void> selectState() async {
    final result = await showModalBottomSheet<IndianState>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return _StateSelectionSheet(
          states: IndianStates.all,
          selectedId: selectedStateId,
        );
      },
    );

    if (result != null) {
      setState(() {
        selectedStateId = result.id;
        selectedStateName = result.name;
      });
    }
  }

  // ============================================================
  // NOTIFICATION STATE SELECTOR
  // ============================================================

  Future<void> selectNotificationStates() async {
    final result = await showModalBottomSheet<List<int>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return _MultiStateSelectionSheet(
          states: IndianStates.all,
          selectedIds: selectedNotificationStateIds,
        );
      },
    );

    if (result != null) {
      setState(() {
        selectedNotificationStateIds
          ..clear()
          ..addAll(result);
      });
    }
  }

  // ============================================================
  // TERMS
  // ============================================================

  Future<void> showTerms() async {
    final Uri url = Uri.parse('https://bodmaseducation.com/terms-conditions');

    try {
      final bool launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        _showMessage('Unable to open Terms & Conditions.');
      }
    } catch (e) {
      if (mounted) {
        _showMessage('Unable to open Terms & Conditions.');
      }
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: Container(
        height: MediaQuery.of(context).size.height * .92,
        decoration: const BoxDecoration(
          color: background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            _dragHandle(),
            _header(),
            _progress(),

            // ====================================================
            // MAIN SCROLLBAR
            // ====================================================
            Expanded(
              child: ScrollbarTheme(
                data: _scrollbarTheme(minThumbLength: 45),
                child: Scrollbar(
                  thumbVisibility: true,
                  trackVisibility: false,
                  interactive: true,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    child: currentStep == 0 ? _firstStep() : _secondStep(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // DRAG HANDLE
  // ============================================================

  Widget _dragHandle() {
    return Padding(
      padding: const EdgeInsets.only(top: 9, bottom: 2),
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: const Color(0xFFD3DAD6),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 10, 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: primaryLight,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: primary,
              size: 21,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentStep == 0
                      ? 'Complete Your Profile'
                      : 'Your Preferences',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  currentStep == 0
                      ? 'Tell us a little about yourself'
                      : 'Personalize your notifications',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: textLight,
                  ),
                ),
              ],
            ),
          ),

          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F4F2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 19,
                  color: textMedium,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PROGRESS
  // ============================================================

  Widget _progress() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 2, 18, 14),
      child: Row(
        children: [
          _stepItem(
            number: '1',
            title: 'Basic Details',
            active: currentStep == 0,
            completed: currentStep == 1,
          ),

          Expanded(
            child: Container(
              height: 3,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: currentStep == 1 ? primary : const Color(0xFFDDE5E0),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          _stepItem(
            number: '2',
            title: 'Preferences',
            active: currentStep == 1,
            completed: false,
          ),
        ],
      ),
    );
  }
  Widget _buildTextField({
    required String title,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF26332D),
          ),
        ),
        const SizedBox(height: 7),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAF9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFE3E9E5),
            ),
          ),
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(
                icon,
                color: const Color(0xFF0B6E5D),
                size: 19,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 13,
                horizontal: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }
  Widget _stepItem({
    required String number,
    required String title,
    required bool active,
    required bool completed,
  }) {
    final color = active || completed ? primary : Colors.grey.shade400;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 27,
          height: 27,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active || completed ? primary : Colors.transparent,
            border: Border.all(color: color, width: 1.5),
          ),
          child: Center(
            child: completed
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 15)
                : Text(
                    number,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : color,
                    ),
                  ),
          ),
        ),

        const SizedBox(width: 6),

        Text(
          title,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? textDark : Colors.grey.shade500,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // STEP 1
  // ============================================================

  Widget _firstStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _introCard(
          icon: Icons.person_add_alt_1_rounded,
          title: 'Let’s get to know you',
          description:
              'Choose your state and category to get more relevant education updates.',
        ),

        const SizedBox(height: 18),

        _sectionTitle('Basic Information', Icons.info_outline_rounded),

        const SizedBox(height: 8),

        // ======================================================
        // STATE DROPDOWN
        // ======================================================
        AppDropdown(
          title: 'Your State',
          icon: Icons.location_on_rounded,
          selectedText: selectedStateName ?? 'Select State',
          selected: selectedStateId != null,
          expanded: isStateExpanded,
          onTap: () {
            setState(() {
              isStateExpanded = !isStateExpanded;

              if (isStateExpanded) {
                isCategoryExpanded = false;
              }
            });
          },
          child: _stateList(),
        ),

        const SizedBox(height: 8),

        // ======================================================
        // CATEGORY DROPDOWN
        // ======================================================
        AppDropdown(
          title: 'Category',
          icon: Icons.category_rounded,
          selectedText: selectedCategory ?? 'Select Category',
          selected: selectedCategory != null,
          expanded: isCategoryExpanded,
          onTap: () {
            setState(() {
              isCategoryExpanded = !isCategoryExpanded;

              if (isCategoryExpanded) {
                isStateExpanded = false;
              }
            });
          },
          child: _categoryList(),
        ),
        const SizedBox(height: 12),

        _buildTextField(
          title: 'Father Name',
          hint: 'Enter father name',
          icon: Icons.person_outline_rounded,
          controller: fatherNameController,
        ),

        const SizedBox(height: 12),

        _buildTextField(
          title: 'Father Occupation',
          hint: 'Enter father occupation',
          icon: Icons.work_outline_rounded,
          controller: fatherOccupationController,
        ),
        const SizedBox(height: 22),

        _nextButton()


      ],
    );
  }

  // ============================================================
  // STATE LIST
  // ============================================================

  Widget _stateList() {
    return _optionList(
      itemCount: IndianStates.all.length,
      itemBuilder: (context, index) {
        final state = IndianStates.all[index];

        return _radioTile(
          title: state.name,
          selected: selectedStateId == state.id,
          onTap: () {
            setState(() {
              selectedStateId = state.id;
              selectedStateName = state.name;
              isStateExpanded = false;
            });
          },
        );
      },
    );
  }

  // ============================================================
  // CATEGORY LIST
  // ============================================================

  Widget _categoryList() {
    return _optionList(
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];

        final selected = selectedCategory == category;

        return Column(
          children: [
            _radioTile(
              title: category,
              selected: selected,
              onTap: () {
                setState(() {
                  selectedCategory = category;

                  if (category != 'Other') {
                    otherCategory = null;
                  }
                });
              },
            ),

            if (selected && category == 'Other')
              Padding(
                padding: const EdgeInsets.fromLTRB(38, 0, 10, 10),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      otherCategory = value;
                    });
                  },
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: textDark,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter your category',
                    hintStyle: const TextStyle(fontSize: 11, color: textLight),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: primary, width: 1.3),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // ============================================================
  // STEP 2
  // ============================================================

  Widget _secondStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _introCard(
          icon: Icons.notifications_active_outlined,
          title: 'Personalize your experience',
          description:
              'Choose your preferences so we can send you useful updates and notifications.',
        ),

        const SizedBox(height: 18),

        _sectionTitle('About You', Icons.person_outline_rounded),

        const SizedBox(height: 8),

        _genderSelector(),

        const SizedBox(height: 18),

        _sectionTitle(
          'Notification Preferences',
          Icons.notifications_none_rounded,
        ),

        const SizedBox(height: 8),

        // ======================================================
        // NOTIFICATION STATES DROPDOWN
        // ======================================================
        AppDropdown(
          title: 'Notification States',
          icon: Icons.notifications_rounded,
          selectedText: selectedNotificationStateIds.isEmpty
              ? 'Select States'
              : '${selectedNotificationStateIds.length} states selected',
          selected: selectedNotificationStateIds.isNotEmpty,
          expanded: isNotificationStateExpanded,
          onTap: () {
            setState(() {
              isNotificationStateExpanded = !isNotificationStateExpanded;
            });
          },
          child: _notificationStateList(),
        ),

        const SizedBox(height: 18),

        _terms(),

        const SizedBox(height: 22),

        _saveButton(),

        const SizedBox(height: 8),

        Center(
          child: TextButton.icon(
            onPressed: isLoading
                ? null
                : () {
                    setState(() {
                      currentStep = 0;
                      isNotificationStateExpanded = false;
                    });
                  },
            icon: const Icon(Icons.arrow_back_rounded, size: 17),
            label: const Text('Back'),
            style: TextButton.styleFrom(foregroundColor: primary),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // NOTIFICATION STATE LIST
  // ============================================================

  Widget _notificationStateList() {
    final allStateIds = IndianStates.all.map((state) => state.id).toList();

    final allSelected =
        selectedNotificationStateIds.length == allStateIds.length &&
        allStateIds.isNotEmpty;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 7),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${selectedNotificationStateIds.length} selected',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: textMedium,
                  ),
                ),
              ),

              GestureDetector(
                onTap: () {
                  setState(() {
                    if (allSelected) {
                      selectedNotificationStateIds.clear();
                    } else {
                      selectedNotificationStateIds
                        ..clear()
                        ..addAll(allStateIds);
                    }
                  });
                },
                child: Text(
                  allSelected ? 'Clear All' : 'Select All',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: primary,
                  ),
                ),
              ),
            ],
          ),
        ),

        Container(
          constraints: const BoxConstraints(maxHeight: 220),
          decoration: BoxDecoration(
            color: const Color(0xFFFBFCFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE6ECE8)),
          ),

          // ====================================================
          // NOTIFICATION LIST SCROLLBAR
          // ====================================================
          child: ScrollbarTheme(
            data: _scrollbarTheme(minThumbLength: 30),
            child: Scrollbar(
              thumbVisibility: true,
              trackVisibility: false,
              interactive: true,
              child: ListView.separated(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 2),
                itemCount: IndianStates.all.length,
                separatorBuilder: (_, __) {
                  return const Divider(
                    height: 1,
                    indent: 43,
                    endIndent: 8,
                    color: Color(0xFFEDF1EE),
                  );
                },
                itemBuilder: (context, index) {
                  final state = IndianStates.all[index];

                  final selected = selectedNotificationStateIds.contains(
                    state.id,
                  );

                  return _checkboxTile(
                    title: state.name,
                    selected: selected,
                    onTap: () {
                      setState(() {
                        if (selected) {
                          selectedNotificationStateIds.remove(state.id);
                        } else {
                          selectedNotificationStateIds.add(state.id);
                        }
                      });
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // GENDER
  // ============================================================

  Widget _genderSelector() {
    return Row(
      children: genders.map((gender) {
        final selected = selectedGender == gender;

        return Expanded(
          child: GestureDetector(
            onTap: isLoading
                ? null
                : () {
                    setState(() {
                      selectedGender = gender;
                    });
                  },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: EdgeInsets.only(right: gender != genders.last ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: selected ? primaryLight : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? primary : border,
                  width: selected ? 1.4 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    gender == 'Male'
                        ? Icons.male_rounded
                        : gender == 'Female'
                        ? Icons.female_rounded
                        : Icons.transgender_rounded,
                    size: 21,
                    color: selected ? primary : Colors.grey.shade500,
                  ),

                  const SizedBox(height: 4),

                  Text(
                    gender,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? primary : textMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ============================================================
  // RADIO TILE
  // ============================================================

  Widget _radioTile({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 19,
                height: 19,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? primary : Colors.transparent,
                  border: Border.all(
                    color: selected ? primary : const Color(0xFFC9D1CC),
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: Colors.white,
                      )
                    : null,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected ? primary : const Color(0xFF58615B),
                  ),
                ),
              ),

              if (selected)
                const Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: primary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CHECKBOX TILE
  // ============================================================

  Widget _checkboxTile({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 19,
                height: 19,
                decoration: BoxDecoration(
                  color: selected ? primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: selected ? primary : const Color(0xFFC9D1CC),
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: Colors.white,
                      )
                    : null,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected ? primary : const Color(0xFF58615B),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // OPTION LIST WITH SCROLLBAR
  // ============================================================

  Widget _optionList({
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
  }) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 190),
      decoration: BoxDecoration(
        color: const Color(0xFFFBFCFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE6ECE8)),
      ),

      // ========================================================
      // DROPDOWN SCROLLBAR
      // ========================================================
      child: ScrollbarTheme(
        data: _scrollbarTheme(minThumbLength: 30),
        child: Scrollbar(
          thumbVisibility: true,
          trackVisibility: false,
          interactive: true,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 2),
            itemCount: itemCount,
            separatorBuilder: (_, __) {
              return const Divider(
                height: 1,
                indent: 43,
                endIndent: 8,
                color: Color(0xFFEDF1EE),
              );
            },
            itemBuilder: itemBuilder,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // INTRO CARD
  // ============================================================

  Widget _introCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: primaryLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: primary.withValues(alpha: .10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: primary, size: 20),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.45,
                    color: textMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: primary),

        const SizedBox(width: 6),

        Text(
          title,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: textDark,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // TERMS
  // ============================================================

  Widget _terms() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: termsAccepted ? primary.withValues(alpha: .25) : border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: Checkbox(
              value: termsAccepted,
              activeColor: primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              onChanged: isLoading
                  ? null
                  : (value) {
                      setState(() {
                        termsAccepted = value ?? false;
                      });
                    },
            ),
          ),

          const SizedBox(width: 7),

          Expanded(
            child: Wrap(
              children: [
                const Text(
                  'I agree to the ',
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.5,
                    color: textMedium,
                  ),
                ),

                GestureDetector(
                  onTap: showTerms,
                  child: const Text(
                    'Terms & Conditions',
                    style: TextStyle(
                      fontSize: 10.5,
                      height: 1.5,
                      fontWeight: FontWeight.w800,
                      color: primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),

                const Text(
                  ' and confirm that the information provided is correct.',
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.5,
                    color: textMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // NEXT BUTTON
  // ============================================================

  Widget _nextButton() {
    final enabled = selectedStateId != null && selectedCategory != null;

    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed: isLoading || !enabled ? null : saveStep1,
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          disabledBackgroundColor: const Color(0xFFDDE5E0),
          foregroundColor: Colors.white,
          disabledForegroundColor: textLight,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Save & Next',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_forward_rounded, size: 16),
                ],
              ),
      ),
    );
  }

  // ============================================================
  // SAVE BUTTON
  // ============================================================

  Widget _saveButton() {
    final enabled =
        selectedGender != null &&
        selectedNotificationStateIds.isNotEmpty &&
        termsAccepted;

    return SizedBox(
      width: double.infinity,
      height: 47,
      child: ElevatedButton(
        onPressed: isLoading || !enabled ? null : saveStep2,
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          disabledBackgroundColor: const Color(0xFFDDE5E0),
          foregroundColor: Colors.white,
          disabledForegroundColor: textLight,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline_rounded, size: 18),
                  SizedBox(width: 7),
                  Text(
                    'Save Your Profile',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ============================================================
// STATE SELECTION SHEET
// ============================================================

class _StateSelectionSheet extends StatefulWidget {
  final List<IndianState> states;
  final int? selectedId;

  const _StateSelectionSheet({required this.states, required this.selectedId});

  @override
  State<_StateSelectionSheet> createState() => _StateSelectionSheetState();
}

class _StateSelectionSheetState extends State<_StateSelectionSheet> {
  String search = '';

  static const Color primary = Color(0xFF0B6E5D);

  static const Color primaryLight = Color(0xFFEAF5F2);

  static const Color textDark = Color(0xFF29332E);

  ScrollbarThemeData get scrollbarTheme {
    return ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(primary.withValues(alpha: .55)),
      trackColor: WidgetStateProperty.all(primary.withValues(alpha: .06)),
      trackBorderColor: WidgetStateProperty.all(Colors.transparent),
      thickness: WidgetStateProperty.all(4),
      radius: const Radius.circular(20),
      minThumbLength: 35,
      crossAxisMargin: 2,
      mainAxisMargin: 3,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.states
        .where(
          (state) => state.name.toLowerCase().contains(search.toLowerCase()),
        )
        .toList();

    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * .75,
        decoration: const BoxDecoration(
          color: Color(0xFFF8FAF9),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 5),
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD3DAD6),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.location_on_rounded,
                      color: primary,
                      size: 20,
                    ),
                  ),

                  const SizedBox(width: 10),

                  const Expanded(
                    child: Text(
                      'Select State',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    search = value;
                  });
                },
                style: const TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Search state...',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF98A19C),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: primary,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E9E5)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E9E5)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: primary),
                  ),
                ),
              ),
            ),

            // ==================================================
            // STATE LIST SCROLLBAR
            // ==================================================
            Expanded(
              child: ScrollbarTheme(
                data: scrollbarTheme,
                child: Scrollbar(
                  thumbVisibility: true,
                  trackVisibility: false,
                  interactive: true,
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) {
                      return const Divider(
                        height: 1,
                        indent: 55,
                        endIndent: 16,
                        color: Color(0xFFE9EEEB),
                      );
                    },
                    itemBuilder: (context, index) {
                      final state = filtered[index];

                      final selected = state.id == widget.selectedId;

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context, state);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 9,
                            ),
                            child: Row(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: selected
                                        ? primary
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: selected
                                          ? primary
                                          : const Color(0xFFC9D1CC),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: selected
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 12,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Text(
                                    state.name,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected
                                          ? primary
                                          : const Color(0xFF58615B),
                                    ),
                                  ),
                                ),

                                if (selected)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 17,
                                    color: primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// MULTI STATE SELECTION SHEET
// ============================================================

class _MultiStateSelectionSheet extends StatefulWidget {
  final List<IndianState> states;
  final List<int> selectedIds;

  const _MultiStateSelectionSheet({
    required this.states,
    required this.selectedIds,
  });

  @override
  State<_MultiStateSelectionSheet> createState() =>
      _MultiStateSelectionSheetState();
}

class _MultiStateSelectionSheetState extends State<_MultiStateSelectionSheet> {
  late List<int> selectedIds;

  String search = '';

  static const Color primary = Color(0xFF0B6E5D);

  static const Color primaryLight = Color(0xFFEAF5F2);

  static const Color textDark = Color(0xFF29332E);

  ScrollbarThemeData get scrollbarTheme {
    return ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(primary.withValues(alpha: .55)),
      trackColor: WidgetStateProperty.all(primary.withValues(alpha: .06)),
      trackBorderColor: WidgetStateProperty.all(Colors.transparent),
      thickness: WidgetStateProperty.all(4),
      radius: const Radius.circular(20),
      minThumbLength: 35,
      crossAxisMargin: 2,
      mainAxisMargin: 3,
    );
  }

  @override
  void initState() {
    super.initState();

    selectedIds = [...widget.selectedIds];
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.states
        .where(
          (state) => state.name.toLowerCase().contains(search.toLowerCase()),
        )
        .toList();

    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * .80,
        decoration: const BoxDecoration(
          color: Color(0xFFF8FAF9),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 5),
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD3DAD6),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.notifications_rounded,
                      color: primary,
                      size: 20,
                    ),
                  ),

                  const SizedBox(width: 10),

                  const Expanded(
                    child: Text(
                      'Notification States',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    search = value;
                  });
                },
                style: const TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Search state...',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF98A19C),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: primary,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E9E5)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E9E5)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: primary),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${selectedIds.length} selected',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF68736D),
                      ),
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      setState(() {
                        if (selectedIds.length == widget.states.length) {
                          selectedIds.clear();
                        } else {
                          selectedIds
                            ..clear()
                            ..addAll(
                              widget.states.map((state) => state.id).toList(),
                            );
                        }
                      });
                    },
                    child: Text(
                      selectedIds.length == widget.states.length
                          ? 'Clear All'
                          : 'Select All',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ==================================================
            // MULTI STATE LIST SCROLLBAR
            // ==================================================
            Expanded(
              child: ScrollbarTheme(
                data: scrollbarTheme,
                child: Scrollbar(
                  thumbVisibility: true,
                  trackVisibility: false,
                  interactive: true,
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) {
                      return const Divider(
                        height: 1,
                        indent: 55,
                        endIndent: 16,
                        color: Color(0xFFE9EEEB),
                      );
                    },
                    itemBuilder: (context, index) {
                      final state = filtered[index];

                      final selected = selectedIds.contains(state.id);

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              if (selected) {
                                selectedIds.remove(state.id);
                              } else {
                                selectedIds.add(state.id);
                              }
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? primary
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: selected
                                          ? primary
                                          : const Color(0xFFC9D1CC),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: selected
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 13,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Text(
                                    state.name,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected
                                          ? primary
                                          : const Color(0xFF58615B),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, selectedIds);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
