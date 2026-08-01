import 'package:flutter/material.dart';
import '../model/course_model.dart';
import '../model/state_model.dart';

class FilterSection extends StatelessWidget {
  final List<CourseModel> courses;
  final List<StateModel> states;

  final int? selectedCourse;
  final int? selectedState;

  final Function(int?) onCourseChanged;
  final Function(int?) onStateChanged;

  final VoidCallback onSearch;

  const FilterSection({
    super.key,
    required this.courses,
    required this.states,
    required this.selectedCourse,
    required this.selectedState,
    required this.onCourseChanged,
    required this.onStateChanged,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF5BB7A8),
            Color(0xFF2D8C7C),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: dropdownCourse(),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: dropdownState(),
              ),
            ],
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFF8E8),
                foregroundColor: const Color(0xFF2D8C7C),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: onSearch,
              icon: const Icon(Icons.search),
              label: const Text(
                "Search Cutoff",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget dropdownCourse() {
    return dropdownContainer(
      child: DropdownButton<int>(
        value: selectedCourse,
        isExpanded: true,
        menuMaxHeight: 350,
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(10),
        style: const TextStyle(
          color: Color(0xFF374151),
        ),
        hint: const Text(
          "Course",
          style: TextStyle(
            color: Color(0xFF4B5563),
          ),
        ),
        iconEnabledColor: const Color(0xFF2D8C7C),
        underline: const SizedBox(),
        items: [
          const DropdownMenuItem<int>(
            value: null,
            child: Text(
              "All Courses",
              style: TextStyle(
                color: Colors.black87,
              ),
            ),
          ),
          ...courses.map((course) {
            return DropdownMenuItem<int>(
              value: course.id,
              child: Text(
                course.title,
                style: const TextStyle(
                  color: Colors.black87,
                ),
              ),
            );
          }),
        ],
        onChanged: onCourseChanged,
      ),
    );
  }

  Widget dropdownState() {
    return dropdownContainer(
      child: DropdownButton<int>(
        value: selectedState,
        isExpanded: true,
        menuMaxHeight: 350,
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(10),
        style: const TextStyle(
          color: Color(0xFF374151),
        ),
        hint: const Text(
          "State",
          style: TextStyle(
            color: Color(0xFF4B5563),
          ),
        ),
        iconEnabledColor: const Color(0xFF2D8C7C),
        underline: const SizedBox(),
        items: [
          const DropdownMenuItem<int>(
            value: null,
            child: Text(
              "All States",
              style: TextStyle(
                color: Colors.black87,
              ),
            ),
          ),
          ...states.map((state) {
            return DropdownMenuItem<int>(
              value: state.id,
              child: Text(
                state.name,
                style: const TextStyle(
                  color: Colors.black87,
                ),
              ),
            );
          }),
        ],
        onChanged: onStateChanged,
      ),
    );
  }

  Widget dropdownContainer({
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }
}