import 'package:bodmas_education/services/student_dashboard_service.dart';
import 'package:bodmas_education/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/student_payment_model.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  static const Color primaryGreen = Color(0xFF0B6E5D);
  static const Color gold = Color(0xFFF2C14E);
  static const Color background = Color(0xFFF7F9F7);
  static const Color textDark = Color(0xFF263238);
  static const Color textGrey = Color(0xFF78909C);

  final ScrollController _scrollController = ScrollController();

  List<PaymentHistoryItem> _payments = [];

  bool _loading = true;
  bool _loadingMore = false;

  String? _error;

  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _loadPayments();

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // LOAD PAYMENT HISTORY
  // --------------------------------------------------

  Future<void> _loadPayments({bool refresh = false}) async {
    if (_loadingMore) return;

    if (refresh) {
      setState(() {
        _currentPage = 1;
        _lastPage = 1;
        _loading = true;
        _error = null;
      });
    } else {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final response = await StudentDashboardService.getPaymentHistory(page: 1);

      if (!mounted) return;

      setState(() {
        _payments = response.payments;
        _currentPage = response.currentPage;
        _lastPage = response.lastPage;
        _total = response.total;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loading || _currentPage >= _lastPage) {
      return;
    }

    setState(() => _loadingMore = true);

    try {
      final response = await StudentDashboardService.getPaymentHistory(
        page: _currentPage + 1,
      );

      if (!mounted) return;

      setState(() {
        _payments.addAll(response.payments);
        _currentPage = response.currentPage;
        _lastPage = response.lastPage;
        _total = response.total;
      });
    } catch (e) {
      if (mounted) {
        AppSnackBar.show(
          context,
          message: e.toString().replaceFirst('Exception: ', ''),
          type: SnackBarType.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loadingMore = false);
      }
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 250) {
      _loadMore();
    }
  }

  // --------------------------------------------------
  // HELPERS
  // --------------------------------------------------

  int get _paidCount => _payments.where((p) {
    return p.paymentStatus.toLowerCase() == 'paid' ||
        p.paymentStatus.toLowerCase() == 'success' ||
        p.paymentStatus.toLowerCase() == 'completed';
  }).length;

  int get _pendingCount => _payments.where((p) {
    return p.paymentStatus.toLowerCase() == 'pending';
  }).length;

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'success':
      case 'completed':
        return const Color(0xFF388E3C);

      case 'pending':
      case 'processing':
        return const Color(0xFFAD8300);

      case 'failed':
      case 'failure':
      case 'cancelled':
        return Colors.redAccent;

      default:
        return textGrey;
    }
  }

  Color _statusBackground(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'success':
      case 'completed':
        return const Color(0xFFE8F5E9);

      case 'pending':
      case 'processing':
        return const Color(0xFFFFF5DA);

      case 'failed':
      case 'failure':
      case 'cancelled':
        return const Color(0xFFFFEBEE);

      default:
        return const Color(0xFFECEFF1);
    }
  }

  String _currency(double amount, String currency) {
    return '${currency.toUpperCase() == 'INR' ? '₹' : currency + ' '}${amount.toStringAsFixed(2)}';
  }

  String _formatDate(String? date) {
    if (date == null || date.isEmpty) return '-';

    try {
      final parsed = DateTime.parse(date).toLocal();

      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];

      return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
    } catch (_) {
      return date;
    }
  }

  // --------------------------------------------------
  // MAIN SCREEN
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(title: const Text('Payment History')),
      body: _loading && _payments.isEmpty
          ? const Center(child: CircularProgressIndicator(color: primaryGreen))
          : _error != null && _payments.isEmpty
          ? _buildError()
          : RefreshIndicator(
              color: primaryGreen,
              onRefresh: () => _loadPayments(refresh: true),
              child: ListView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 30),
                children: [
                  _buildHeader(),

                  const SizedBox(height: 22),

                  _buildSectionTitle(),

                  const SizedBox(height: 13),

                  if (_payments.isEmpty)
                    _buildEmptyState()
                  else
                    ..._payments.map(
                      (payment) => Padding(
                        padding: const EdgeInsets.only(bottom: 13),
                        child: _PaymentCard(
                          payment: payment,
                          currency: _currency,
                          formatDate: _formatDate,
                          statusColor: _statusColor,
                          statusBackground: _statusBackground,
                        ),
                      ),
                    ),

                  if (_loadingMore)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: CircularProgressIndicator(color: primaryGreen),
                      ),
                    ),

                  if (!_loadingMore && _currentPage < _lastPage)
                    Center(
                      child: TextButton(
                        onPressed: _loadMore,
                        child: const Text(
                          'Load More Payments',
                          style: TextStyle(
                            color: primaryGreen,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),

                  if (_payments.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Showing ${_payments.length} of $_total transactions',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: textGrey, fontSize: 11),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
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
          const Row(
            children: [
              Icon(Icons.account_balance_wallet_rounded, color: gold, size: 25),
              SizedBox(width: 9),
              Text(
                'My Transactions',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            'Track all your service payments in one place.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              _headerStat('Transactions', _total, Icons.receipt_long_rounded),
              const SizedBox(width: 12),
              _headerStat('Successful', _paidCount, Icons.check_circle_rounded),
              const SizedBox(width: 12),
              _headerStat('Pending', _pendingCount, Icons.schedule_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerStat(String title, int value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: gold, size: 19),
            const SizedBox(height: 7),
            Text(
              '$value',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // SECTION TITLE
  // --------------------------------------------------

  Widget _buildSectionTitle() {
    return Row(
      children: [
        Container(
          height: 31,
          width: 4,
          decoration: BoxDecoration(
            color: gold,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            'Recent Transactions',
            style: TextStyle(
              color: textDark,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          '$_total Records',
          style: const TextStyle(
            color: textGrey,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // EMPTY STATE
  // --------------------------------------------------

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(Icons.receipt_long_outlined, color: textGrey, size: 48),
          SizedBox(height: 13),
          Text(
            'No Payments Found',
            style: TextStyle(
              color: textDark,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Your transactions will appear here.',
            style: TextStyle(color: textGrey, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // ERROR STATE
  // --------------------------------------------------

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.redAccent,
              size: 48,
            ),
            const SizedBox(height: 15),
            const Text(
              'Unable to Load Payments',
              style: TextStyle(
                color: textDark,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: textGrey, fontSize: 12),
            ),
            const SizedBox(height: 17),
            ElevatedButton.icon(
              onPressed: () => _loadPayments(refresh: true),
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

// ==================================================
// PAYMENT CARD
// ==================================================

class _PaymentCard extends StatelessWidget {
  final PaymentHistoryItem payment;

  final String Function(double, String) currency;
  final String Function(String?) formatDate;
  final Color Function(String) statusColor;
  final Color Function(String) statusBackground;

  const _PaymentCard({
    required this.payment,
    required this.currency,
    required this.formatDate,
    required this.statusColor,
    required this.statusBackground,
  });

  static const Color primaryGreen = Color(0xFF0B6E5D);
  static const Color textDark = Color(0xFF263238);
  static const Color textGrey = Color(0xFF78909C);

  @override
  Widget build(BuildContext context) {
    final status = payment.paymentStatus;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6ECE7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 45,
                width: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: primaryGreen,
                  size: 23,
                ),
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textDark,
                        fontSize: 13,
                        height: 1.35,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      formatDate(payment.transactionDate ?? payment.createdAt),
                      style: const TextStyle(color: textGrey, fontSize: 10),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 6),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBackground(status),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor(status),
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          const Divider(height: 1, color: Color(0xFFEDF1ED)),

          const SizedBox(height: 14),

          _infoRow('Payment Mode', payment.paymentType),

          _infoRow('Payment Platform', payment.paymentMethod ?? '-'),

          _infoRow('Package', payment.packageType),

          _infoRow('Base Amount', currency(payment.price, payment.currency)),

          _infoRow(
            'GST (${payment.gst.toStringAsFixed(0)}%)',
            currency(payment.gstAmount, payment.currency),
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total Amount',
                    style: TextStyle(
                      color: Color(0xFF6D5A00),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  currency(payment.amount, payment.currency),
                  style: const TextStyle(
                    color: primaryGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),

          if (payment.orderId?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Order ID',
                    style: TextStyle(color: textGrey, fontSize: 10),
                  ),
                ),
                Flexible(
                  child: Text(
                    payment.orderId!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: textDark,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: payment.orderId!));

                    AppSnackBar.show(
                      context,
                      message: 'Order ID copied.',
                      type: SnackBarType.info,
                    );
                  },
                  child: const Icon(
                    Icons.copy_rounded,
                    size: 15,
                    color: primaryGreen,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: textGrey, fontSize: 11),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: textDark,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
