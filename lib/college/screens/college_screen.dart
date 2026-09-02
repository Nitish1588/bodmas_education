import 'package:flutter/material.dart';

import '../data/college_dummy_data.dart';
import '../models/college_model.dart';
import '../widgets/college_card.dart';
import '../widgets/college_skeleton.dart';
import 'college_detail_screen.dart';

class CollegeScreen extends StatefulWidget {
  const CollegeScreen({super.key});

  @override
  State<CollegeScreen> createState() => _CollegeScreenState();
}

class _CollegeScreenState extends State<CollegeScreen> {
  bool isLoading = true;

  String searchQuery = '';

  List<CollegeModel> get filteredColleges {
    if (searchQuery.trim().isEmpty) {
      return CollegeDummyData.colleges;
    }

    final query = searchQuery.toLowerCase();

    return CollegeDummyData.colleges.where((college) {
      return college.name.toLowerCase().contains(query) ||
          college.location.toLowerCase().contains(query) ||
          college.state.toLowerCase().contains(query) ||
          college.type.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    });
  }

  void openCollege(CollegeModel college) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CollegeDetailScreen(college: college)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: const Text("Colleges"),
        // actions: [
        //   Container(
        //     margin: const EdgeInsets.only(right: 16),
        //     decoration: BoxDecoration(
        //       color: Colors.white,
        //       borderRadius: BorderRadius.circular(12),
        //       border: Border.all(color: const Color(0xFFE6EBE7)),
        //     ),
        //     child: IconButton(
        //       onPressed: () {},
        //       icon: const Icon(Icons.tune_rounded, color: Color(0xFF4CAF50)),
        //     ),
        //   ),
        // ],
      ),

      body: isLoading
          ? const CollegeSkeleton()
          : Column(
              children: [
                // Search
                // Padding(
                //   padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                //   child: Container(
                //     height: 52,
                //     decoration: BoxDecoration(
                //       color: Colors.white,
                //       borderRadius: BorderRadius.circular(16),
                //       border: Border.all(color: const Color(0xFFE4EAE6)),
                //     ),
                //     child: TextField(
                //       onChanged: (value) {
                //         setState(() {
                //           searchQuery = value;
                //         });
                //       },
                //       decoration: const InputDecoration(
                //         border: InputBorder.none,
                //         prefixIcon: Icon(
                //           Icons.search_rounded,
                //           color: Color(0xFF69736D),
                //         ),
                //         hintText: 'Search college, city or state',
                //         hintStyle: TextStyle(
                //           fontSize: 13,
                //           color: Color(0xFF9AA19D),
                //         ),
                //         contentPadding: EdgeInsets.symmetric(vertical: 16),
                //       ),
                //     ),
                //   ),
                // ),
                //
                // // Result count
                // Padding(
                //   padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                //   child: Row(
                //     children: [
                //       Text(
                //         '${filteredColleges.length} Colleges Found',
                //         style: const TextStyle(
                //           fontSize: 13,
                //           fontWeight: FontWeight.w700,
                //           color: Color(0xFF59615C),
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                Expanded(
                  child: filteredColleges.isEmpty
                      ? const Center(
                          child: Text(
                            'No colleges found',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6D756F),
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                          physics: const BouncingScrollPhysics(),
                          itemCount: filteredColleges.length,
                          itemBuilder: (context, index) {
                            final college = filteredColleges[index];

                            return CollegeCard(
                              college: college,
                              onTap: () => openCollege(college),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
