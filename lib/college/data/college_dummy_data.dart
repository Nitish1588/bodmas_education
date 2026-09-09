import '../models/college_model.dart';
import '../models/college_detail_model.dart';
import '../services/college_api_service.dart';

class CollegeDummyData {
  // ==========================================================
  // COLLEGE LIST
  // ==========================================================

  static final List<CollegeModel> colleges = [
    CollegeModel(
      id: 117,
      pageId: null,
      name: 'A.J. Institute of Dental Sciences, Mangalore',
      slug: 'a-j-institute-of-dental-sciences-mangalore',
      shortName: 'A.J. Institute of Dental Sciences',
      collegeCode: 'AJIDS',
      image: '392af932-28e5-4404-86f8-4f16545e2380.jpg',
      address: 'NH 66, Kuntikan, Mangaluru, Karnataka 57500',
      city: 'Mangaluru',
      district: 'Dakshina Kannada',
      pincode: '575004',
      university: 'Rajiv Gandhi University of Health Sciences',
      counsellingType: 'NEET UG',
      ownership: 'Private',
      website: 'https://example.com',
      email: 'info@ajids.example.com',
      phone: '+91 98765 43210',
      establishedYear: 2001,
      clinicalFact:
          'The institute provides dental education with clinical training and practical exposure.',
      bondPenalty: 'No major bond applicable.',
      status: 1,
      stateId: 11,
      type: 'Private',
      courseId: 2,
      state: CollegeState(id: 11, name: 'Karnataka', type: 1),
    ),

    CollegeModel(
      id: 478,
      pageId: null,
      name: 'Al Azhar Medical College, Thodupuzha',
      slug: 'al-azhar-medical-college-thodupuzha',
      shortName: 'Al Azhar Medical College',
      collegeCode: 'AAMC',
      image: 'a2d8fbfa-be92-4bdd-b5a9-2e9ef8271c68.jpg',
      address: 'Thodupuzha - Ezhalloor Road, Kumaramangalam, Kerala 685605',
      city: 'Thodupuzha',
      district: 'Idukki',
      pincode: '685605',
      university: 'Kerala University of Health Sciences',
      counsellingType: 'NEET UG',
      ownership: 'Private',
      website: 'https://example.com',
      email: 'admissions@alazhar.example.com',
      phone: '+91 98765 12345',
      establishedYear: 2014,
      clinicalFact:
          'A medical education campus offering undergraduate medical education with clinical exposure.',
      bondPenalty: 'Applicable as per counselling and admission rules.',
      status: 1,
      stateId: 12,
      type: 'Private',
      courseId: 1,
      state: CollegeState(id: 12, name: 'Kerala', type: 1),
    ),

    CollegeModel(
      id: 205,
      pageId: null,
      name: 'King George Medical University, Lucknow',
      slug: 'king-george-medical-university-lucknow',
      shortName: 'KGMU',
      collegeCode: 'KGMU',
      image: 'kgmu.jpg',
      address: 'Chowk, Lucknow, Uttar Pradesh 226003',
      city: 'Lucknow',
      district: 'Lucknow',
      pincode: '226003',
      university: 'King George Medical University',
      counsellingType: 'NEET UG / NEET PG',
      ownership: 'Government',
      website: 'https://example.com',
      email: 'info@kgmu.example.com',
      phone: '+91 91234 56789',
      establishedYear: 1905,
      clinicalFact:
          'A major medical institution with extensive clinical services, teaching hospitals and research facilities.',
      bondPenalty:
          'Government service bond may apply according to applicable rules.',
      status: 1,
      stateId: 26,
      type: 'Government',
      courseId: 1,
      state: CollegeState(id: 26, name: 'Uttar Pradesh', type: 1),
    ),

    CollegeModel(
      id: 311,
      pageId: null,
      name: 'Maulana Azad Medical College, New Delhi',
      slug: 'maulana-azad-medical-college-new-delhi',
      shortName: 'MAMC',
      collegeCode: 'MAMC',
      image: 'mamc.jpg',
      address: 'Bahadur Shah Zafar Marg, New Delhi 110002',
      city: 'New Delhi',
      district: 'Central Delhi',
      pincode: '110002',
      university: 'University of Delhi',
      counsellingType: 'NEET UG / NEET PG',
      ownership: 'Government',
      website: 'https://example.com',
      email: 'admission@mamc.example.com',
      phone: '+91 99887 66554',
      establishedYear: 1959,
      clinicalFact:
          'A leading government medical college with extensive hospital-based clinical training.',
      bondPenalty:
          'Service conditions may apply according to government rules.',
      status: 1,
      stateId: 33,
      type: 'Government',
      courseId: 1,
      state: CollegeState(id: 33, name: 'Delhi (GGSIPU)', type: 1),
    ),

    CollegeModel(
      id: 412,
      pageId: null,
      name: 'Manipal College of Dental Sciences, Manipal',
      slug: 'manipal-college-of-dental-sciences-manipal',
      shortName: 'MCODS',
      collegeCode: 'MCODS',
      image: 'mcods.jpg',
      address: 'Madhav Nagar, Manipal, Karnataka 576104',
      city: 'Manipal',
      district: 'Udupi',
      pincode: '576104',
      university: 'Manipal Academy of Higher Education',
      counsellingType: 'NEET UG',
      ownership: 'Private',
      website: 'https://example.com',
      email: 'admissions@mcods.example.com',
      phone: '+91 90000 11223',
      establishedYear: 1965,
      clinicalFact:
          'A dental education institution focused on academic learning, clinical training and research.',
      bondPenalty: 'No major bond applicable.',
      status: 1,
      stateId: 11,
      type: 'Private',
      courseId: 2,
      state: CollegeState(id: 11, name: 'Karnataka', type: 1),
    ),

    CollegeModel(
      id: 526,
      pageId: null,
      name: 'SMS Medical College, Jaipur',
      slug: 'sms-medical-college-jaipur',
      shortName: 'SMS Medical College',
      collegeCode: 'SMSMC',
      image: 'sms-jaipur.jpg',
      address: 'JLN Marg, Jaipur, Rajasthan 302004',
      city: 'Jaipur',
      district: 'Jaipur',
      pincode: '302004',
      university: 'Rajasthan University of Health Sciences',
      counsellingType: 'NEET UG / NEET PG',
      ownership: 'Government',
      website: 'https://example.com',
      email: 'contact@sms.example.com',
      phone: '+91 91111 22334',
      establishedYear: 1947,
      clinicalFact:
          'A government medical institution with teaching hospitals, postgraduate programs and research facilities.',
      bondPenalty:
          'Service bond may apply as per state government regulations.',
      status: 1,
      stateId: 21,
      type: 'Government',
      courseId: 1,
      state: CollegeState(id: 21, name: 'Rajasthan', type: 1),
    ),
  ];

