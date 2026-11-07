import 'package:bodmas_education/profile/dashboard/screen/payment_history_screen.dart';
import 'package:bodmas_education/profile/models/dashboard_service_model.dart';
import 'package:bodmas_education/profile/models/student_payment_model.dart';
import 'package:bodmas_education/services/student_dashboard_service.dart';
import 'package:bodmas_education/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class StudentServiceDetailScreen extends StatefulWidget {
  final String slug;

  const StudentServiceDetailScreen({super.key, required this.slug});

  @override
  State<StudentServiceDetailScreen> createState() =>
      _StudentServiceDetailScreenState();
}

class _StudentServiceDetailScreenState
    extends State<StudentServiceDetailScreen> {
  static const Color primaryGreen = Color(0xFF0B6E5D);
  static const Color gold = Color(0xFFF2C14E);
  static const Color background = Color(0xFFF7F9F7);
  static const Color textDark = Color(0xFF263238);
  static const Color textGrey = Color(0xFF78909C);

  late Future<StudentServiceDetail> _detailFuture;

  final TextEditingController _couponController = TextEditingController();

  StudentServiceDetail? _detail;
  CouponApplyResult? _couponResult;

  bool _applyingCoupon = false;

  @override
  void initState() {
    super.initState();

    _razorpay = Razorpay();

    _razorpay.on(
      Razorpay.EVENT_PAYMENT_SUCCESS,
      _handlePaymentSuccess,
    );

    _razorpay.on(
      Razorpay.EVENT_PAYMENT_ERROR,
      _handlePaymentError,
    );

    _razorpay.on(
      Razorpay.EVENT_EXTERNAL_WALLET,
      _handleExternalWallet,
    );

    _loadDetails();
  }

  void _loadDetails() {
    _detailFuture = StudentDashboardService.getServiceDetails(widget.slug);
  }

  @override
  void dispose() {
    _razorpay.clear();
    _couponController.dispose();
    super.dispose();
  }



  // --------------------------------------------------
  // APPLY COUPON
  // --------------------------------------------------

  Future<void> _applyCoupon() async {
    final couponCode = _couponController.text.trim();

    if (couponCode.isEmpty) {
      AppSnackBar.show(
        context,
        message: 'Please enter coupon code.',
        type: SnackBarType.warning,
      );
      return;
    }

    if (_detail == null) return;

    setState(() {
      _applyingCoupon = true;
      _couponResult = null;
    });

    try {
      // Actual ID comes from GET service details response.
      final result = await StudentDashboardService.applyCoupon(
        serviceId: _detail!.service.id,
        couponCode: couponCode,
      );

      if (!mounted) return;

      setState(() {
        _couponResult = result;
      });
      AppSnackBar.show(
        context,
        message: 'Coupon applied successfully!',
        type: SnackBarType.success,
      );

    } catch (e) {
      if (!mounted) return;

      setState(() {
        _couponResult = null;
      });
      AppSnackBar.show(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
        type: SnackBarType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _applyingCoupon = false;
        });
      }
    }
  }
  late Razorpay _razorpay;

  bool _creatingOrder = false;
  bool _verifyingPayment = false;

  CreatePaymentOrder? _activeOrder;

  Future<void> _startPayment() async {
    if (_detail == null || _creatingOrder || _verifyingPayment) {
      return;
    }

    setState(() => _creatingOrder = true);

    try {
      final service = _detail!.service;

      final order = await StudentDashboardService.createPaymentOrder(
        serviceId: service.id,
        couponCode: _couponResult != null
            ? _couponController.text.trim()
            : null,
      );

      if (!mounted) return;

      if (order.orderId.isEmpty ||
          order.razorpayKey.isEmpty ||
          order.amount <= 0) {
        throw Exception('Invalid payment order details.');
      }

      _activeOrder = order;

      final options = {
        'key': order.razorpayKey,
        'amount': order.amount,
        'currency': order.currency,
        'order_id': order.orderId,
        'name': 'Bodmas Education',
        'description': order.serviceName,
        'theme': {
          'color': '#0B6E5D',
        },
      };

      setState(() => _creatingOrder = false);

      _razorpay.open(options);
    } catch (e) {
      if (!mounted) return;

      setState(() => _creatingOrder = false);
      AppSnackBar.show(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
        type: SnackBarType.error,
      );

    }
  }



  Future<void> _handlePaymentSuccess(
      PaymentSuccessResponse response,
      ) async {
    if (_activeOrder == null) return;

    if (response.paymentId == null ||
        response.signature == null) {
      AppSnackBar.show(
        context,
        message: 'Payment details are incomplete.',
        type: SnackBarType.warning,
      );
      return;
    }

    setState(() => _verifyingPayment = true);

    try {
      final verified = await StudentDashboardService.verifyPayment(
        serviceId: _activeOrder!.serviceId,
        razorpayOrderId:
        response.orderId ?? _activeOrder!.orderId,
        razorpayPaymentId: response.paymentId!,
        razorpaySignature: response.signature!,
      );

      if (!mounted) return;

      if (verified) {

        AppSnackBar.show(
          context,
          message: 'Payment verified successfully!',
          type: SnackBarType.success,
        );


        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const PaymentHistoryScreen(),
          ),
              (route) => route.isFirst,
        );
      }
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        message: 'Payment verification failed: ${e.toString().replaceFirst('Exception: ', '')}',
        type: SnackBarType.error,
      );

    } finally {
      if (mounted) {
        setState(() => _verifyingPayment = false);
      }
    }
  }

  void _handlePaymentError(
      PaymentFailureResponse response,
      ) {
    if (!mounted) return;
    AppSnackBar.show(
      context,
      message: response.message ?? 'Payment was cancelled or failed.',
      type: SnackBarType.error,
    );
  }

  void _handleExternalWallet(
      ExternalWalletResponse response,
      ) {
    if (!mounted) return;
    AppSnackBar.show(
      context,
      message: 'External wallet selected: ${response.walletName ?? 'Wallet'}',
      type: SnackBarType.info,
    );

  }


  // --------------------------------------------------
  // MAIN SCREEN
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(title: const Text('Service Details')),
      body: SafeArea(
        child: FutureBuilder<StudentServiceDetail>(
          future: _detailFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: primaryGreen),
              );
            }

            if (snapshot.hasError) {
              return _buildError(snapshot.error.toString());
            }

            if (!snapshot.hasData) {
              return _buildError('Unable to load service details.');
            }

            _detail = snapshot.data!;

            return _buildContent(_detail!);
          },
        ),
      ),
    );
  }

  // --------------------------------------------------
  // CONTENT
  // --------------------------------------------------

  Widget _buildContent(StudentServiceDetail detail) {
    final service = detail.service;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildServiceCard(service),

          const SizedBox(height: 20),

          _buildCouponCard(service),

          if (detail.packages.isNotEmpty) ...[
            const SizedBox(height: 22),
            _buildDynamicSection(
              title: 'Available Packages',
              icon: Icons.inventory_2_outlined,
              items: detail.packages,
            ),
          ],

          if (detail.notices.isNotEmpty) ...[
            const SizedBox(height: 20),
            _buildDynamicSection(
              title: 'Important Notices',
              icon: Icons.notifications_active_outlined,
              items: detail.notices,
            ),
          ],

          if (detail.consultations.isNotEmpty) ...[
            const SizedBox(height: 20),
            _buildDynamicSection(
              title: 'Consultations',
              icon: Icons.support_agent_rounded,
              items: detail.consultations,
            ),
          ],

          if (detail.cutoffDocuments.isNotEmpty) ...[
            const SizedBox(height: 20),
            _buildDynamicSection(
              title: 'Cut-Off Documents',
              icon: Icons.description_outlined,
              items: detail.cutoffDocuments,
            ),
          ],

          if (detail.remainingMeetings > 0) ...[
            const SizedBox(height: 16),
            _buildRemainingMeetings(detail.remainingMeetings),
          ],

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SERVICE INFORMATION
  // --------------------------------------------------

  Widget _buildServiceCard(DashboardService service) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryGreen, Color(0xFF388E68)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withValues(alpha: 0.16),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: gold,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  service.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          if (service.description?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 16),
            Text(
              service.description!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Service Price',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  service.formattedPrice,
                  style: const TextStyle(
                    color: gold,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),

          if (service.serviceType?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            Text(
              'Service Type: ${service.serviceType}',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  // --------------------------------------------------
  // COUPON SECTION
  // --------------------------------------------------

  Widget _buildCouponCard(DashboardService service) {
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
                      setState(() {
                        _couponResult = null;
                      });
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

  // --------------------------------------------------
  // UPDATED PRICE SUMMARY
  // --------------------------------------------------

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

  // --------------------------------------------------
  // DYNAMIC API DATA SECTIONS
  // --------------------------------------------------

  Widget _buildDynamicSection({
    required String title,
    required IconData icon,
    required List<dynamic> items,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: primaryGreen, size: 21),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  color: textDark,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.circle, size: 6, color: gold),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _displayItem(item),
                      style: const TextStyle(
                        color: textGrey,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _displayItem(dynamic item) {
    if (item is Map) {
      final preferredKeys = [
        'title',
        'name',
        'message',
        'description',
        'notice',
      ];

      for (final key in preferredKeys) {
        final value = item[key];

        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString();
        }
      }

      return item.entries
          .map((entry) => '${entry.key}: ${entry.value ?? '-'}')
          .join('\n');
    }

    return item.toString();
  }

  // --------------------------------------------------
  // REMAINING MEETINGS
  // --------------------------------------------------

  Widget _buildRemainingMeetings(int count) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.video_call_rounded, color: primaryGreen, size: 25),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              'Remaining Meetings',
              style: const TextStyle(
                color: textDark,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '$count',
            style: const TextStyle(
              color: primaryGreen,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // ERROR STATE
  // --------------------------------------------------

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.redAccent,
              size: 50,
            ),
            const SizedBox(height: 15),
            const Text(
              'Unable to Load Service',
              style: TextStyle(
                color: textDark,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center,
              style: const TextStyle(color: textGrey, fontSize: 12),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () {
                setState(_loadDetails);
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
