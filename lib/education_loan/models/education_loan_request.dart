/// Request model for POST /api/v1/education-loans/calculate.
class EducationLoanRequest {
  final String name;
  final String phone;
  final String email;
  final String city;
  final String course;
  final String college;
  final String country;
  final double tuitionFee;
  final double hostelFee;
  final double livingExpenses;
  final double travelExpenses;
  final double otherExpenses;
  final double ownContribution;
  final double interestRate;
  final int courseDurationMonths;
  final int moratoriumMonths;
  final int repaymentMonths;
  final double monthlyIncome;
  final double existingEmi;
  final double foirPercentage;

  const EducationLoanRequest({
    required this.name,
    required this.phone,
    required this.email,
    required this.city,
    required this.course,
    required this.college,
    required this.country,
    required this.tuitionFee,
    required this.hostelFee,
    required this.livingExpenses,
    required this.travelExpenses,
    required this.otherExpenses,
    required this.ownContribution,
    required this.interestRate,
    required this.courseDurationMonths,
    required this.moratoriumMonths,
    required this.repaymentMonths,
    required this.monthlyIncome,
    required this.existingEmi,
    required this.foirPercentage,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'email': email,
        'city': city,
        'course': course,
        'college': college,
        'country': country,
        'tuition_fee': tuitionFee,
        'hostel_fee': hostelFee,
        'living_expenses': livingExpenses,
        'travel_expenses': travelExpenses,
        'other_expenses': otherExpenses,
        'own_contribution': ownContribution,
        'interest_rate': interestRate,
        'course_duration_months': courseDurationMonths,
        'moratorium_months': moratoriumMonths,
        'repayment_months': repaymentMonths,
        'monthly_income': monthlyIncome,
        'existing_emi': existingEmi,
        'foir_percentage': foirPercentage,
      };
}
