double _asDouble(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}

int _asInt(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

class EducationLoanResponse {
  final bool success;
  final String message;
  final EducationLoanResult data;

  const EducationLoanResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory EducationLoanResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    if (rawData is! Map<String, dynamic>) {
      throw const FormatException('The server response does not contain valid loan data.');
    }
    return EducationLoanResponse(
      success: json['success'] == true,
      message: (json['message'] ?? 'Loan calculation completed.').toString(),
      data: EducationLoanResult.fromJson(rawData),
    );
  }
}

class EducationLoanResult {
  final int id;
  final String course;
  final String college;
  final String country;
  final LoanCost cost;
  final LoanEligibility eligibility;
  final LoanTerms loan;
  final MoratoriumSummary moratorium;
  final EmiSummary emi;
  final int? leadId;
  final String? calculatedAt;

  const EducationLoanResult({
    required this.id,
    required this.course,
    required this.college,
    required this.country,
    required this.cost,
    required this.eligibility,
    required this.loan,
    required this.moratorium,
    required this.emi,
    this.leadId,
    this.calculatedAt,
  });

  factory EducationLoanResult.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> mapOf(String key) {
      final value = json[key];
      return value is Map<String, dynamic> ? value : <String, dynamic>{};
    }

    return EducationLoanResult(
      id: _asInt(json['id']),
      course: (json['course'] ?? '').toString(),
      college: (json['college'] ?? '').toString(),
      country: (json['country'] ?? '').toString(),
      cost: LoanCost.fromJson(mapOf('cost')),
      eligibility: LoanEligibility.fromJson(mapOf('eligibility')),
      loan: LoanTerms.fromJson(mapOf('loan')),
      moratorium: MoratoriumSummary.fromJson(mapOf('moratorium')),
      emi: EmiSummary.fromJson(mapOf('emi')),
      leadId: json['lead_id'] == null ? null : _asInt(json['lead_id']),
      calculatedAt: json['calculated_at']?.toString(),
    );
  }
}

class LoanCost {
  final double tuitionFee;
  final double hostelFee;
  final double livingExpenses;
  final double travelExpenses;
  final double otherExpenses;
  final double ownContribution;
  final double totalCourseCost;

  const LoanCost({
    required this.tuitionFee,
    required this.hostelFee,
    required this.livingExpenses,
    required this.travelExpenses,
    required this.otherExpenses,
    required this.ownContribution,
    required this.totalCourseCost,
  });

  factory LoanCost.fromJson(Map<String, dynamic> json) => LoanCost(
        tuitionFee: _asDouble(json['tuition_fee']),
        hostelFee: _asDouble(json['hostel_fee']),
        livingExpenses: _asDouble(json['living_expenses']),
        travelExpenses: _asDouble(json['travel_expenses']),
        otherExpenses: _asDouble(json['other_expenses']),
        ownContribution: _asDouble(json['own_contribution']),
        totalCourseCost: _asDouble(json['total_course_cost']),
      );
}

class LoanEligibility {
  final double? marginPercentage;
  final double marginAmount;
  final double eligibleLoanByCost;
  final double incomeBasedLoan;
  final double finalEligibleLoan;

  const LoanEligibility({
    required this.marginPercentage,
    required this.marginAmount,
    required this.eligibleLoanByCost,
    required this.incomeBasedLoan,
    required this.finalEligibleLoan,
  });

  factory LoanEligibility.fromJson(Map<String, dynamic> json) => LoanEligibility(
        marginPercentage: json['margin_percentage'] == null
            ? null
            : _asDouble(json['margin_percentage']),
        marginAmount: _asDouble(json['margin_amount']),
        eligibleLoanByCost: _asDouble(json['eligible_loan_by_cost']),
        incomeBasedLoan: _asDouble(json['income_based_loan']),
        finalEligibleLoan: _asDouble(json['final_eligible_loan']),
      );
}

class LoanTerms {
  final double interestRate;
  final int courseDurationMonths;
  final int moratoriumMonths;
  final int repaymentMonths;

  const LoanTerms({
    required this.interestRate,
    required this.courseDurationMonths,
    required this.moratoriumMonths,
    required this.repaymentMonths,
  });

  factory LoanTerms.fromJson(Map<String, dynamic> json) => LoanTerms(
        interestRate: _asDouble(json['interest_rate']),
        courseDurationMonths: _asInt(json['course_duration_months']),
        moratoriumMonths: _asInt(json['moratorium_months']),
        repaymentMonths: _asInt(json['repayment_months']),
      );
}

class MoratoriumSummary {
  final double interest;
  final double capitalizedInterest;
  final double principalAtEmiStart;

  const MoratoriumSummary({
    required this.interest,
    required this.capitalizedInterest,
    required this.principalAtEmiStart,
  });

  factory MoratoriumSummary.fromJson(Map<String, dynamic> json) => MoratoriumSummary(
        interest: _asDouble(json['interest']),
        capitalizedInterest: _asDouble(json['capitalized_interest']),
        principalAtEmiStart: _asDouble(json['principal_at_emi_start']),
      );
}

class EmiSummary {
  final double monthlyEmi;
  final double totalInterest;
  final double totalRepayment;
  final int repaymentMonths;

  const EmiSummary({
    required this.monthlyEmi,
    required this.totalInterest,
    required this.totalRepayment,
    required this.repaymentMonths,
  });

  factory EmiSummary.fromJson(Map<String, dynamic> json) => EmiSummary(
        monthlyEmi: _asDouble(json['monthly_emi']),
        totalInterest: _asDouble(json['total_interest']),
        totalRepayment: _asDouble(json['total_repayment']),
        repaymentMonths: _asInt(json['repayment_months']),
      );
}
