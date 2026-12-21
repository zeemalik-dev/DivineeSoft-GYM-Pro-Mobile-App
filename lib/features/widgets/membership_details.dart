// features/webview/screens/tabs/membership_details_tab.dart
import 'package:flutter/material.dart';

class MembershipDetailsTab extends StatelessWidget {
  const MembershipDetailsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        children: [
          // ─── Status banner ───
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE8F5E9), Color(0xFFF1F8E9)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFA5D6A7)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4CAF50).withOpacity(0.14),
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
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF2E7D32),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Membership Active',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        '13 days remaining • Expires 03 Jan 2027',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF2E7D32),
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

          // ─── Plan & Subscription ───
          const _InfoCard(
            title: 'Plan & Subscription',
            icon: Icons.card_membership_rounded,
            accent: Color(0xFFE53935),
            rows: [
              ('Plan', 'MONTHLY'),
              ('Start Date', '04 Dec 2026'),
              ('Expiry Date', '03 Jan 2027'),
              ('Duration Status', '13 days remaining'),
              (
                'Renewal Eligibility',
                'Available (Early Renewal & Upgrades Supported)',
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ─── Coaching & Trainer ───
          const _InfoCard(
            title: 'Coaching & Trainer',
            icon: Icons.person_outline_rounded,
            accent: Color(0xFFF9A825),
            rows: [
              ('Personal Trainer', 'None'),
              ('Admission Date', '04 Dec 2026'),
              ('Freeze Policy', 'Allowed with standard fee'),
            ],
          ),
          const SizedBox(height: 14),

          // ─── Demographics ───
          const _InfoCard(
            title: 'Demographics & Contact',
            icon: Icons.contact_mail_outlined,
            accent: Color(0xFF546E7A),
            rows: [
              ('Phone Number', '03146256754'),
              ('CNIC / ID', 'Not provided'),
              ('Emergency Contact', 'Not provided'),
              ('Address', 'Not provided'),
            ],
          ),
        ],
      ),
    );
  }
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
            color: Colors.black.withOpacity(0.05),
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
                  color: accent.withOpacity(0.12),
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
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1B2435),
                        height: 1.3,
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