  // ==========================================================
  // COLLEGE DETAILS
  // ==========================================================

  static final Map<String, CollegeDetailResponse> details = {
    'a-j-institute-of-dental-sciences-mangalore': CollegeDetailResponse(
      college: colleges[0],
      courses: [
        CollegeCourseModel(
          id: 1,
          collegeId: 117,
          courseId: 2,
          degree: 'BDS',
          duration: '5',
          eligibility: 'NEET UG Qualified',
          status: true,
          course: CourseModel(
            id: 2,
            title: 'BDS',
            description: 'Bachelor of Dental Surgery',
            duration: 5,
          ),
        ),
        CollegeCourseModel(
          id: 2,
          collegeId: 117,
          courseId: 16,
          degree: 'MDS',
          duration: '3',
          eligibility: 'NEET MDS Qualified',
          status: true,
          course: CourseModel(
            id: 16,
            title: 'MDS',
            description: 'Master of Dental Surgery',
            duration: 3,
          ),
        ),
      ],
      fees: [
        CollegeFeeModel({
          'title': 'BDS Tuition Fee',
          'amount': '₹4,50,000 / Year',
        }),
        CollegeFeeModel({'title': 'Hostel Fee', 'amount': '₹1,20,000 / Year'}),
        CollegeFeeModel({'title': 'Security Deposit', 'amount': '₹25,000'}),
      ],
      seats: [
        CollegeSeatModel({'title': 'BDS Total Seats', 'seats': '100'}),
        CollegeSeatModel({'title': 'MDS Total Seats', 'seats': '18'}),
      ],
      counsellings: [
        CollegeCounsellingModel({
          'title': 'NEET UG',
          'description':
              'Admission to BDS is conducted through NEET UG counselling.',
        }),
        CollegeCounsellingModel({
          'title': 'State Counselling',
          'description':
              'Eligible candidates can participate in the applicable state counselling process.',
        }),
      ],
    ),

    'al-azhar-medical-college-thodupuzha': CollegeDetailResponse(
      college: colleges[1],
      courses: [
        CollegeCourseModel(
          id: 11,
          collegeId: 478,
          courseId: 1,
          degree: 'MBBS',
          duration: '5.5',
          eligibility: 'NEET UG Qualified',
          status: true,
          course: CourseModel(
            id: 1,
            title: 'MBBS',
            description: 'Bachelor of Medicine and Bachelor of Surgery',
            duration: 5,
          ),
        ),
        CollegeCourseModel(
          id: 12,
          collegeId: 478,
          courseId: 15,
          degree: 'MD/MS',
          duration: '3',
          eligibility: 'NEET PG Qualified',
          status: true,
          course: CourseModel(
            id: 15,
            title: 'MD/MS',
            description: 'Postgraduate medical programs',
            duration: 3,
          ),
        ),
      ],
      fees: [
        CollegeFeeModel({
          'title': 'MBBS Tuition Fee',
          'amount': '₹8,50,000 / Year',
        }),
        CollegeFeeModel({'title': 'Hostel Fee', 'amount': '₹1,50,000 / Year'}),
        CollegeFeeModel({'title': 'Other Charges', 'amount': '₹75,000 / Year'}),
      ],
      seats: [
        CollegeSeatModel({'title': 'MBBS Seats', 'seats': '150'}),
        CollegeSeatModel({'title': 'MD/MS Seats', 'seats': '42'}),
      ],
      counsellings: [
        CollegeCounsellingModel({
          'title': 'NEET UG Counselling',
          'description':
              'MBBS admissions are conducted through the applicable NEET UG counselling process.',
        }),
        CollegeCounsellingModel({
          'title': 'NEET PG Counselling',
          'description':
              'Postgraduate admissions are subject to NEET PG counselling and eligibility requirements.',
        }),
      ],
    ),

    'king-george-medical-university-lucknow': CollegeDetailResponse(
      college: colleges[2],
      courses: [
        CollegeCourseModel(
          id: 21,
          collegeId: 205,
          courseId: 1,
          degree: 'MBBS',
          duration: '5.5',
          eligibility: 'NEET UG Qualified',
          status: true,
          course: CourseModel(
            id: 1,
            title: 'MBBS',
            description: 'Bachelor of Medicine and Bachelor of Surgery',
            duration: 5,
          ),
        ),
        CollegeCourseModel(
          id: 22,
          collegeId: 205,
          courseId: 15,
          degree: 'MD/MS',
          duration: '3',
          eligibility: 'NEET PG Qualified',
          status: true,
          course: CourseModel(
            id: 15,
            title: 'MD/MS',
            description: 'Doctor of Medicine / Master of Surgery',
            duration: 3,
          ),
        ),
        CollegeCourseModel(
          id: 23,
          collegeId: 205,
          courseId: 16,
          degree: 'MDS',
          duration: '3',
          eligibility: 'NEET MDS Qualified',
          status: true,
          course: CourseModel(
            id: 16,
            title: 'MDS',
            description: 'Master of Dental Surgery',
            duration: 3,
          ),
        ),
      ],
      fees: [
        CollegeFeeModel({
          'title': 'MBBS Tuition Fee',
          'amount': '₹80,000 / Year',
        }),
        CollegeFeeModel({'title': 'Hostel Fee', 'amount': '₹18,000 / Year'}),
        CollegeFeeModel({
          'title': 'University Charges',
          'amount': '₹12,000 / Year',
        }),
      ],
      seats: [
        CollegeSeatModel({'title': 'MBBS Seats', 'seats': '250'}),
        CollegeSeatModel({'title': 'MD/MS Seats', 'seats': '400+'}),
        CollegeSeatModel({'title': 'MDS Seats', 'seats': '50'}),
      ],
      counsellings: [
        CollegeCounsellingModel({
          'title': 'UP NEET UG Counselling',
          'description':
              'MBBS admission is subject to NEET UG qualification and applicable counselling rules.',
        }),
        CollegeCounsellingModel({
          'title': 'NEET PG Counselling',
          'description':
              'PG medical admissions are conducted according to NEET PG counselling regulations.',
        }),
      ],
    ),

    'maulana-azad-medical-college-new-delhi': CollegeDetailResponse(
      college: colleges[3],
      courses: [
        CollegeCourseModel(
          id: 31,
          collegeId: 311,
          courseId: 1,
          degree: 'MBBS',
          duration: '5.5',
          eligibility: 'NEET UG Qualified',
          status: true,
          course: CourseModel(
            id: 1,
            title: 'MBBS',
            description: 'Bachelor of Medicine and Bachelor of Surgery',
            duration: 5,
          ),
        ),
        CollegeCourseModel(
          id: 32,
          collegeId: 311,
          courseId: 15,
          degree: 'MD/MS',
          duration: '3',
          eligibility: 'NEET PG Qualified',
          status: true,
          course: CourseModel(
            id: 15,
            title: 'MD/MS',
            description: 'Postgraduate medical programs',
            duration: 3,
          ),
        ),
      ],
      fees: [
        CollegeFeeModel({
          'title': 'MBBS Tuition Fee',
          'amount': '₹15,000 / Year',
        }),
        CollegeFeeModel({'title': 'Hostel Fee', 'amount': '₹25,000 / Year'}),
      ],
      seats: [
        CollegeSeatModel({'title': 'MBBS Seats', 'seats': '250'}),
        CollegeSeatModel({'title': 'PG Seats', 'seats': '300+'}),
      ],
      counsellings: [
        CollegeCounsellingModel({
          'title': 'NEET UG',
          'description':
              'MBBS admission is based on NEET UG and the applicable counselling process.',
        }),
        CollegeCounsellingModel({
          'title': 'NEET PG',
          'description':
              'PG admission is based on NEET PG and applicable counselling guidelines.',
        }),
      ],
    ),

    'manipal-college-of-dental-sciences-manipal': CollegeDetailResponse(
      college: colleges[4],
      courses: [
        CollegeCourseModel(
          id: 41,
          collegeId: 412,
          courseId: 2,
          degree: 'BDS',
          duration: '5',
          eligibility: 'NEET UG Qualified',
          status: true,
          course: CourseModel(
            id: 2,
            title: 'BDS',
            description: 'Bachelor of Dental Surgery',
            duration: 5,
          ),
        ),
        CollegeCourseModel(
          id: 42,
          collegeId: 412,
          courseId: 16,
          degree: 'MDS',
          duration: '3',
          eligibility: 'NEET MDS Qualified',
          status: true,
          course: CourseModel(
            id: 16,
            title: 'MDS',
            description: 'Master of Dental Surgery',
            duration: 3,
          ),
        ),
      ],
      fees: [
        CollegeFeeModel({
          'title': 'BDS Tuition Fee',
          'amount': '₹6,80,000 / Year',
        }),
        CollegeFeeModel({
          'title': 'MDS Tuition Fee',
          'amount': '₹9,50,000 / Year',
        }),
        CollegeFeeModel({'title': 'Hostel Fee', 'amount': '₹1,40,000 / Year'}),
      ],
      seats: [
        CollegeSeatModel({'title': 'BDS Seats', 'seats': '100'}),
        CollegeSeatModel({'title': 'MDS Seats', 'seats': '45'}),
      ],
      counsellings: [
        CollegeCounsellingModel({
          'title': 'NEET UG',
          'description':
              'BDS admission follows NEET UG based admission and counselling requirements.',
        }),
        CollegeCounsellingModel({
          'title': 'NEET MDS',
          'description':
              'MDS admission is based on NEET MDS and applicable admission rules.',
        }),
      ],
    ),

    'sms-medical-college-jaipur': CollegeDetailResponse(
      college: colleges[5],
      courses: [
        CollegeCourseModel(
          id: 51,
          collegeId: 526,
          courseId: 1,
          degree: 'MBBS',
          duration: '5.5',
          eligibility: 'NEET UG Qualified',
          status: true,
          course: CourseModel(
            id: 1,
            title: 'MBBS',
            description: 'Bachelor of Medicine and Bachelor of Surgery',
            duration: 5,
          ),
        ),
        CollegeCourseModel(
          id: 52,
          collegeId: 526,
          courseId: 15,
          degree: 'MD/MS',
          duration: '3',
          eligibility: 'NEET PG Qualified',
          status: true,
          course: CourseModel(
            id: 15,
            title: 'MD/MS',
            description: 'Postgraduate medical programs',
            duration: 3,
          ),
        ),
      ],
      fees: [
        CollegeFeeModel({
          'title': 'MBBS Tuition Fee',
          'amount': '₹75,000 / Year',
        }),
        CollegeFeeModel({'title': 'Hostel Fee', 'amount': '₹20,000 / Year'}),
        CollegeFeeModel({'title': 'Other Charges', 'amount': '₹10,000 / Year'}),
      ],
      seats: [
        CollegeSeatModel({'title': 'MBBS Seats', 'seats': '250'}),
        CollegeSeatModel({'title': 'MD/MS Seats', 'seats': '300+'}),
      ],
      counsellings: [
        CollegeCounsellingModel({
          'title': 'Rajasthan NEET UG Counselling',
          'description':
              'MBBS admission is subject to NEET UG qualification and Rajasthan counselling requirements.',
        }),
        CollegeCounsellingModel({
          'title': 'NEET PG Counselling',
          'description':
              'Postgraduate medical admission is conducted according to NEET PG counselling rules.',
        }),
      ],
    ),
  };
}
