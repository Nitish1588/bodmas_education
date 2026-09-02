import 'package:flutter/material.dart';

class NotificationFilterBar extends StatelessWidget {
  final String? stateName;
  final String? courseName;
  final String? noticeTypeName;
  final String? roundName;

  final VoidCallback onFilterTap;
  final VoidCallback onClear;

  const NotificationFilterBar({
    super.key,
    this.stateName,
    this.courseName,
    this.noticeTypeName,
    this.roundName,
    required this.onFilterTap,
    required this.onClear,
  });

  bool get hasFilters {
    return stateName != null ||
        courseName != null ||
        noticeTypeName != null ||
        roundName != null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAF9),
        //border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onFilterTap,
              borderRadius: BorderRadius.circular(10),
              child: hasFilters ? _selectedFilters() : _filterButton(),
            ),
          ),

          if (hasFilters) ...[const SizedBox(width: 8), _clearButton()],
        ],
      ),
    );
  }

  Widget _filterButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF8F5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.tune_rounded, size: 18, color: Color(0xFF2D8C7C)),
          SizedBox(width: 7),
          Text(
            'Filter Notifications',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2D8C7C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _selectedFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          const Icon(
            Icons.filter_alt_outlined,
            size: 17,
            color: Color(0xFF64748B),
          ),

          const SizedBox(width: 6),

          if (stateName != null) _chip('State', stateName!),
          if (courseName != null) _chip('Course', courseName!),
          if (noticeTypeName != null) _chip('Type', noticeTypeName!),
          if (roundName != null) _chip('Round', roundName!),
        ],
      ),
    );
  }

  Widget _chip(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        '$label: $value',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Color(0xFF334155),
        ),
      ),
    );
  }

  Widget _clearButton() {
    return InkWell(
      onTap: onClear,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.clear_rounded, size: 14, color: Color(0xFFDC2626)),
            SizedBox(width: 3),
            Text(
              'Clear',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Color(0xFFDC2626),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
