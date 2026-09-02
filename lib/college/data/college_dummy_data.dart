import '../models/college_model.dart';

class CollegeDummyData {
  static final List<CollegeModel> colleges = [
    CollegeModel(
      id: 1,
      name: 'Delhi University',
      shortName: 'DU',
      location: 'New Delhi',
      state: 'Delhi',
      type: 'Central University',
      established: '1922',
      rating: '4.7',
      students: '90,000+',
      logoColor: 'green',
      description:
          'One of India’s most prestigious central universities with a wide range of undergraduate and postgraduate programs.',
      about:
          'University of Delhi is a premier central university known for academic excellence, vibrant campus life and a strong network of affiliated colleges. It offers programs across Arts, Science, Commerce, Management and several other disciplines.',
      admission:
          'Admissions are primarily conducted through CUET followed by the university admission process. Students should check the official admission portal for current dates and eligibility.',
      courses: ['B.A.', 'B.Com', 'B.Sc', 'BBA', 'M.A.', 'M.Com', 'M.Sc'],
      facilities: [
        'Central Library',
        'Hostels',
        'Sports Complex',
        'Computer Labs',
        'Cafeteria',
        'Medical Centre',
      ],
      highlights: [
        'NAAC Accredited',
        'Central University',
        'Top Ranked University',
        'Multiple Affiliated Colleges',
      ],
    ),

    CollegeModel(
      id: 2,
      name: 'Jawaharlal Nehru University',
      shortName: 'JNU',
      location: 'New Delhi',
      state: 'Delhi',
      type: 'Central University',
      established: '1969',
      rating: '4.8',
      students: '8,000+',
      logoColor: 'orange',
      description:
          'A leading research-oriented university known for humanities, social sciences, languages and international studies.',
      about:
          'Jawaharlal Nehru University is one of India’s leading public universities. The university is widely recognised for research, interdisciplinary education and academic excellence.',
      admission:
          'Admission to various programs is based on national-level entrance examinations and university guidelines. Eligibility varies by program.',
      courses: ['B.A. Hons', 'M.A.', 'M.Sc', 'MCA', 'M.Tech', 'Ph.D.'],
      facilities: [
        'Research Centres',
        'Central Library',
        'Hostels',
        'Sports Facilities',
        'Wi-Fi Campus',
        'Health Centre',
      ],
      highlights: [
        'Research Focused',
        'Central University',
        'Large Campus',
        'National Reputation',
      ],
    ),

    // CollegeModel(
    //   id: 3,
    //   name: 'Banaras Hindu University',
    //   shortName: 'BHU',
    //   location: 'Varanasi',
    //   state: 'Uttar Pradesh',
    //   type: 'Central University',
    //   established: '1916',
    //   rating: '4.6',
    //   students: '30,000+',
    //   logoColor: 'blue',
    //   description:
    //       'A historic central university offering multidisciplinary education across science, arts, medicine and technology.',
    //   about:
    //       'Banaras Hindu University is a major residential university located in Varanasi. It provides education and research opportunities across numerous disciplines and is known for its historic campus.',
    //   admission:
    //       'Different programs follow different admission routes. Candidates should check the latest university notification for entrance requirements and application timelines.',
    //   courses: ['B.A.', 'B.Com', 'B.Sc', 'B.Tech', 'MBBS', 'M.A.', 'M.Sc'],
    //   facilities: [
    //     'Super Speciality Hospital',
    //     'Library',
    //     'Hostels',
    //     'Laboratories',
    //     'Sports Complex',
    //     'Auditorium',
    //   ],
    //   highlights: [
    //     'Historic University',
    //     'Medical Facilities',
    //     'Large Residential Campus',
    //     'Research Programs',
    //   ],
    // ),
    //
    // CollegeModel(
    //   id: 4,
    //   name: 'Amity University',
    //   shortName: 'AU',
    //   location: 'Noida',
    //   state: 'Uttar Pradesh',
    //   type: 'Private University',
    //   established: '2005',
    //   rating: '4.4',
    //   students: '30,000+',
    //   logoColor: 'purple',
    //   description:
    //       'A modern private university offering professional programs across engineering, management, law and other disciplines.',
    //   about:
    //       'Amity University Noida provides a modern academic environment with professional programs, industry exposure and a wide range of extracurricular activities.',
    //   admission:
    //       'Admissions are generally based on academic qualifications and, depending on the course, entrance tests or other selection criteria.',
    //   courses: ['B.Tech', 'BBA', 'BCA', 'MBA', 'LLB', 'M.Tech', 'MCA'],
    //   facilities: [
    //     'Modern Labs',
    //     'Digital Library',
    //     'Hostels',
    //     'Gym',
    //     'Sports Complex',
    //     'Food Court',
    //   ],
    //   highlights: [
    //     'Modern Campus',
    //     'Industry Exposure',
    //     'Professional Courses',
    //     'Placement Support',
    //   ],
    // ),
    //
    // CollegeModel(
    //   id: 5,
    //   name: 'Manipal Academy of Higher Education',
    //   shortName: 'MAHE',
    //   location: 'Manipal',
    //   state: 'Karnataka',
    //   type: 'Deemed University',
    //   established: '1953',
    //   rating: '4.7',
    //   students: '30,000+',
    //   logoColor: 'red',
    //   description:
    //       'A multidisciplinary institution known for healthcare, engineering, management and research programs.',
    //   about:
    //       'Manipal Academy of Higher Education is a multidisciplinary institution with a strong emphasis on teaching, research and innovation. It has a diverse student community.',
    //   admission:
    //       'Program-specific entrance examinations and eligibility criteria apply. Applicants should check the latest admission notification for the selected program.',
    //   courses: ['B.Tech', 'MBBS', 'B.Pharm', 'BBA', 'MBA', 'M.Tech', 'M.Sc'],
    //   facilities: [
    //     'Advanced Labs',
    //     'Hospitals',
    //     'Hostels',
    //     'Research Centres',
    //     'Sports',
    //     'Innovation Hub',
    //   ],
    //   highlights: [
    //     'Research Driven',
    //     'Healthcare Programs',
    //     'International Students',
    //     'Innovation Focus',
    //   ],
    // ),
    //
    // CollegeModel(
    //   id: 6,
    //   name: 'Christ University',
    //   shortName: 'CHRIST',
    //   location: 'Bengaluru',
    //   state: 'Karnataka',
    //   type: 'Private University',
    //   established: '1972',
    //   rating: '4.5',
    //   students: '20,000+',
    //   logoColor: 'gold',
    //   description:
    //       'A multidisciplinary university offering undergraduate, postgraduate and doctoral programs across multiple fields.',
    //   about:
    //       'Christ University is a multidisciplinary institution known for its structured academic environment, professional courses and active student community.',
    //   admission:
    //       'The admission process varies according to the selected program and may include entrance tests, academic performance and interviews.',
    //   courses: ['BBA', 'BCA', 'B.Com', 'B.Tech', 'MBA', 'MCA', 'M.Com'],
    //   facilities: [
    //     'Libraries',
    //     'Computer Labs',
    //     'Hostels',
    //     'Auditorium',
    //     'Sports Facilities',
    //     'Cafeteria',
    //   ],
    //   highlights: [
    //     'Multidisciplinary',
    //     'Student Activities',
    //     'Professional Programs',
    //     'Research Opportunities',
    //   ],
    // ),
  ];
}
