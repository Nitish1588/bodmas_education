import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/education_loan_response.dart';
import '../../widgets/widget_ui.dart';

class LoanCharts extends StatelessWidget {
  const LoanCharts({super.key, required this.result});

  final EducationLoanResult result;

  @override
  Widget build(BuildContext context) {
    final costs = <_ChartItem>[
      _ChartItem('Tuition', result.cost.tuitionFee, loanGreen),
      _ChartItem('Hostel', result.cost.hostelFee, loanGold),
      _ChartItem('Living', result.cost.livingExpenses, const Color(0xFF74B99A)),
      _ChartItem('Travel', result.cost.travelExpenses, const Color(0xFF8BA8A0)),
      _ChartItem('Other', result.cost.otherExpenses, const Color(0xFFD4DFD8)),
    ].where((e) => e.value > 0).toList();

    final principal = (result.emi.totalRepayment - result.emi.totalInterest)
        .clamp(0, double.infinity)
        .toDouble();
    final repayment = <_ChartItem>[
      _ChartItem('Principal', principal, loanGreen),
      _ChartItem('Interest', result.emi.totalInterest, loanGold),
    ].where((e) => e.value > 0).toList();

    return Column(
      children: [
        _chartCard(
          title: 'Course Cost Breakdown',
          subtitle: 'Where the education budget goes',
          total: result.cost.totalCourseCost,
          items: costs,
        ),
        const SizedBox(height: 14),
        _chartCard(
          title: 'Repayment Projection',
          subtitle: 'Estimated principal and total interest',
          total: result.emi.totalRepayment,
          items: repayment,
        ),
      ],
    );
  }

  Widget _chartCard({
    required String title,
    required String subtitle,
    required double total,
    required List<_ChartItem> items,
  }) {
    return LoanCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: loanInk, fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: loanMuted, fontSize: 12)),
          const SizedBox(height: 12),
          if (items.isEmpty || total <= 0)
            const SizedBox(
              height: 110,
              child: Center(
                child: Text('Chart data is not available for this result.',
                    style: TextStyle(color: loanMuted)),
              ),
            )
          else
            Row(
              children: [
                SizedBox(
                  height: 150,
                  width: 150,
                  child: PieChart(
                    PieChartData(
                      centerSpaceRadius: 39,
                      sectionsSpace: 3,
                      sections: items
                          .map((item) => PieChartSectionData(
                                value: item.value,
                                color: item.color,
                                radius: 23,
                                showTitle: false,
                              ))
                          .toList(),
                    ),
                    duration: const Duration(milliseconds: 450),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: items
                        .map((item) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: item.color,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.label,
                                            style: const TextStyle(
                                                color: loanMuted, fontSize: 11)),
                                        const SizedBox(height: 2),
                                        Text(money(item.value),
                                            style: const TextStyle(
                                                color: loanInk,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          const Divider(height: 22, color: loanBorder),
          Row(
            children: [
              const Expanded(
                child: Text('Total',
                    style: TextStyle(color: loanMuted, fontSize: 13)),
              ),
              Text(money(total),
                  style: const TextStyle(
                      color: loanGreen, fontWeight: FontWeight.w900, fontSize: 16)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartItem {
  final String label;
  final double value;
  final Color color;
  const _ChartItem(this.label, this.value, this.color);
}
