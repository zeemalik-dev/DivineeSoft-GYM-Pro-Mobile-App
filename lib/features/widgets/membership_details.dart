import 'package:divineesoft_gym_pro_app/features/member_portal/data/member_portal_models.dart';
import 'package:flutter/material.dart';

class MembershipDetailsTab extends StatelessWidget {
  final MemberProfile? member;
  final MemberGymInfo? gym;

  const MembershipDetailsTab({
    super.key,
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

  _StatusBannerStyle _bannerStyle(MemberProfile m) {
    final currency = gym?.currency.isNotEmpty == true ? gym!.currency : 'PKR';
    final expiry = _formatDate(m.expiryDate);

    return switch (m.status.toLowerCase()) {
      'due' => _StatusBannerStyle(
        title: 'Payment Due',
        subtitle: m.dueAmount > 0
            ? 'Outstanding balance: $currency ${m.dueAmount} • Expires $expiry'
            : '${m.daysRemaining ?? 0} days remaining • Expires $expiry',
        icon: Icons.warning_amber_rounded,
        bgColors: const [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
        borderColor: const Color(0xFFFFCC80),
        accentColor: const Color(0xFFF57C00),
        titleColor: const Color(0xFFE65100),
      ),
      'expired' => _StatusBannerStyle(
        title: 'Membership Expired',
        subtitle: 'Expired on $expiry • Please renew at your gym branch',
        icon: Icons.error_outline_rounded,
        bgColors: const [Color(0xFFFFEBEE), Color(0xFFFFCDD2)],
        borderColor: const Color(0xFFEF9A9A),
        accentColor: const Color(0xFFD32F2F),
        titleColor: const Color(0xFFB71C1C),
      ),
      'frozen' => const _StatusBannerStyle(
        title: 'Membership Frozen',
        subtitle: 'Your membership is currently paused.',
        icon: Icons.ac_unit_rounded,
        bgColors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
        borderColor: Color(0xFF90CAF9),
        accentColor: Color(0xFF1976D2),
        titleColor: Color(0xFF0D47A1),
      ),
      _ => _StatusBannerStyle(
        title: 'Membership Active',
        subtitle: m.daysRemaining != null
            ? '${m.daysRemaining} days remaining • Expires $expiry'
            : 'Expires $expiry',
        icon: Icons.check_rounded,
        bgColors: const [Color(0xFFE8F5E9), Color(0xFFF1F8E9)],
        borderColor: const Color(0xFFA5D6A7),
        accentColor: const Color(0xFF2E7D32),
        titleColor: const Color(0xFF1B5E20),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final m = member;
    if (m == null) {
      return const Center(
        child: Text(
          'No membership data available.',
          style: TextStyle(color: Color(0xFF7A8AA0)),
        ),
      );
    }

    final banner = _bannerStyle(m);
    final currency = gym?.currency.isNotEmpty == true ? gym!.currency : 'PKR';
    final durationText = m.daysRemaining == null
        ? (m.status.toLowerCase() == 'frozen' ? 'Frozen' : '—')
        : (m.daysRemaining! < 0
              ? 'Expired (${m.daysRemaining!.abs()} days ago)'
              : '${m.daysRemaining} days remaining');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: banner.bgColors),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: banner.borderColor),
              boxShadow: [
                BoxShadow(
                  color: banner.accentColor.withValues(alpha: 0.14),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: banner.accentColor,
                  ),
                  child: Icon(banner.icon, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        banner.title,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: banner.titleColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        banner.subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: banner.accentColor,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _InfoCard(
            title: 'Plan & Subscription',
            icon: Icons.card_membership_rounded,
            accent: const Color(0xFFE53935),
            rows: [
              ('Plan', m.plan.isEmpty ? '—' : m.plan.toUpperCase()),
              ('Start Date', _formatDate(m.startDate)),
              ('Expiry Date', _formatDate(m.expiryDate)),
              ('Duration Status', durationText),
              ('Due Amount', '$currency ${m.dueAmount}'),
            ],
          ),
          const SizedBox(height: 14),

          _InfoCard(
            title: 'Coaching & Trainer',
            icon: Icons.person_outline_rounded,
            accent: const Color(0xFFF9A825),
            rows: [
              (
                'Personal Trainer',
                m.withTrainer && m.trainerName.isNotEmpty
                    ? m.trainerName
                    : 'None',
              ),
              if (m.trainerMode != null && m.trainerMode!.isNotEmpty)
                ('Trainer Mode', m.trainerMode!),
              if (m.trainerExpiryDate != null)
                ('Trainer Expiry', _formatDate(m.trainerExpiryDate)),
              ('Admission Date', _formatDate(m.admittedAt)),
            ],
          ),
          if (gym != null) ...[
            const SizedBox(height: 14),
            _InfoCard(
              title: 'Gym Branch',
              icon: Icons.storefront_rounded,
              accent: const Color(0xFF546E7A),
              rows: [
                ('Branch Name', gym!.name.isEmpty ? '—' : gym!.name),
                (
                  'Branch Code',
                  gym!.branchCode.isEmpty ? '—' : gym!.branchCode,
                ),
                ('City', gym!.city.isEmpty ? '—' : gym!.city),
                if (gym!.openingTime.isNotEmpty && gym!.closingTime.isNotEmpty)
                  ('Hours', '${gym!.openingTime} – ${gym!.closingTime}'),
                if (gym!.phone.isNotEmpty) ('Phone', gym!.phone),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBannerStyle {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> bgColors;
  final Color borderColor;
  final Color accentColor;
  final Color titleColor;

  const _StatusBannerStyle({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.bgColors,
    required this.borderColor,
    required this.accentColor,
    required this.titleColor,
  });
}

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  final List<(String, String)> rows;

  const _InfoCard({
    required this.title,
    required this.icon,
    required this.accent,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8ECF2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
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
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 16, color: accent),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1B2435),
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...rows.map(
            (r) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      r.$1,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF7A8AA0),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      r.$2,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF1B2435),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
