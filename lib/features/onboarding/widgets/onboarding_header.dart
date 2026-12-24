import 'package:divineesoft_gym_pro_app/app/app_theme.dart';
import 'package:divineesoft_gym_pro_app/features/widgets/gym_pro_hud_widgets.dart';
import 'package:flutter/material.dart';

/// Top branding, athletic-tech hero visual, and value proposition for Onboarding.
class OnboardingHeader extends StatelessWidget {
  const OnboardingHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Brand bar
        Row(
          children: [
            const GymProBrandBadge(size: 46),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GYMPRO',
                  style: AppTheme.displayStyle(
                    fontSize: 22,
                    letterSpacing: 2.0,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'IRON MAN ATHLETIC OS',
                  style: AppTheme.bodyStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.mutedText,
                    letterSpacing: 2.2,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.secondary.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'PLATFORM',
                    style: AppTheme.bodyStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.foreground,
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Athletic HUD hero card
        const _AthleticHudHero(),
        const SizedBox(height: 22),

        // Main heading
        Text(
          'Your Gym. Your Management. Your Control.',
          style: AppTheme.displayStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            height: 1.12,
          ),
        ),
        const SizedBox(height: 10),

        // Supporting description
        Text(
          'Everything you need to manage gym operations, memberships, attendance, and your fitness journey in one connected platform.',
          style: AppTheme.bodyStyle(
            fontSize: 14,
            color: AppTheme.mutedText,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _AthleticHudHero extends StatelessWidget {
  const _AthleticHudHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 132,
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.secondary.withValues(alpha: 0.65),
            AppTheme.card,
            AppTheme.primary.withValues(alpha: 0.08),
          ],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Subtle HUD grid & arc-reactor geometry
            Positioned.fill(child: CustomPaint(painter: _HudArcPainter())),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  // Arc-reactor emblem
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.background.withValues(alpha: 0.85),
                      border: Border.all(
                        color: AppTheme.primary.withValues(alpha: 0.7),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.25),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.fitness_center_rounded,
                      color: AppTheme.foreground,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'UNIFIED GYM COMMAND',
                          style: AppTheme.bodyStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Real-time operations, member check-ins & performance tracking.',
                          style: AppTheme.bodyStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.foreground,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HudArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = AppTheme.border.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final center = Offset(size.width * 0.14, size.height * 0.5);
    canvas.drawCircle(center, 54, ringPaint);
    canvas.drawCircle(center, 78, ringPaint);

    final accentPaint = Paint()
      ..color = AppTheme.primary.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 66),
      -0.6,
      1.3,
      false,
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
