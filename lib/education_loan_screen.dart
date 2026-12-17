import 'package:bodmas_education/widgets/customwebview_screen.dart';
import 'package:flutter/material.dart';

import 'notification/notification_screen.dart';

// Original palette. No replacement brand colors or external UI packages.
class _LoanColors {
  static const background = Color(0xFFF8FAF9);
  static const teal = Color(0xFF0F766E);
  static const gold = Color(0xFFD4A017);
  static const bronze = Color(0xFFB7791F);
  static const blue = Color(0xFF0F4C81);
  static const purple = Color(0xFF7C3AED);
  static const cyan = Color(0xFF0891B2);
  static const heading = Color(0xFF0F172A);
  static const mint = Color(0xFFE8F5F3);
}

class _LoanItem {
  const _LoanItem(this.icon, this.color, this.title, this.description);

  final IconData icon;
  final Color color;
  final String title;
  final String description;
}

// Original wording and the color assigned to each item are retained.
const _benefits = <_LoanItem>[
  _LoanItem(
    Icons.school,
    _LoanColors.teal,
    'Access to Quality Education',
    'High tuition fees at top institutions and study abroad programs may not be affordable for every family. '
        'Education loans help students pursue them based on merit and career goals, not just affordability.',
  ),
  _LoanItem(
    Icons.attach_money,
    _LoanColors.gold,
    'Financial Flexibility for Families',
    'Paying higher education costs upfront can strain a family\u2019s finances. Education loans spread the cost over '
        'time, helping avoid selling assets or using savings.',
  ),
  _LoanItem(
    Icons.trending_up,
    _LoanColors.bronze,
    'Investing in Your Future',
    'Education loans are an investment that help students gain skills, qualifications, and better career opportunities.',
  ),
  _LoanItem(
    Icons.public,
    _LoanColors.blue,
    'Supports Higher Studies Abroad',
    'Studying abroad can be expensive due to tuition and living costs. Education loans make it possible by '
        'supporting international education and better career opportunities.',
  ),
];

const _loanTypes = <_LoanItem>[
  _LoanItem(Icons.lock, _LoanColors.teal, 'Secured Loan',
      'Low interest with collateral support'),
  _LoanItem(Icons.account_balance_wallet, _LoanColors.gold, 'Unsecured Loan',
      'No collateral needed'),
  _LoanItem(Icons.flight_takeoff, _LoanColors.bronze, 'Study Abroad',
      'Travel + tuition coverage'),
  _LoanItem(Icons.account_balance, _LoanColors.blue, 'Govt Loan',
      'Subsidized education support'),
  _LoanItem(Icons.school, _LoanColors.purple, 'Skill Loan',
      'Professional course funding'),
  _LoanItem(Icons.add_circle, _LoanColors.cyan, 'Top-Up Loan',
      'Extra financial support'),
];

const _stages = <_LoanItem>[
  _LoanItem(Icons.menu_book_rounded, _LoanColors.teal, 'Study Period',
      'Course duration with partial EMI'),
  _LoanItem(Icons.hourglass_bottom_rounded, _LoanColors.gold, 'Grace Period',
      '6-12 months after course completion'),
  _LoanItem(Icons.credit_card, _LoanColors.bronze, 'Repayment',
      'EMI repayment for 5-15 years'),
];

class EducationLoanScreen extends StatefulWidget {
  const EducationLoanScreen({super.key});

  final String imageUrl =
      'https://bodmaseducation.com/storage/uploads/1758259268_Importance%20of%20Education%20Loans.png';

  @override
  State<EducationLoanScreen> createState() => _EducationLoanScreenState();
}

class _EducationLoanScreenState extends State<EducationLoanScreen> {
  final _scrollController = ScrollController();
  final _typesKey = GlobalKey();
  final _durationKey = GlobalKey();
  final _interestKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _jumpTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;

