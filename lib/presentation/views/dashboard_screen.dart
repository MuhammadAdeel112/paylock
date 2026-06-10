import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/loan_data.dart';
import '../providers/auth_provider.dart';
import '../providers/device_status_provider.dart';
import '../providers/payment_provider.dart';
import 'login_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);
  static const _teal = Color(0xFF0F766E);
  static const _cyan = Color(0xFF0891B2);
  static const _gold = Color(0xFFEAB308);
  static const _red = Color(0xFFDC2626);
  static const _violet = Color(0xFF7C3AED);
  static const _paper = Color(0xFFF8FAFC);

  @override
  Widget build(BuildContext context) {
    final deviceProvider = context.watch<DeviceStatusProvider>();

    return PopScope(
      canPop: !deviceProvider.isLocked,
      child: Scaffold(
        body: Stack(
          children: [
            _DashboardBody(provider: deviceProvider),
            if (deviceProvider.isLocked) _LockOverlay(provider: deviceProvider),
          ],
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.provider});

  final DeviceStatusProvider provider;

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;
    final loan = provider.loanData;

    return RefreshIndicator(
      color: DashboardScreen._teal,
      onRefresh: () => context.read<DeviceStatusProvider>().pingServerStatus(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 178,
            backgroundColor: DashboardScreen._paper.withValues(alpha: 0.97),
            surfaceTintColor: Colors.transparent,
            title: const Text(
              'PayLock',
              style: TextStyle(
                color: DashboardScreen._ink,
                fontWeight: FontWeight.w900,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.sync_rounded),
                onPressed: () =>
                    context.read<DeviceStatusProvider>().pingServerStatus(),
              ),
              IconButton(
                tooltip: 'Logout',
                icon: const Icon(Icons.logout_rounded),
                onPressed: () async {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  }
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _Header(
                userName: user?.name,
                deviceId: user?.deviceId,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _StatusHero(
                  loan: loan,
                  isLoading: provider.isLoading,
                  isLocked: provider.isLocked,
                ),
                const SizedBox(height: 14),
                _InsightRail(loan: loan, isLocked: provider.isLocked),
                const SizedBox(height: 14),
                if (loan != null) ...[
                  _LoanCard(loan: loan),
                  const SizedBox(height: 14),
                  _PaymentActions(loan: loan),
                  const SizedBox(height: 14),
                  _InstallmentTimeline(loan: loan),
                  const SizedBox(height: 14),
                ],
                _ProtectionMatrix(provider: provider),
                const SizedBox(height: 14),
                _ActivityLog(isLocked: provider.isLocked),
                const SizedBox(height: 14),
                _ActionPanel(provider: provider),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.userName, required this.deviceId});

  final String? userName;
  final String? deviceId;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF8FAFC),
            Color(0xFFE0F2FE),
            Color(0xFFECFDF5),
            Color(0xFFFFFBEB),
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 58, 18, 14),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: DashboardScreen._ink,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.shield_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, ${userName ?? "User"}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: DashboardScreen._ink,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Device ${deviceId ?? "Unknown"}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: DashboardScreen._muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: const [
                  Expanded(
                    child: _HeaderChip(
                      icon: Icons.verified_user_rounded,
                      label: 'Admin ready',
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _HeaderChip(
                      icon: Icons.notifications_active_rounded,
                      label: 'Remote alerts',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 38),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.74),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: DashboardScreen._teal),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: DashboardScreen._ink,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusHero extends StatelessWidget {
  const _StatusHero({
    required this.loan,
    required this.isLoading,
    required this.isLocked,
  });

  final LoanData? loan;
  final bool isLoading;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final remaining = loan?.remainingDues ?? 0;
    final total = loan?.totalAmount ?? 1;
    final paid = loan?.paidAmount ?? 0;
    final progress = (paid / total).clamp(0.0, 1.0);
    final daysLeft = loan == null
        ? 0
        : loan!.nextInstallmentDate
              .difference(DateTime.now())
              .inDays
              .clamp(0, 99);

    return Container(
      decoration: BoxDecoration(
        color: DashboardScreen._ink,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: DashboardScreen._ink.withValues(alpha: 0.18),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _StatusPill(isLocked: isLocked),
                const Spacer(),
                if (isLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: DashboardScreen._gold,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              'Outstanding balance',
              style: TextStyle(
                color: Color(0xFFCBD5E1),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Rs ${remaining.toStringAsFixed(0)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 39,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: Colors.white.withValues(alpha: 0.12),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  DashboardScreen._gold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '${(progress * 100).toStringAsFixed(0)}% paid',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  loan == null ? 'Syncing data' : '$daysLeft days to due',
                  style: const TextStyle(color: Color(0xFFCBD5E1)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _HeroMiniStat(
                    label: 'Next due',
                    value: loan == null
                        ? '-'
                        : _shortDate(loan!.nextInstallmentDate),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _HeroMiniStat(
                    label: 'Risk level',
                    value: isLocked ? 'Critical' : 'Low',
                    color: isLocked
                        ? DashboardScreen._red
                        : DashboardScreen._teal,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _shortDate(DateTime date) {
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
    return '${date.day} ${months[date.month - 1]}';
  }
}

class _HeroMiniStat extends StatelessWidget {
  const _HeroMiniStat({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color ?? Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.isLocked});

  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final color = isLocked ? DashboardScreen._red : DashboardScreen._teal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLocked ? Icons.lock_rounded : Icons.verified_user_rounded,
            size: 16,
            color: Colors.white,
          ),
          const SizedBox(width: 6),
          Text(
            isLocked ? 'Locked' : 'Protected',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightRail extends StatelessWidget {
  const _InsightRail({required this.loan, required this.isLocked});

  final LoanData? loan;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final paidRatio = loan == null
        ? 0.0
        : (loan!.paidAmount / loan!.totalAmount).clamp(0.0, 1.0);
    final score = isLocked ? 42 : (72 + (paidRatio * 24)).round();
    final days = loan == null
        ? '-'
        : '${loan!.nextInstallmentDate.difference(DateTime.now()).inDays.clamp(0, 99)}';

    return Row(
      children: [
        Expanded(
          child: _InsightCard(
            icon: Icons.health_and_safety_rounded,
            label: 'Health score',
            value: '$score',
            accent: isLocked ? DashboardScreen._red : DashboardScreen._teal,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _InsightCard(
            icon: Icons.calendar_month_rounded,
            label: 'Due window',
            value: '$days days',
            accent: DashboardScreen._cyan,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _InsightCard(
            icon: Icons.bolt_rounded,
            label: 'Command',
            value: isLocked ? 'Lock' : 'Live',
            accent: DashboardScreen._gold,
          ),
        ),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 104),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DashboardScreen._line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: accent),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: DashboardScreen._ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: DashboardScreen._muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  const _LoanCard({required this.loan});

  final LoanData loan;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Loan portfolio',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: DashboardScreen._ink,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    loan.loanId,
                    style: const TextStyle(
                      color: DashboardScreen._teal,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Total finance',
                    value: 'Rs ${loan.totalAmount.toStringAsFixed(0)}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: 'Recovered',
                    value: 'Rs ${loan.paidAmount.toStringAsFixed(0)}',
                    valueColor: DashboardScreen._teal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Remaining',
                    value: 'Rs ${loan.remainingDues.toStringAsFixed(0)}',
                    valueColor: DashboardScreen._red,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: 'Next installment',
                    value: loan.nextInstallmentDate.toLocal().toString().split(
                      ' ',
                    )[0],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 78),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DashboardScreen._paper,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DashboardScreen._line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: DashboardScreen._muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                color: valueColor ?? DashboardScreen._ink,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentActions extends StatelessWidget {
  const _PaymentActions({required this.loan});

  final LoanData loan;

  @override
  Widget build(BuildContext context) {
    final minimumDue = (loan.remainingDues * 0.18).clamp(
      1000.0,
      loan.remainingDues,
    );
    final paymentProvider = context.watch<PaymentProvider>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment desk',
              style: TextStyle(
                color: DashboardScreen._ink,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _PayOption(
                    icon: Icons.payments_rounded,
                    title: 'Full clear',
                    amount: 'Rs ${loan.remainingDues.toStringAsFixed(0)}',
                    accent: DashboardScreen._teal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PayOption(
                    icon: Icons.receipt_long_rounded,
                    title: 'Minimum',
                    amount: 'Rs ${minimumDue.toStringAsFixed(0)}',
                    accent: DashboardScreen._gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: paymentProvider.isLoading
                    ? null
                    : () => _processPayment(context, minimumDue),
                icon: paymentProvider.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.credit_card_rounded),
                label: Text(
                  paymentProvider.isLoading
                      ? 'Processing payment'
                      : 'Pay minimum now',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _processPayment(BuildContext context, double amount) async {
    final success = await context.read<PaymentProvider>().makePayment(amount);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Payment processed successfully.'
              : context.read<PaymentProvider>().error ?? 'Payment failed.',
        ),
      ),
    );
  }
}

class _PayOption extends StatelessWidget {
  const _PayOption({
    required this.icon,
    required this.title,
    required this.amount,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String amount;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 24),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(color: DashboardScreen._muted, fontSize: 12),
          ),
          const SizedBox(height: 4),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(
              amount,
              style: const TextStyle(
                color: DashboardScreen._ink,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InstallmentTimeline extends StatelessWidget {
  const _InstallmentTimeline({required this.loan});

  final LoanData loan;

  @override
  Widget build(BuildContext context) {
    final next = loan.nextInstallmentDate;
    final previous = next.subtract(const Duration(days: 30));
    final review = next.add(const Duration(days: 3));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Installment journey',
              style: TextStyle(
                color: DashboardScreen._ink,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 14),
            _TimelineItem(
              icon: Icons.check_circle_rounded,
              title: 'Last payment recorded',
              detail: _date(previous),
              color: DashboardScreen._teal,
              isLast: false,
            ),
            _TimelineItem(
              icon: Icons.event_rounded,
              title: 'Next installment due',
              detail: _date(next),
              color: DashboardScreen._gold,
              isLast: false,
            ),
            _TimelineItem(
              icon: Icons.lock_clock_rounded,
              title: 'Protection review',
              detail: _date(review),
              color: DashboardScreen._red,
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }

  static String _date(DateTime date) {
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
    return '${date.day} ${months[date.month - 1]}, ${date.year}';
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.icon,
    required this.title,
    required this.detail,
    required this.color,
    required this.isLast,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Color color;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            if (!isLast)
              Container(width: 2, height: 28, color: DashboardScreen._line),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: DashboardScreen._ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(color: DashboardScreen._muted),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProtectionMatrix extends StatelessWidget {
  const _ProtectionMatrix({required this.provider});

  final DeviceStatusProvider provider;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Protection suite',
              style: TextStyle(
                color: DashboardScreen._ink,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ProtectionTile(
                    icon: Icons.admin_panel_settings_rounded,
                    title: 'Device admin',
                    value: 'Required',
                    accent: DashboardScreen._teal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ProtectionTile(
                    icon: Icons.cloud_sync_rounded,
                    title: 'Server sync',
                    value: provider.isLoading ? 'Checking' : 'Online',
                    accent: DashboardScreen._cyan,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _ProtectionTile(
                    icon: Icons.notifications_rounded,
                    title: 'FCM command',
                    value: 'Armed',
                    accent: DashboardScreen._violet,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ProtectionTile(
                    icon: Icons.timer_rounded,
                    title: 'Offline lock',
                    value: '24h',
                    accent: DashboardScreen._gold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProtectionTile extends StatelessWidget {
  const _ProtectionTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 86),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DashboardScreen._paper,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DashboardScreen._line),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: accent, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: DashboardScreen._ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: DashboardScreen._muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityLog extends StatelessWidget {
  const _ActivityLog({required this.isLocked});

  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Live activity',
              style: TextStyle(
                color: DashboardScreen._ink,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            _ActivityRow(
              icon: Icons.cloud_done_rounded,
              title: 'Loan status synced',
              detail: 'Just now',
              color: DashboardScreen._teal,
            ),
            const Divider(height: 20),
            _ActivityRow(
              icon: Icons.notifications_active_rounded,
              title: 'Remote command channel',
              detail: 'Listening',
              color: DashboardScreen._violet,
            ),
            const Divider(height: 20),
            _ActivityRow(
              icon: isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
              title: isLocked
                  ? 'Device access restricted'
                  : 'Device access active',
              detail: isLocked ? 'Payment pending' : 'No enforcement active',
              color: isLocked ? DashboardScreen._red : DashboardScreen._cyan,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.title,
    required this.detail,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: DashboardScreen._ink,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          detail,
          style: const TextStyle(color: DashboardScreen._muted, fontSize: 12),
        ),
      ],
    );
  }
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({required this.provider});

  final DeviceStatusProvider provider;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Command center',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: DashboardScreen._ink,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: provider.isLocked
                    ? const Color(0xFFFEF2F2)
                    : const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: provider.isLocked
                      ? const Color(0xFFFECACA)
                      : const Color(0xFFA7F3D0),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    provider.isLocked
                        ? Icons.lock_rounded
                        : Icons.verified_rounded,
                    color: provider.isLocked
                        ? DashboardScreen._red
                        : DashboardScreen._teal,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      provider.isLocked
                          ? 'Current state: locked'
                          : 'Current state: active',
                      style: TextStyle(
                        color: provider.isLocked
                            ? DashboardScreen._red
                            : DashboardScreen._teal,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        context.read<DeviceStatusProvider>().enforceLock(),
                    icon: const Icon(Icons.lock_rounded),
                    label: const Text('Lock'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DashboardScreen._red,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        context.read<DeviceStatusProvider>().releaseLock(),
                    icon: const Icon(Icons.lock_open_rounded),
                    label: const Text('Unlock'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: DashboardScreen._teal,
                      side: const BorderSide(color: DashboardScreen._teal),
                      minimumSize: const Size(0, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LockOverlay extends StatelessWidget {
  const _LockOverlay({required this.provider});

  final DeviceStatusProvider provider;

  @override
  Widget build(BuildContext context) {
    final pending = provider.loanData?.remainingDues ?? 0;
    final paymentProvider = context.watch<PaymentProvider>();

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF450A0A), Color(0xFF991B1B), Color(0xFF111827)],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.vertical -
                  48,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: 92,
                    height: 92,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                    child: const Icon(
                      Icons.lock_rounded,
                      size: 52,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Device locked',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Clear the pending balance to restore device access.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFFECACA),
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Pending amount',
                        style: TextStyle(color: Color(0xFFFECACA)),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Rs ${pending.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Color(0xFFFDE68A),
                          fontSize: 31,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _RecoveryStep(
                  icon: Icons.payments_rounded,
                  text: 'Pay pending installment',
                ),
                _RecoveryStep(
                  icon: Icons.cloud_sync_rounded,
                  text: 'Server confirms payment',
                ),
                _RecoveryStep(
                  icon: Icons.lock_open_rounded,
                  text: 'Access restored automatically',
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: paymentProvider.isLoading
                      ? null
                      : () => _processPayment(context, pending),
                  icon: paymentProvider.isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF991B1B),
                          ),
                        )
                      : const Icon(Icons.credit_card_rounded),
                  label: Text(
                    paymentProvider.isLoading ? 'Processing' : 'Pay now',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF991B1B),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => provider.releaseLock(),
                  icon: const Icon(
                    Icons.admin_panel_settings_rounded,
                    size: 18,
                  ),
                  label: const Text('Dev bypass unlock'),
                  style: TextButton.styleFrom(foregroundColor: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _processPayment(BuildContext context, double amount) async {
    final success = await context.read<PaymentProvider>().makePayment(amount);
    if (!context.mounted) return;

    if (success) {
      await provider.releaseLock();
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Payment confirmed. Device access restored.'
              : context.read<PaymentProvider>().error ?? 'Payment failed.',
        ),
      ),
    );
  }
}

class _RecoveryStep extends StatelessWidget {
  const _RecoveryStep({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFFDE68A), size: 19),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
