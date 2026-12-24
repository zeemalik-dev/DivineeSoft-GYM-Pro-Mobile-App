import 'package:divineesoft_gym_pro_app/features/member_portal/data/member_portal_models.dart';
import 'package:flutter/material.dart';

class CashflowInvoicesTab extends StatelessWidget {
  final List<MemberPaymentRecord> payments;
  final MemberProfile? member;
  final MemberGymInfo? gym;

  const CashflowInvoicesTab({
    super.key,
    required this.payments,
    required this.member,
    required this.gym,
  });

  String _formatDate(DateTime? dt) {
    if (dt == null) return '—';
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
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    return '$day ${months[local.month - 1]} ${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final currency = gym?.currency.isNotEmpty == true ? gym!.currency : 'PKR';
    final paidToDate = payments.fold<num>(0, (sum, p) => sum + p.amount);
    final outstandingDues = member?.dueAmount ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryTile(
                  label: 'Paid to Date',
                  value: '$currency $paidToDate',
                  icon: Icons.check_circle_rounded,
                  color: const Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryTile(
                  label: 'Outstanding Dues',
                  value: '$currency $outstandingDues',
                  icon: Icons.pending_rounded,
                  color: outstandingDues > 0
                      ? const Color(0xFFE53935)
                      : const Color(0xFF1B2435),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _SummaryTile(
                  label: 'Invoices Issued',
                  value: '${payments.length}',
                  icon: Icons.receipt_long_rounded,
                  color: const Color(0xFF1B2435),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryTile(
                  label: 'Latest Payment',
                  value: payments.isNotEmpty
                      ? _formatDate(payments.first.paidOn)
                      : '—',
                  icon: Icons.calendar_today_rounded,
                  color: const Color(0xFF1B2435),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              const Text(
                'TRANSACTIONS',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF7A8AA0),
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              Text(
                '${payments.length} ${payments.length == 1 ? 'entry' : 'entries'}',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF7A8AA0),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (payments.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE8ECF2)),
              ),
              child: const Center(
                child: Text(
                  'No payment invoices found.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF7A8AA0),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else
            for (final payment in payments) ...[
              _TransactionCard(
                invoice: payment.invoiceNo,
                date: _formatDate(payment.paidOn),
                type: payment.paymentType.toUpperCase(),
                method: payment.method.toUpperCase(),
                amount: '$currency ${payment.amount}',
                plan: payment.plan.isNotEmpty
                    ? payment.plan.toUpperCase()
                    : '—',
                dueRemaining: '$currency ${payment.dueRemaining}',
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8ECF2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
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
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7A8AA0),
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final String invoice;
  final String date;
  final String type;
  final String method;
  final String amount;
  final String plan;
  final String dueRemaining;

  const _TransactionCard({
    required this.invoice,
    required this.date,
    required this.type,
    required this.method,
    required this.amount,
    required this.plan,
    required this.dueRemaining,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8ECF2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  invoice,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE53935),
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEEF1F6)),
          const SizedBox(height: 12),
          _MetaRow(label: 'Date', value: date),
          const SizedBox(height: 6),
          _MetaRow(label: 'Type / Method', value: '$type • $method'),
          const SizedBox(height: 6),
          _MetaRow(label: 'Plan', value: plan),
          const SizedBox(height: 6),
          _MetaRow(label: 'Due Remaining', value: dueRemaining),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetaRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF7A8AA0),
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12.5,
            color: Color(0xFF1B2435),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
