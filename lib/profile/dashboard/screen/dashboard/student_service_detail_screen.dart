import 'package:bodmas_education/pdf_viewer_screen.dart';
import 'package:bodmas_education/profile/dashboard/meeting/dashboard_meeting_service.dart';
import 'package:bodmas_education/profile/models/dashboard_service_model.dart';
import 'package:bodmas_education/profile/models/student_payment_model.dart';
import 'package:bodmas_education/services/student_dashboard_service.dart';
import 'package:bodmas_education/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'student_service_detail_features/common_ui.dart';
import 'student_service_detail_features/service_content.dart';
import 'student_service_detail_features/service_theme.dart';

// Original public API and navigation name remain unchanged.
class StudentServiceDetailScreen extends StatefulWidget {
  final String slug;

  const StudentServiceDetailScreen({super.key, required this.slug});

  @override
  State<StudentServiceDetailScreen> createState() =>
      _StudentServiceDetailScreenState();
}

class _StudentServiceDetailScreenState extends State<StudentServiceDetailScreen> {
  // Same state as original; only the view widgets are imported modules.
  late Future<StudentServiceDetail> _detailFuture;
  final TextEditingController _couponController = TextEditingController();

  StudentServiceDetail? _detail;
  CouponApplyResult? _couponResult;
  Map<int, String> _courseNames = {};
  late Razorpay _razorpay;

  bool _applyingCoupon = false;
  bool _creatingOrder = false;
  bool _verifyingPayment = false;
  CreatePaymentOrder? _activeOrder;

  @override
  void initState() {
    super.initState();

    _razorpay = Razorpay();

    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);

    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);

    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    _loadDetails();
    if (widget.slug == 'video-meeting-with-ashok-sir') {
      _loadMeetingCourseNames();
    }
  }

  void _loadDetails() {
    _detailFuture = StudentDashboardService.getServiceDetails(widget.slug);
  }

  Future<void> _refreshServiceDetail() async {
    if (!mounted) return;

    setState(() {
      _loadDetails();
    });

    try {
      final updatedDetail = await _detailFuture;

      if (!mounted) return;

      setState(() {
        _detail = updatedDetail;
      });
    } catch (e) {
      debugPrint('SERVICE DETAIL REFRESH ERROR: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    _razorpay.clear();
    _couponController.dispose();
    super.dispose();
  }

  dynamic _read(dynamic object, String key) {
    if (object == null) return null;

    try {
      if (object is Map) {
        return object[key];
      }

      switch (key) {
        case 'hasAccess':
          return object.hasAccess;
        case 'access':
          return object.access;
        case 'studentService':
          return object.studentService;
        case 'status':
          return object.status;
        case 'has_access':
          return object.has_access;
        case 'slug':
          return object.slug;
        case 'data':
          return object.data;
        default:
          return null;
      }
    } catch (_) {
      return null;
    }
  }

  bool _toBool(dynamic value) {
    if (value == true || value == 1) return true;

    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }

    return false;
  }

  bool _checkAccess(StudentServiceDetail detail) {
    // Access is parsed from data.hasAccess, data.access.has_access,
    // and data.studentService.status in StudentServiceDetail.fromJson().
    return detail.hasAccess;
  }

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

    // Never apply coupon to an unlocked service.
    if (_checkAccess(_detail!)) return;

    setState(() {
      _applyingCoupon = true;
      _couponResult = null;
    });

    try {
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

  Future<void> _startPayment() async {
    if (_detail == null || _creatingOrder || _verifyingPayment) {
      return;
    }

    // Prevent duplicate payment for unlocked services.
    if (_checkAccess(_detail!)) {
      AppSnackBar.show(
        context,
        message: 'This service is already unlocked.',
        type: SnackBarType.success,
      );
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
        'theme': {'color': '#0B6E5D'},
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

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (_activeOrder == null) return;

    if (response.paymentId == null || response.signature == null) {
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
        razorpayOrderId: response.orderId ?? _activeOrder!.orderId,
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

        // Reload service detail so the backend's unlocked access is reflected
        // immediately and the coupon/payment section disappears.
        setState(() {
          _couponResult = null;
          _couponController.clear();
          _loadDetails();
        });
        try {
          await _detailFuture;
          if (mounted) {
            setState(() {});
          }
        } catch (_) {
          // Keep the verified-payment message; pull-to-refresh can retry.
        }
      }
    } catch (e) {
      if (!mounted) return;

      AppSnackBar.show(
        context,
        message:
            'Payment verification failed: ${e.toString().replaceFirst('Exception: ', '')}',
        type: SnackBarType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _verifyingPayment = false);
      }
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (!mounted) return;

    AppSnackBar.show(
      context,
      message: response.message ?? 'Payment was cancelled or failed.',
      type: SnackBarType.error,
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (!mounted) return;

    AppSnackBar.show(
      context,
      message: 'External wallet selected: ${response.walletName ?? 'Wallet'}',
      type: SnackBarType.info,
    );
  }

  Future<void> _loadMeetingCourseNames() async {
    try {
      final result = await DashboardMeetingService.getAvailability(
        date: DateTime.now(),
      );

      if (!mounted) return;

      setState(() {
        _courseNames = {
          for (final course in result.courses)
            course.id: course.name,
        };
      });
    } catch (e) {
      debugPrint('COURSE NAME LOAD ERROR: $e');
    }
  }

  Future<void> _openServiceUrl(
      String url, {
        String title = 'Document',
      }) async {
    final cleanUrl = url.trim();

    if (cleanUrl.isEmpty) {
      AppSnackBar.show(
        context,
        message: 'URL is not available.',
        type: SnackBarType.warning,
      );
      return;
    }

    final uri = Uri.tryParse(cleanUrl);

    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      AppSnackBar.show(
        context,
        message: 'Invalid URL.',
        type: SnackBarType.error,
      );
      return;
    }

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        AppSnackBar.show(
          context,
          message: 'Unable to open URL.',
          type: SnackBarType.error,
        );
      }
    } catch (e) {
      debugPrint('OPEN SERVICE URL ERROR: $e');

      if (mounted) {
        AppSnackBar.show(
          context,
          message: 'Unable to open document.',
          type: SnackBarType.error,
        );
      }
    }
  }

  Widget _buildContent(StudentServiceDetail detail) {
    return ServiceContent(
      detail: detail,
      serviceSlug: widget.slug,
      onRefresh: _refreshServiceDetail,
      couponController: _couponController,
      couponResult: _couponResult,
      applyingCoupon: _applyingCoupon,
      creatingOrder: _creatingOrder,
      verifyingPayment: _verifyingPayment,
      invalidateCoupon: () => setState(() => _couponResult = null),
      applyCoupon: _applyCoupon,
      startPayment: _startPayment,
      openServiceUrl: _openServiceUrl,
      courseNames: _courseNames,
      isMounted: () => mounted,
    );
  }

  Widget _buildError(String error) {
    return ServiceUi.error(error, onRetry: () => setState(_loadDetails));
  }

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
}
