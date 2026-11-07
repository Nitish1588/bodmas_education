import 'package:flutter/material.dart';

import 'models/education_loan_request.dart';
import 'models/education_loan_response.dart';
import 'services/education_loan_service.dart';
import 'widgets/loan_charts.dart';
import '../widgets/widget_ui.dart';

/// Interactive Education Loan calculator for Bodmas Education.
/// API calculations are treated as the source of truth.
class EducationLoanEligibilityScreen extends StatefulWidget {
  const EducationLoanEligibilityScreen({super.key});

  @override
  State<EducationLoanEligibilityScreen> createState() => _EducationLoanEligibilityScreenState();
}

class _EducationLoanEligibilityScreenState extends State<EducationLoanEligibilityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = EducationLoanService();

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _city = TextEditingController();
  final _course = TextEditingController(text: 'MBBS');
  final _college = TextEditingController();
  final _country = TextEditingController(text: 'India');

  final _tuition = TextEditingController(text: '3000000');
  final _hostel = TextEditingController(text: '500000');
  final _living = TextEditingController(text: '300000');
  final _travel = TextEditingController(text: '100000');
  final _other = TextEditingController(text: '100000');
  final _contribution = TextEditingController(text: '500000');
  final _income = TextEditingController(text: '100000');
  final _existingEmi = TextEditingController(text: '10000');

  double _interestRate = 10.5;
  double _foir = 50;
  double _courseMonths = 60;
  double _moratoriumMonths = 12;
  double _repaymentMonths = 120;

  bool _loading = false;
  EducationLoanResult? _result;
  String? _error;

  @override
  void dispose() {
    _service.dispose();
    for (final controller in [
      _name,
      _phone,
      _email,
      _city,
      _course,
      _college,
      _country,
      _tuition,
      _hostel,
      _living,
      _travel,
      _other,
      _contribution,
      _income,
      _existingEmi,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double _number(TextEditingController controller) =>
      double.tryParse(controller.text.trim().replaceAll(',', '')) ?? 0;

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  String? _validAmount(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    final parsed = double.tryParse(value.trim().replaceAll(',', ''));
    if (parsed == null || parsed < 0) return 'Enter a valid $label';
    return null;
  }

  Future<void> _calculate() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    final request = EducationLoanRequest(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      city: _city.text.trim(),
      course: _course.text.trim(),
      college: _college.text.trim(),
      country: _country.text.trim(),
      tuitionFee: _number(_tuition),
      hostelFee: _number(_hostel),
      livingExpenses: _number(_living),
      travelExpenses: _number(_travel),
      otherExpenses: _number(_other),
      ownContribution: _number(_contribution),
      interestRate: _interestRate,
      courseDurationMonths: _courseMonths.round(),
      moratoriumMonths: _moratoriumMonths.round(),
      repaymentMonths: _repaymentMonths.round(),
      monthlyIncome: _number(_income),
      existingEmi: _number(_existingEmi),
      foirPercentage: _foir,
    );

    try {
      final result = await _service.calculate(request);
      if (!mounted) return;
      setState(() {
        _result = result;
        _loading = false;
        _error = null;
      });
    } on EducationLoanApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Something went wrong. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: loanCanvas,
      appBar: AppBar(
        title: Text(
          'Education Loan',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              _hero(),
              const SizedBox(height: 18),
              const LoanSectionTitle(
                title: 'Student Details',
                subtitle: 'Details for your loan calculation',
                icon: Icons.person_outline_rounded,
              ),
              LoanCard(
                child: Column(
                  children: [
                    _field(
                      _name,
                      'Full name',
                      validator: (v) => _required(v, 'Name'),
                    ),
                    const SizedBox(height: 12),
                    _field(
                      _phone,
                      'Phone number',
                      keyboard: TextInputType.phone,
                      validator: (v) {
                        final base = _required(v, 'Phone number');
                        if (base != null) return base;
                        if (!RegExp(
                          r'^[0-9+\-\s]{8,15}$',
                        ).hasMatch(v!.trim())) {
                          return 'Enter a valid phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _field(
                      _email,
                      'Email address',
                      keyboard: TextInputType.emailAddress,
                      validator: (v) {
                        final base = _required(v, 'Email');
                        if (base != null) return base;
                        if (!RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        ).hasMatch(v!.trim())) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _field(
                      _city,
                      'City',
                      validator: (v) => _required(v, 'City'),
                    ),
                    const SizedBox(height: 12),
                    _twoFields(
                      _field(
                        _course,
                        'Course',
                        validator: (v) => _required(v, 'Course'),
                      ),
                      _field(
                        _country,
                        'Country',
                        validator: (v) => _required(v, 'Country'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _field(
                      _college,
                      'College / University',
                      validator: (v) => _required(v, 'College'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const LoanSectionTitle(
                title: 'Education Cost',
                subtitle: 'Enter estimated expenses in Indian rupees',
                icon: Icons.school_outlined,
              ),
              LoanCard(
                child: Column(
                  children: [
                    _moneyField(_tuition, 'Tuition fee'),
                    const SizedBox(height: 12),
                    _moneyField(_hostel, 'Hostel fee'),
                    const SizedBox(height: 12),
                    _moneyField(_living, 'Living expenses'),
                    const SizedBox(height: 12),
                    _moneyField(_travel, 'Travel expenses'),
                    const SizedBox(height: 12),
                    _moneyField(_other, 'Other expenses'),
                    const SizedBox(height: 12),
                    _moneyField(_contribution, 'Your own contribution'),
                    const SizedBox(height: 14),
                    _costPreview(),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const LoanSectionTitle(
                title: 'Loan Preferences',
                subtitle: 'Adjust sliders to compare loan scenarios',
                icon: Icons.tune_rounded,
              ),
              LoanCard(
                child: Column(
                  children: [
                    GlobalSlider(
                      label: 'Interest rate',
                      value: _interestRate,
                      min: 1,
                      max: 20,
                      divisions: 190,
                      valueLabel: '${_interestRate.toStringAsFixed(1)}%',
                      onChanged: (v) => setState(() => _interestRate = v),
                    ),
                    const Divider(height: 18, color: loanBorder),
                    GlobalSlider(
                      label: 'Course duration',
                      value: _courseMonths,
                      min: 6,
                      max: 120,
                      divisions: 19,
                      valueLabel: '${_courseMonths.round()} months',
                      onChanged: (v) => setState(() => _courseMonths = v),
                    ),
                    const Divider(height: 18, color: loanBorder),
                    GlobalSlider(
                      label: 'Moratorium period',
                      value: _moratoriumMonths,
                      min: 0,
                      max: 60,
                      divisions: 30,
                      valueLabel: '${_moratoriumMonths.round()} months',
                      onChanged: (v) => setState(() => _moratoriumMonths = v),
                    ),
                    const Divider(height: 18, color: loanBorder),
                    GlobalSlider(
                      label: 'Repayment period',
                      value: _repaymentMonths,
                      min: 12,
                      max: 360,
                      divisions: 29,
                      valueLabel: '${_repaymentMonths.round()} months',
                      onChanged: (v) => setState(() => _repaymentMonths = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const LoanSectionTitle(
                title: 'Income & Eligibility',
                subtitle: 'Used by the API for income-based eligibility',
                icon: Icons.account_balance_wallet_outlined,
              ),
              LoanCard(
                child: Column(
                  children: [
                    _moneyField(_income, 'Monthly income'),
                    const SizedBox(height: 12),
                    _moneyField(_existingEmi, 'Existing monthly EMI'),
                    const SizedBox(height: 14),
                    GlobalSlider(
                      label: 'FOIR percentage',
                      value: _foir,
                      min: 10,
                      max: 80,
                      divisions: 70,
                      valueLabel: '${_foir.round()}%',
                      onChanged: (v) => setState(() => _foir = v),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'FOIR is the share of income considered for fixed monthly obligations. Final eligibility is determined by the server.',
                      style: TextStyle(
                        color: loanMuted,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (_error != null) ...[
                _errorCard(_error!),
                const SizedBox(height: 12),
              ],
              SizedBox(
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _calculate,
                  icon: _loading
                      ? const SizedBox(
                          height: 19,
                          width: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.calculate_outlined),
                  label: Text(
                    _loading ? 'Calculating loan...' : 'Calculate My Loan',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: loanGreen,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: loanGreen.withValues(alpha: .65),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                ),
              ),

              if (_result != null) ...[
                const SizedBox(height: 28),
                _resultHeading(),
                const SizedBox(height: 12),
                _resultSummary(_result!),
                const SizedBox(height: 14),
                LoanCharts(result: _result!),
                const SizedBox(height: 14),
                _eligibilityCard(_result!),
                const SizedBox(height: 14),
                _moratoriumCard(_result!),
                if (_result!.leadId != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Reference ID: ${_result!.leadId}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: loanMuted, fontSize: 11),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [loanForest, loanGreen],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(
          color: Color(0x220B6E5D),
          blurRadius: 20,
          offset: Offset(0, 9),
        ),
      ],
    ),
    child: Stack(
      children: [
        Positioned(
          right: -12,
          top: -12,
          child: Icon(
            Icons.account_balance_rounded,
            size: 112,
            color: Colors.white.withValues(alpha: .08),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: loanGold,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'PLAN YOUR FUTURE',
                style: TextStyle(
                  color: loanForest,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 13),
            const Text(
              'Your education.\nYour next big step.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                height: 1.2,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Estimate eligibility, monthly EMI and total repayment before you decide.',
              style: TextStyle(
                color: Color(0xFFD8EAE2),
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            const Row(
              children: [
                Icon(Icons.verified_user_outlined, color: loanGold, size: 16),
                SizedBox(width: 7),
                Text(
                  'Personalised estimate',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) => LoanTextField(
    controller: controller,
    label: label,
    keyboardType: keyboard,
    validator: validator,
  );

  Widget _moneyField(TextEditingController controller, String label) =>
      LoanTextField(
        controller: controller,
        label: label,
        prefix: '₹ ',
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (v) => _validAmount(v, label.toLowerCase()),
      );

  Widget _twoFields(Widget first, Widget second) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 370) {
        return Column(children: [first, const SizedBox(height: 12), second]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const SizedBox(width: 10),
          Expanded(child: second),
        ],
      );
    },
  );

  Widget _costPreview() {
    final total =
        _number(_tuition) +
        _number(_hostel) +
        _number(_living) +
        _number(_travel) +
        _number(_other);
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: loanGreenLight,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          const Icon(Icons.receipt_long_outlined, color: loanGreen),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Total estimated course cost',
              style: TextStyle(
                color: loanForest,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            money(total),
            style: const TextStyle(
              color: loanGreen,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorCard(String message) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF0EE),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: const Color(0xFFF4C7C0)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.error_outline, color: Color(0xFFB42318)),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              color: Color(0xFF912018),
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _resultHeading() => const Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Loan Projection',
              style: TextStyle(
                color: loanInk,
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Calculated from the latest server response',
              style: TextStyle(color: loanMuted, fontSize: 12),
            ),
          ],
        ),
      ),
      Icon(Icons.insights_rounded, color: loanGreen, size: 28),
    ],
  );

  Widget _resultSummary(EducationLoanResult result) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: loanForest,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'FINAL ELIGIBLE LOAN',
          style: TextStyle(
            color: Color(0xFFCBE4D9),
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          money(result.eligibility.finalEligibleLoan),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 16),
        Container(height: 1, color: Colors.white.withValues(alpha: .16)),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _summaryMetric(
                'Monthly EMI',
                money(result.emi.monthlyEmi),
                Icons.calendar_month_outlined,
              ),
            ),
            Container(width: 1, height: 42, color: Colors.white24),
            const SizedBox(width: 14),
            Expanded(
              child: _summaryMetric(
                'Total repayment',
                compactMoney(result.emi.totalRepayment),
                Icons.payments_outlined,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _summaryMetric(String label, String value, IconData icon) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: loanGold, size: 18),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Color(0xFFCBE4D9), fontSize: 10),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _eligibilityCard(EducationLoanResult result) => LoanCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Eligibility Details',
          style: TextStyle(
            color: loanInk,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        _dataRow(
          'Eligible by course cost',
          money(result.eligibility.eligibleLoanByCost),
        ),
        _dataRow(
          'Income-based eligibility',
          money(result.eligibility.incomeBasedLoan),
        ),
        _dataRow('Own contribution', money(result.cost.ownContribution)),
        _dataRow(
          'Interest rate',
          '${result.loan.interestRate.toStringAsFixed(2)}%',
        ),
        _dataRow('Repayment duration', '${result.emi.repaymentMonths} months'),
        const Divider(height: 20, color: loanBorder),
        _dataRow(
          'Total interest (API)',
          money(result.emi.totalInterest),
          emphasized: true,
        ),
        _dataRow(
          'Total repayment (API)',
          money(result.emi.totalRepayment),
          emphasized: true,
        ),
      ],
    ),
  );

  Widget _moratoriumCard(EducationLoanResult result) => LoanCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Moratorium Projection',
          style: TextStyle(
            color: loanInk,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Interest shown for the course/grace period as returned by the API.',
          style: TextStyle(color: loanMuted, fontSize: 11, height: 1.45),
        ),
        const SizedBox(height: 10),
        _dataRow('Moratorium interest', money(result.moratorium.interest)),
        _dataRow(
          'Capitalised interest',
          money(result.moratorium.capitalizedInterest),
        ),
        _dataRow(
          'Principal at EMI start',
          money(result.moratorium.principalAtEmiStart),
        ),
      ],
    ),
  );

  Widget _dataRow(String label, String value, {bool emphasized = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: emphasized ? loanInk : loanMuted,
                  fontSize: 12,
                  fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: emphasized ? loanGreen : loanInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      );
}
