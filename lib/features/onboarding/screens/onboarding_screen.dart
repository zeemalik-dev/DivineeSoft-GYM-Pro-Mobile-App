import 'package:divineesoft_gym_pro_app/app/app_theme.dart';
import 'package:divineesoft_gym_pro_app/core/models/user_role.dart';
import 'package:divineesoft_gym_pro_app/features/onboarding/widgets/onboarding_header.dart';
import 'package:divineesoft_gym_pro_app/features/onboarding/widgets/role_selection_card.dart';
import 'package:divineesoft_gym_pro_app/features/webview/screens/login_screen.dart';
import 'package:divineesoft_gym_pro_app/features/widgets/gym_pro_hud_widgets.dart';
import 'package:divineesoft_gym_pro_app/features/widgets/powered_by_divineesoft.dart';
import 'package:flutter/material.dart';

/// Initial onboarding screen where users discover GymPro and select their role.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  UserRole? _selectedRole;
  String? _validationError;

  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: Curves.easeOutCubic,
          ),
        );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _selectRole(UserRole role) {
    setState(() {
      _selectedRole = role;
      _validationError = null;
    });
  }

  void _onContinue() {
    final role = _selectedRole;
    if (role == null) {
      setState(() {
        _validationError = 'Please select a role to continue.';
      });
      return;
    }

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => LoginScreen(selectedRole: role),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.06, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: HudBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 32,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: SlideTransition(
                          position: _slideAnimation,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const OnboardingHeader(),
                                  const SizedBox(height: 26),
                                  Text(
                                    'Choose how you want to continue',
                                    style: AppTheme.bodyStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.foreground,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  for (final role in UserRole.values) ...[
                                    RoleSelectionCard(
                                      role: role,
                                      isSelected: _selectedRole == role,
                                      onTap: () => _selectRole(role),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  if (_validationError != null) ...[
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: 2,
                                        bottom: 8,
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.error_outline_rounded,
                                            size: 16,
                                            color: AppTheme.primary,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              _validationError!,
                                              style: AppTheme.bodyStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: AppTheme.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 16),
                              Column(
                                children: [
                                  GymProPrimaryButton(
                                    label: 'Continue',
                                    icon: Icons.arrow_forward_rounded,
                                    enabled: _selectedRole != null,
                                    onPressed: _onContinue,
                                  ),
                                  const SizedBox(height: 16),
                                  PoweredByDivineeSoft(),
                                  const SizedBox(height: 6),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
