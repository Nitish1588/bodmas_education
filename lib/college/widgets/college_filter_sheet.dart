import 'package:flutter/material.dart';

import '../models/college_filter_model.dart';

class CollegeFilterSheet extends StatefulWidget {
  final List<CollegeFilterModel> states;
  final List<CollegeFilterModel> courses;

  final int? selectedStateId;
  final int? selectedCourseId;

  const CollegeFilterSheet({
    super.key,
    required this.states,
    required this.courses,
    this.selectedStateId,
    this.selectedCourseId,
  });

  @override
  State<CollegeFilterSheet> createState() => _CollegeFilterSheetState();
}

class _CollegeFilterSheetState extends State<CollegeFilterSheet> {
  int? stateId;
  int? courseId;

  @override
  void initState() {
    super.initState();

    stateId = widget.selectedStateId;
    courseId = widget.selectedCourseId;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Filter Colleges',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),

            const SizedBox(height: 15),

            const Text(
              'State',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<int>(
              value: stateId,
              isExpanded: true,
              decoration: _decoration('Select state'),
              items: widget.states.map((state) {
                return DropdownMenuItem<int>(
                  value: state.id,
                  child: Text(state.name, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  stateId = value;
                });
              },
            ),

            const SizedBox(height: 16),

            const Text(
              'Course',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<int>(
              value: courseId,
              isExpanded: true,
              decoration: _decoration('Select course'),
              items: widget.courses.map((course) {
                return DropdownMenuItem<int>(
                  value: course.id,
                  child: Text(
                    course.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  courseId = value;
                });
              },
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context, <String, dynamic>{
                        'stateId': null,
                        'courseId': null,
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text(
                      'Clear',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, <String, dynamic>{
                        'stateId': stateId,
                        'courseId': courseId,
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text(
                      'Apply Filters',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF7F9F7),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFFE5EBE7)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFFE5EBE7)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFF4CAF50)),
      ),
    );
  }
}