    Scrollable.ensureVisible(
      target,
      alignment: 0.025,
      duration: MediaQuery.of(context).disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
    );
  }

  void _openDetails() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CustomWebViewScreen(
          url: 'https://bodmaseducation.com/services/education-loan-scholarship',
          title: 'Education Loan & Scholarship',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleHeight = MediaQuery.textScalerOf(context).scale(18);

    return Scaffold(
      backgroundColor: _LoanColors.background,
      appBar: AppBar(
        // Inherit the existing app's AppBar colors; do not override its theme.
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: (titleHeight * 2.5 + 16).clamp(64, 190).toDouble(),
        titleSpacing: 16,
        title: const Text(
          'Education Loan & scholarship',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 18, height: 1.2, fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: IconButton(
              tooltip: 'Notifications',
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final sidePadding = constraints.maxWidth >= 700 ? 28.0 : 16.0;

            return Scrollbar(
              controller: _scrollController,
              child: SingleChildScrollView(
                key: const PageStorageKey<String>('education-loan-scroll'),
                controller: _scrollController,
                padding: EdgeInsets.fromLTRB(sidePadding, 12, sidePadding, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HeroCard(imageUrl: widget.imageUrl),
                        const SizedBox(height: 16),
                        _QuickNavigation(
                          onTypes: () => _jumpTo(_typesKey),
                          onDuration: () => _jumpTo(_durationKey),
                          onInterest: () => _jumpTo(_interestKey),
                        ),
                        const SizedBox(height: 22),
                        _AdaptiveCards(
                          minWidth: 310,
                          maxColumns: 2,
                          children: [
                            for (var i = 0; i < _benefits.length; i++)
                              _BenefitCard(item: _benefits[i], index: i + 1),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _ReadMoreButton(onPressed: _openDetails),
                        _SectionHeading(
                          key: _typesKey,
                          number: '01',
                          title: 'Types of Education Loans',
                        ),
                        _AdaptiveCards(
                          minWidth: 146,
                          maxColumns: 3,
                          children: [
                            for (var i = 0; i < _loanTypes.length; i++)
                              LoanTypeCard(
                                icon: _loanTypes[i].icon,
                                color: _loanTypes[i].color,
                                title: _loanTypes[i].title,
                                subtitle: _loanTypes[i].description,
                                number: '${i + 1}'.padLeft(2, '0'),
                              ),
                          ],
                        ),
                        _SectionHeading(
                          key: _durationKey,
                          number: '02',
                          title: 'Duration of Education Loans',
                          subtitle:
                          'Loan duration includes study period, moratorium and repayment tenure.',
                        ),
                        const _LoanTimeline(),
                        const _SectionHeading(
                          number: '03',
                          title: 'Factors Affecting Duration',
                        ),
                        const _AdaptiveCards(
                          minWidth: 138,
                          maxColumns: 4,
                          children: [
                            FactorCard(
                              color: _LoanColors.teal,
                              icon: Icons.attach_money,
                              title: 'Loan Amount',
                            ),
                            FactorCard(
                              color: _LoanColors.gold,
                              icon: Icons.school,
                              title: 'Course Type',
                            ),
                            FactorCard(
                              color: _LoanColors.bronze,
                              icon: Icons.account_balance,
                              title: 'Bank Policies',
                            ),
                            FactorCard(
                              color: _LoanColors.blue,
                              icon: Icons.bar_chart,
                              title: 'Income Potential',
                            ),
                          ],
                        ),
                        _SectionHeading(
                          key: _interestKey,
                          number: '04',
                          title: 'Interest of Education Loans',
                          subtitle:
                          'Education loans offer fixed and floating interest rates.',
                        ),
                        const _AdaptiveCards(
                          minWidth: 290,
                          maxColumns: 2,
                          children: [
                            InterestCard(
                              color: _LoanColors.teal,
                              icon: Icons.push_pin,
                              title: 'Fixed Interest',
                              subtitle: 'Stable EMI throughout tenure',
                              floating: false,
                            ),
                            InterestCard(
                              color: _LoanColors.gold,
                              icon: Icons.show_chart,
                              title: 'Floating Interest',
                              subtitle: 'Rates change with market trends',
                              floating: true,
                            ),
                          ],
                        ),
                        const _SectionHeading(
                          number: '05',
                          title: 'Factors Affecting Interest',
                        ),
                        const _AdaptiveCards(
                          minWidth: 138,
                          maxColumns: 4,
                          children: [
                            SmallInterestCard(icon: Icons.lock, title: 'Loan Type'),
                            SmallInterestCard(icon: Icons.home, title: 'Collateral'),
                            SmallInterestCard(icon: Icons.people, title: 'Co-Applicant'),
                            SmallInterestCard(icon: Icons.school, title: 'Institution'),
                          ],
                        ),
                        const SizedBox(height: 22),
                        _ReadMoreButton(onPressed: _openDetails),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Content-sized rows, not fixed-aspect-ratio grids. Text is allowed to wrap.
// IntrinsicHeight is only used for these small groups of static cards.
// Do not put a LayoutBuilder or scrollable inside an individual grid card.
class _AdaptiveCards extends StatelessWidget {
  const _AdaptiveCards({
    required this.children,
    required this.minWidth,
    required this.maxColumns,
  });

  final List<Widget> children;
  final double minWidth;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 14.0;
        final scale = (MediaQuery.textScalerOf(context).scale(16) / 16)
            .clamp(1.0, 3.0)
            .toDouble();
        final columns = ((constraints.maxWidth + gap) / (minWidth * scale + gap))
            .floor()
            .clamp(1, maxColumns)
            .toInt();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var start = 0; start < children.length; start += columns)
              Padding(
                padding: EdgeInsets.only(top: start == 0 ? 0 : gap),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var column = 0; column < columns; column++) ...[
                        if (column != 0) const SizedBox(width: gap),
                        Expanded(
                          child: start + column < children.length
                              ? children[start + column]
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CardFrame extends StatelessWidget {
  const _CardFrame({
    required this.child,
    this.accent = _LoanColors.teal,
    this.padding = const EdgeInsets.all(20),
    this.radius = 24,
    this.ornament = false,
  });

  final Widget child;
  final Color accent;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool ornament;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: accent.withValues(alpha: 0.13)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 1),
        child: CustomPaint(
          painter: ornament ? _CornerPainter(color: accent) : null,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.color, this.size = 50});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(color: color.withValues(alpha: 0.07)),
      ),
      child: Icon(icon, size: size * 0.5, color: color),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final illustration = ClipRRect(
      borderRadius: BorderRadius.circular(19),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: _LoanColors.mint,
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
            semanticLabel: 'Importance of Education Loans',
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              final total = progress.expectedTotalBytes;
              return Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: _LoanColors.teal,
                    value: total != null && total > 0
                        ? progress.cumulativeBytesLoaded / total
                        : null,
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Semantics(
                  label: 'Education loan image unavailable',
                  child: const Icon(Icons.school_outlined, size: 62, color: _LoanColors.teal),
                ),
              );
            },
          ),
        ),
      ),
    );

    final introduction = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _AccentRule(),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: const Text(
            'Importance of Education Loans',
            style: TextStyle(
              color: _LoanColors.teal,
              fontSize: 28,
              height: 1.22,
              letterSpacing: -0.55,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Education loans are very important, especially for students desiring to pursue higher education, professional courses, or studies abroad. They can be a real game-changer for many families and students, bridging any gap between financial constraints and academic aspirations.',
          style: TextStyle(fontSize: 15, height: 1.7, color: Colors.black87),
        ),
      ],
    );

    return _CardFrame(
      padding: const EdgeInsets.all(16),
      radius: 28,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 780 &&
              MediaQuery.textScalerOf(context).scale(16) <= 22.4;
          if (wide) {
            return Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(flex: 11, child: illustration),
                  const SizedBox(width: 30),
                  Expanded(flex: 10, child: introduction),
                ],
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              illustration,
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 24, 6, 8),
                child: introduction,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AccentRule extends StatelessWidget {
  const _AccentRule();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        children: [
          Container(
            height: 4,
            width: 38,
            decoration: BoxDecoration(
              color: _LoanColors.teal,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 5),
          Container(
            height: 4,
            width: 12,
            decoration: BoxDecoration(
              color: _LoanColors.gold,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickNavigation extends StatelessWidget {
  const _QuickNavigation({
    required this.onTypes,
    required this.onDuration,
    required this.onInterest,
  });

  final VoidCallback onTypes;
  final VoidCallback onDuration;
  final VoidCallback onInterest;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _JumpButton(icon: Icons.grid_view_rounded, text: 'Loan Types', onPressed: onTypes),
        _JumpButton(icon: Icons.schedule_rounded, text: 'Duration', onPressed: onDuration),
        _JumpButton(icon: Icons.show_chart_rounded, text: 'Interest', onPressed: onInterest),
      ],
    );
  }
}

class _JumpButton extends StatelessWidget {
  const _JumpButton({required this.icon, required this.text, required this.onPressed});

  final IconData icon;
  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 17),
      label: Text(text),
      style: OutlinedButton.styleFrom(
        foregroundColor: _LoanColors.teal,
        backgroundColor: Colors.white,
        side: BorderSide(color: _LoanColors.teal.withValues(alpha: 0.14)),
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({super.key, required this.number, required this.title, this.subtitle});

  final String number;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
                  decoration: BoxDecoration(
                    color: _LoanColors.mint,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(number, style: const TextStyle(
                    fontSize: 12, height: 1.25, fontWeight: FontWeight.w800,
                    color: _LoanColors.teal,
                  )),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: const TextStyle(
                    fontSize: 22, height: 1.35, fontWeight: FontWeight.w800,
                    letterSpacing: -0.35, color: _LoanColors.heading,
                  )),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 10),
            Text(subtitle!, style: const TextStyle(
              fontSize: 14, height: 1.6, color: Colors.black54,
            )),
          ],
        ],
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  const _BenefitCard({required this.item, required this.index});

  final _LoanItem item;
  final int index;

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      accent: item.color,
      ornament: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _IconBadge(icon: item.icon, color: item.color, size: 44),
              const Spacer(),
              ExcludeSemantics(
                child: Text('$index'.padLeft(2, '0'), style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w800,
                  color: item.color.withValues(alpha: 0.18),
                )),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(item.title, style: TextStyle(
            color: item.color, fontSize: 17, height: 1.4, fontWeight: FontWeight.w700,
          )),
          const SizedBox(height: 9),
          Text(item.description, style: const TextStyle(
            color: Colors.black87, fontSize: 14, height: 1.65,
          )),
        ],
      ),
    );
  }
}

