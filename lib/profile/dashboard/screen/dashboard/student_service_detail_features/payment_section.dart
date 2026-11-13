import 'package:flutter/material.dart';
import 'package:bodmas_education/profile/models/dashboard_service_model.dart';
import 'package:bodmas_education/profile/models/student_payment_model.dart';
import 'service_theme.dart';

// The coupon UI does not own business state. Callbacks invoke the original logic.
class PaymentSection {
  final TextEditingController _couponController;
  final CouponApplyResult? _couponResult;
  final bool _applyingCoupon;
  final bool _creatingOrder;
  final bool _verifyingPayment;
  final Future<void> Function() _applyCoupon;
  final Future<void> Function() _startPayment;
  final VoidCallback _invalidateCoupon;

  PaymentSection({
    required TextEditingController couponController,
    required CouponApplyResult? couponResult,
    required bool applyingCoupon,
    required bool creatingOrder,
    required bool verifyingPayment,
    required Future<void> Function() applyCoupon,
    required Future<void> Function() startPayment,
    required VoidCallback invalidateCoupon,
  }) : _couponController = couponController,
       _couponResult = couponResult,
       _applyingCoupon = applyingCoupon,
       _creatingOrder = creatingOrder,
       _verifyingPayment = verifyingPayment,
       _applyCoupon = applyCoupon,
       _startPayment = startPayment,
       _invalidateCoupon = invalidateCoupon;

  Widget couponCard(DashboardService service) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: primaryGreen.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.confirmation_number_rounded,
                  color: Color(0xFFAD8300),
                  size: 23,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Have a Coupon?',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Apply your coupon to get a discount.',
                      style: TextStyle(color: textGrey, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponController,
                  textCapitalization: TextCapitalization.characters,
                  enabled: !_applyingCoupon && _couponResult == null,
                  onChanged: (_) {
                    if (_couponResult != null) {
                      _invalidateCoupon();
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter coupon code',
                    hintStyle: const TextStyle(color: textGrey, fontSize: 12),
                    filled: true,
                    fillColor: background,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5ECE7)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: primaryGreen),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 9),

              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _applyingCoupon || _couponResult != null
                      ? null
                      : _applyCoupon,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: primaryGreen.withValues(
                      alpha: 0.45,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _applyingCoupon
                      ? const SizedBox(
                          height: 19,
                          width: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Apply',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ),
            ],
          ),

          if (_couponResult != null) ...[
            const SizedBox(height: 20),
            _buildPriceSummary(service, _couponResult!),
          ],

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _creatingOrder || _verifyingPayment
                  ? null
                  : _startPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                disabledBackgroundColor: primaryGreen.withValues(alpha: 0.5),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: _creatingOrder || _verifyingPayment
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 19,
                          width: 19,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text('Please wait...'),
                      ],
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock_rounded, size: 17),
                        SizedBox(width: 9),
                        Text(
                          'Proceed to Payment',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSummary(
    DashboardService service,
    CouponApplyResult result,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF5EF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: primaryGreen.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: primaryGreen,
                size: 19,
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Coupon Applied Successfully',
                  style: TextStyle(
                    color: primaryGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          _priceRow('Original Price', service.formattedPrice),

          const SizedBox(height: 11),

          _priceRow(
            'Coupon Discount',
            '- ₹${result.discount.toStringAsFixed(2)}',
            valueColor: primaryGreen,
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 13),
            child: Divider(color: Color(0xFFD5E8DC), height: 1),
          ),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Final Amount',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '₹${result.finalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: primaryGreen,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String title, String amount, {Color valueColor = textDark}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: textGrey, fontSize: 12),
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            color: valueColor,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
