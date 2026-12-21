// features/webview/screens/tabs/attendance_logs_tab.dart
import 'package:flutter/material.dart';

class AttendanceLogsTab extends StatelessWidget {
  const AttendanceLogsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        children: [
          // ─── Header ───
          Row(
            children: const [
              Text(
                'CHECK-IN HISTORY',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF7A8AA0),
                  letterSpacing: 1.2,
                ),
              ),
              Spacer(),
              Text(
                '3 check-ins',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF7A8AA0),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ─── Timeline ───
          Container(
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
              children: const [
                _TimelineEntry(
                  date: '2026-12-16',
                  time: '4:02:24 AM',
                  status: 'ACTIVE',
                  isLast: false,
                ),
                _TimelineEntry(
                  date: '2026-12-07',
                  time: '10:08:13 PM',
                  status: 'ACTIVE',
                  isLast: false,
                ),
                _TimelineEntry(
                  date: '2026-12-05',
                  time: '5:23:08 PM',
                  status: 'DUE',
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  final String date;
  final String time;
  final String status;
  final bool isLast;

  const _TimelineEntry({
    required this.date,
    required this.time,
    required this.status,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = status == 'ACTIVE';
    final color = isActive
        ? const Color(0xFF2E7D32)
        : const Color(0xFFF9A825);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline line + dot
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.14),
                  border: Border.all(
                    color: color.withOpacity(0.4),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  isActive
                      ? Icons.check_rounded
                      : Icons.schedule_rounded,
                  size: 14,
                  color: color,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: const Color(0xFFE8ECF2),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),

          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        date,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1B2435),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: color.withOpacity(0.35),
                          ),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: color,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 13,
                        color: Color(0xFF7A8AA0),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        time,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF7A8AA0),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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