// features/webview/screens/tabs/cashflow_invoices_tab.dart
import 'package:flutter/material.dart';

class CashflowInvoicesTab extends StatelessWidget {
  const CashflowInvoicesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        children: [
          // ─── Summary tiles 2x2 ───
          Row(
            children: const [
              Expanded(
                child: _SummaryTile(
                  label: 'Total Fee',
                  value: 'PKR 2,500',
                  icon: Icons.account_balance_wallet_rounded,
                  color: Color(0xFF1B2435),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _SummaryTile(
                  label: 'Paid to Date',
                  value: 'PKR 2,500',
                  icon: Icons.check_circle_rounded,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: const [
              Expanded(
                child: _SummaryTile(
                  label: 'Outstanding Dues',
                  value: 'PKR 0',
                  icon: Icons.pending_rounded,
                  color: Color(0xFFE53935),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _SummaryTile(
                  label: 'Invoices Issued',
                  value: '2',
                  icon: Icons.receipt_long_rounded,
                  color: Color(0xFF1B2435),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ─── Section title ───
          Row(
            children: const [
              Text(
                'TRANSACTIONS',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF7A8AA0),
                  letterSpacing: 1.2,
                ),
              ),
              Spacer(),
              Text(
                '2 entries',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF7A8AA0),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ─── Transaction cards ───
          const _TransactionCard(
            invoice: 'INV-752477',
            date: '05 Dec 2026',
            type: 'DUE CLEARANCE',
            method: 'CASH',
            amount: 'PKR 1,500',
            receivedBy: 'Zeeshan Malik',
          ),
          const SizedBox(height: 12),
          const _TransactionCard(
            invoice: 'INV-974818',
            date: '04 Dec 2026',
            type: 'MEMBERSHIP',
            method: 'CASH',
            amount: 'PKR 1,000',
            receivedBy: 'Zeeshan Malik',
          ),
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
            color: Colors.black.withOpacity(0.04),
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
                  color: color.withOpacity(0.10),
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
            style: TextStyle(
              fontSize: 16.5,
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
  final String receivedBy;

  const _TransactionCard({
    required this.invoice,
    required this.date,
    required this.type,
    required this.method,
    required this.amount,
    required this.receivedBy,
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
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: invoice + amount
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withOpacity(0.10),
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
          const SizedBox(height: 14),

          // Detail rows
          _DetailRow(
            icon: Icons.calendar_today_rounded,
            label: 'Date',
            value: date,
          ),
          const SizedBox(height: 10),
          _DetailRow(
            icon: Icons.category_rounded,
            label: 'Type',
            value: type,
          ),
          const SizedBox(height: 10),
          _DetailRow(
            icon: Icons.payments_rounded,
            label: 'Method',
            value: method,
          ),
          const SizedBox(height: 10),
          _DetailRow(
            icon: Icons.person_rounded,
            label: 'Received By',
            value: receivedBy,
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF7A8AA0)),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            color: Color(0xFF7A8AA0),
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1B2435),
          ),
        ),
      ],
    );
  }
}