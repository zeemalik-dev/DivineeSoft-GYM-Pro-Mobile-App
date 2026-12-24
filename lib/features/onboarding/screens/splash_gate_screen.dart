import 'package:divineesoft_gym_pro_app/app/app_theme.dart';
import 'package:divineesoft_gym_pro_app/core/models/user_role.dart';
import 'package:divineesoft_gym_pro_app/core/services/app_session_service.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/presentation/cubit/member_portal_cubit.dart';
import 'package:divineesoft_gym_pro_app/features/onboarding/screens/onboarding_screen.dart';
import 'package:divineesoft_gym_pro_app/features/webview/screens/member_preview_page.dart';
import 'package:divineesoft_gym_pro_app/features/webview/screens/webview_screen.dart';
import 'package:divineesoft_gym_pro_app/features/widgets/gym_pro_hud_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Reads saved preferences on startup and routes to Onboarding or Dashboard.
class SplashGateScreen extends StatefulWidget {
  const SplashGateScreen({super.key});

  @override
  State<SplashGateScreen> createState() => _SplashGateScreenState();
}

class _SplashGateScreenState extends State<SplashGateScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _resolveInitialRoute();
    });
  }

  Future<void> _resolveInitialRoute() async {
    final session = await context.read<AppSessionService>().loadSession();
    if (!mounted) return;

    final Widget target;
    if (session.role == UserRole.admin &&
        session.token != null &&
        session.token!.isNotEmpty) {
      target = WebViewScreen(bearerToken: session.token);
    } else if (session.role == UserRole.member &&
        session.token != null &&
        session.token!.isNotEmpty) {
      context.read<MemberPortalCubit>().restoreSession(token: session.token!);
      target = MemberPreviewPage(memberId: session.memberId ?? '');
    } else {
      target = const OnboardingScreen();
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, _, _) => target,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: HudBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GymProBrandBadge(size: 80),
              const SizedBox(height: 18),
              Text(
                'GYMPRO',
                style: AppTheme.displayStyle(fontSize: 30, letterSpacing: 2.5),
              ),
              const SizedBox(height: 20),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