// Original public constructor parameters are kept for reuse elsewhere.
class LoanTypeCard extends StatelessWidget {
  const LoanTypeCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.number,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String? number;

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      accent: color,
      padding: const EdgeInsets.all(17),
      ornament: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _IconBadge(icon: icon, color: color, size: 48),
              if (number != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(number!, textAlign: TextAlign.end, style: TextStyle(
                      fontSize: 11, height: 1.5, fontWeight: FontWeight.w700,
                      color: color.withValues(alpha: 0.65),
                    )),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 19),
          Text(title, style: TextStyle(
            color: color, fontSize: 16, height: 1.35, fontWeight: FontWeight.w700,
          )),
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(
            color: Colors.grey.shade700, fontSize: 13, height: 1.55,
          )),
          const SizedBox(height: 17),
          ExcludeSemantics(
            child: Container(
              width: 26,
              height: 3,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// A process diagram, not a quantitative time chart: spacing denotes sequence.
class _LoanTimeline extends StatelessWidget {
  const _LoanTimeline();

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      padding: const EdgeInsets.all(22),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 740 &&
              MediaQuery.textScalerOf(context).scale(16) <= 22.4;
          if (wide) {
            return Stack(
              children: [
                Positioned(
                  top: 28,
                  left: constraints.maxWidth / 6,
                  right: constraints.maxWidth / 6,
                  child: ExcludeSemantics(
                    child: Container(
                      height: 2,
                      color: _LoanColors.heading.withValues(alpha: 0.09),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < _stages.length; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            children: [
                              _StageMarker(item: _stages[i], step: i + 1),
                              const SizedBox(height: 20),
                              _StageText(item: _stages[i], centered: true),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          }

          return Column(
            children: [
              for (var i = 0; i < _stages.length; i++)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 58,
                        child: Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            if (i < _stages.length - 1)
                              Positioned(
                                top: 69,
                                bottom: 5,
                                left: 28,
                                width: 2,
                                child: ColoredBox(
                                  color: _LoanColors.heading.withValues(alpha: 0.09),
                                ),
                              ),
                            _StageMarker(item: _stages[i], step: i + 1),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: 3,
                            bottom: i == _stages.length - 1 ? 4 : 30,
                          ),
                          child: _StageText(item: _stages[i]),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _StageMarker extends StatelessWidget {
  const _StageMarker({required this.item, required this.step});

  final _LoanItem item;
  final int step;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 58,
        height: 62,
        child: Stack(
          children: [
            Container(
              width: 56,
              height: 56,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: item.color.withValues(alpha: 0.20)),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(item.icon, size: 24, color: item.color),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 23,
                height: 23,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: item.color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Text('$step',
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(
                    color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StageText extends StatelessWidget {
  const _StageText({required this.item, this.centered = false});

  final _LoanItem item;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final alignment = centered ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(item.title, textAlign: alignment, style: TextStyle(
          fontSize: 17, height: 1.4, fontWeight: FontWeight.w700, color: item.color,
        )),
        const SizedBox(height: 7),
        Text(item.description, textAlign: alignment, style: TextStyle(
          fontSize: 14, height: 1.6, color: Colors.grey.shade700,
        )),
      ],
    );
  }
}

class DurationCard extends StatelessWidget {
  const DurationCard({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.step,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? step;

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      accent: color,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _IconBadge(icon: icon, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (step != null) ...[
                  Text(step!, style: TextStyle(
                    color: color, fontSize: 12, fontWeight: FontWeight.w800,
                  )),
                  const SizedBox(height: 4),
                ],
                _StageText(item: _LoanItem(icon, color, title, subtitle)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FactorCard extends StatelessWidget {
  const FactorCard({super.key, required this.color, required this.icon, required this.title});

  final Color color;
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: CustomPaint(
          painter: const _CornerPainter(color: Colors.white, alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: Colors.white, size: 25),
                ),
                const SizedBox(height: 24),
                Text(title, style: const TextStyle(
                  color: Colors.white, fontSize: 16, height: 1.4,
                  fontWeight: FontWeight.w700,
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class InterestCard extends StatelessWidget {
  const InterestCard({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.floating,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;

  // Nullable so existing callers using the original constructor still work.
  final bool? floating;

  @override
  Widget build(BuildContext context) {
    final variable = floating ?? (title == 'Floating Interest');

    return _CardFrame(
      accent: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _IconBadge(icon: icon, color: color, size: 46),
              const SizedBox(width: 13),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(title, style: TextStyle(
                    color: color, fontSize: 18, height: 1.35, fontWeight: FontWeight.w700,
                  )),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(subtitle, style: TextStyle(
            color: Colors.grey.shade700, fontSize: 14, height: 1.55,
          )),
          const SizedBox(height: 20),
          Semantics(
            image: true,
            label: variable
                ? 'Illustration of a changing interest rate, not actual rate data.'
                : 'Illustration of a constant interest rate, not actual rate data.',
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: SizedBox(
                  height: 106,
                  width: double.infinity,
                  child: ClipRect(
                    child: CustomPaint(
                      painter: _InterestChartPainter(color: color, variable: variable),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Illustration only - not actual rates',
            style: TextStyle(color: Colors.black54, fontSize: 11, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class SmallInterestCard extends StatelessWidget {
  const SmallInterestCard({super.key, required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      decoration: BoxDecoration(
        color: _LoanColors.mint,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _LoanColors.teal.withValues(alpha: 0.08)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _LoanColors.teal.withValues(alpha: 0.06)),
            ),
            child: Icon(icon, color: _LoanColors.teal, size: 26),
          ),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(
            fontSize: 14, height: 1.45, fontWeight: FontWeight.w700,
            color: _LoanColors.teal,
          )),
        ],
      ),
    );
  }
}

class _ReadMoreButton extends StatelessWidget {
  const _ReadMoreButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: _LoanColors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 58),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text('Read More...', textAlign: TextAlign.center, style: TextStyle(
              fontSize: 16, height: 1.4, fontWeight: FontWeight.w700,
            )),
          ),
          SizedBox(width: 12),
          Icon(Icons.arrow_forward_rounded, size: 20),
        ],
      ),
    );
  }
}

// Decorative corner rings. These do not represent values or chart data.
class _CornerPainter extends CustomPainter {
  const _CornerPainter({required this.color, this.alpha = 0.045});

  final Color color;
  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final center = Offset(size.width - 5, 1);
    final paint = Paint()
      ..color = color.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15;
    canvas.drawCircle(center, 45, paint);
    canvas.drawCircle(center, 76, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CornerPainter oldDelegate) =>
      color != oldDelegate.color || alpha != oldDelegate.alpha;
}

// Concept illustrations only. There is deliberately no numeric rate axis,
// dataset, promised return, percentage, or comparison of borrowing costs.
class _InterestChartPainter extends CustomPainter {
  const _InterestChartPainter({required this.color, required this.variable});

  final Color color;
  final bool variable;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 24 || size.height < 24) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final bounds = Rect.fromLTRB(7, 8, size.width - 7, size.height - 6);
    final grid = Paint()
      ..color = _LoanColors.heading.withValues(alpha: 0.075)
      ..strokeWidth = 1;
    for (var row = 0; row < 4; row++) {
      final y = bounds.top + bounds.height * row / 3;
      canvas.drawLine(Offset(bounds.left, y), Offset(bounds.right, y), grid);
    }
    for (var col = 0; col < 5; col++) {
      final x = bounds.left + bounds.width * col / 4;
      canvas.drawLine(Offset(x, bounds.top), Offset(x, bounds.bottom), grid);
    }

    Offset point(double x, double y) => Offset(
      bounds.left + bounds.width * x,
      bounds.top + bounds.height * y,
    );

    // Coordinates are illustrative shape control points, not financial data.
    final start = point(0, variable ? 0.66 : 0.48);
    final end = point(1, variable ? 0.38 : 0.48);
    final line = Path()..moveTo(start.dx, start.dy);
    if (variable) {
      void curve(double x1, double y1, double x2, double y2, double x3, double y3) {
        final a = point(x1, y1);
        final b = point(x2, y2);
        final c = point(x3, y3);
        line.cubicTo(a.dx, a.dy, b.dx, b.dy, c.dx, c.dy);
      }
      curve(0.08, 0.66, 0.10, 0.33, 0.22, 0.38);
      curve(0.32, 0.42, 0.32, 0.66, 0.43, 0.54);
      curve(0.53, 0.42, 0.51, 0.14, 0.63, 0.24);
      curve(0.73, 0.33, 0.72, 0.54, 0.82, 0.40);
      curve(0.90, 0.27, 0.95, 0.30, 1.0, 0.38);
    } else {
      line.lineTo(end.dx, end.dy);
    }

    final fill = Path.from(line)
      ..lineTo(bounds.right, bounds.bottom)
      ..lineTo(bounds.left, bounds.bottom)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0.08));
    canvas.drawPath(line, Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(end, 5.5, Paint()..color = Colors.white);
    canvas.drawCircle(end, 3.5, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _InterestChartPainter oldDelegate) =>
      color != oldDelegate.color || variable != oldDelegate.variable;
}