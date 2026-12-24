import 'package:divineesoft_gym_pro_app/app/app_theme.dart';
import 'package:divineesoft_gym_pro_app/core/models/user_role.dart';
import 'package:divineesoft_gym_pro_app/core/services/app_session_service.dart';
import 'package:divineesoft_gym_pro_app/features/auth/data/admin_auth_service.dart';
import 'package:divineesoft_gym_pro_app/features/webview/screens/member_preview_page.dart';
import 'package:divineesoft_gym_pro_app/features/webview/screens/webview_screen.dart';
import 'package:divineesoft_gym_pro_app/features/widgets/check_person_dialog.dart';
import 'package:divineesoft_gym_pro_app/features/widgets/gym_pro_hud_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Role-adaptive login and portal entry screen for GymPro.
class LoginScreen extends StatefulWidget {
  final UserRole selectedRole;
  final AdminAuthService? adminAuthService;

  const LoginScreen({
    super.key,
    required this.selectedRole,
    this.adminAuthService,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isProcessing = false;
  bool _obscurePassword = true;
  String? _emailError;
  String? _passwordError;
  String? _authError;

  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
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
    _emailController.dispose();
    _passwordController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  _RoleLoginConfig get _roleConfig {
    return switch (widget.selectedRole) {
      UserRole.admin => const _RoleLoginConfig(
        heading: 'Welcome Back',
        description:
            'Sign in with your owner credentials to open your gym portal.',
        actionLabel: 'Sign In & Open Portal',
        actionIcon: Icons.login_rounded,
        secondaryNote:
            'Your access token is securely passed to gym.divineesoft.com.',
      ),
      UserRole.member => const _RoleLoginConfig(
        heading: 'Your Fitness Journey',
        description: 'Access your gym membership and personal information.',
        actionLabel: 'Check as Member',
        actionIcon: Icons.person_search_rounded,
        secondaryNote:
            'Verify your Branch Code and Member ID to view membership, attendance, and invoices.',
      ),
    };
  }

  Future<void> _handlePrimaryAction() async {
    if (_isProcessing) return;

    switch (widget.selectedRole) {
      case UserRole.admin:
        await _loginAsAdmin();
      case UserRole.member:
        await _onCheckAsMember();
    }
  }

  Future<void> _loginAsAdmin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _emailError = email.isEmpty
          ? 'Email is required'
          : (!email.contains('@') ? 'Enter a valid email address' : null);
      _passwordError = password.isEmpty ? 'Password is required' : null;
      _authError = null;
    });

    if (_emailError != null || _passwordError != null) {
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final authService = widget.adminAuthService ?? const AdminAuthService();
      // debugger();
      final token = await authService.login(email: email, password: password);

      if (!mounted) return;
      await context.read<AppSessionService>().saveAdminSession(token: token);

      if (!mounted) return;
      await Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => WebViewScreen(bearerToken: token),
        ),
        (_) => false,
      );
    } on AdminAuthException catch (e) {
      if (mounted) {
        setState(() => _authError = e.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _authError = 'Unable to sign in right now. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _onCheckAsMember() async {
    setState(() => _isProcessing = true);
    try {
      final memberId = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const CheckPersonDialog(),
      );

      if (memberId == null || memberId.trim().isEmpty) return;
      if (!mounted) return;

      await Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => MemberPreviewPage(memberId: memberId.trim()),
        ),
        (_) => false,
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    String? errorText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.25)),
      labelStyle: const TextStyle(color: AppTheme.mutedText),
      errorText: errorText,
      prefixIcon: Icon(icon, color: AppTheme.mutedText, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppTheme.background.withValues(alpha: 0.6),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEF5350)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = _roleConfig;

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
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: SlideTransition(
                          position: _slideAnimation,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  _HudBackButton(
                                    onTap: () =>
                                        Navigator.of(context).maybePop(),
                                  ),
                                  const Spacer(),
                                  _SelectedRolePill(role: widget.selectedRole),
                                ],
                              ),
                              const SizedBox(height: 24),

                              Column(
                                children: [
                                  const GymProBrandBadge(size: 72),
                                  const SizedBox(height: 14),
                                  Text(
                                    'GYMPRO',
                                    style: AppTheme.displayStyle(
                                      fontSize: 28,
                                      letterSpacing: 2.2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'MANAGEMENT PORTAL',
                                    style: AppTheme.bodyStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.mutedText,
                                      letterSpacing: 3.0,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  HudGlassCard(
                                    padding: const EdgeInsets.all(24),
                                    borderColor: AppTheme.border,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              width: 38,
                                              height: 38,
                                              decoration: BoxDecoration(
                                                color: AppTheme.primary
                                                    .withValues(alpha: 0.14),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: AppTheme.primary
                                                      .withValues(alpha: 0.45),
                                                ),
                                              ),
                                              child: Icon(
                                                widget.selectedRole.icon,
                                                size: 20,
                                                color: AppTheme.primary,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                widget.selectedRole.shortLabel
                                                    .toUpperCase(),
                                                style: AppTheme.bodyStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppTheme.primary,
                                                  letterSpacing: 1.5,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          config.heading,
                                          style: AppTheme.displayStyle(
                                            fontSize: 30,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.6,
                                            height: 1.1,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          config.description,
                                          style: AppTheme.bodyStyle(
                                            fontSize: 14,
                                            color: AppTheme.mutedText,
                                            height: 1.45,
                                          ),
                                        ),
                                        if (widget.selectedRole ==
                                            UserRole.admin) ...[
                                          const SizedBox(height: 20),
                                          TextField(
                                            controller: _emailController,
                                            enabled: !_isProcessing,
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            textInputAction:
                                                TextInputAction.next,
                                            style: const TextStyle(
                                              color: AppTheme.foreground,
                                              fontSize: 14,
                                            ),
                                            decoration: _inputDecoration(
                                              label: 'Owner Email',
                                              hint: 'owner@gympro.com',
                                              icon: Icons.email_outlined,
                                              errorText: _emailError,
                                            ),
                                            onChanged: (_) {
                                              if (_emailError != null ||
                                                  _authError != null) {
                                                setState(() {
                                                  _emailError = null;
                                                  _authError = null;
                                                });
                                              }
                                            },
                                          ),
                                          const SizedBox(height: 14),
                                          TextField(
                                            controller: _passwordController,
                                            enabled: !_isProcessing,
                                            obscureText: _obscurePassword,
                                            textInputAction:
                                                TextInputAction.done,
                                            style: const TextStyle(
                                              color: AppTheme.foreground,
                                              fontSize: 14,
                                            ),
                                            decoration: _inputDecoration(
                                              label: 'Password',
                                              hint: 'Enter your password',
                                              icon: Icons.lock_outline_rounded,
                                              errorText: _passwordError,
                                              suffixIcon: IconButton(
                                                onPressed: () => setState(() {
                                                  _obscurePassword =
                                                      !_obscurePassword;
                                                }),
                                                icon: Icon(
                                                  _obscurePassword
                                                      ? Icons
                                                            .visibility_off_outlined
                                                      : Icons
                                                            .visibility_outlined,
                                                  color: AppTheme.mutedText,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                            onChanged: (_) {
                                              if (_passwordError != null ||
                                                  _authError != null) {
                                                setState(() {
                                                  _passwordError = null;
                                                  _authError = null;
                                                });
                                              }
                                            },
                                            onSubmitted: (_) => _isProcessing
                                                ? null
                                                : _handlePrimaryAction(),
                                          ),
                                          if (_authError != null) ...[
                                            const SizedBox(height: 12),
                                            Container(
                                              width: double.infinity,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 10,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.primary
                                                    .withValues(alpha: 0.12),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: AppTheme.primary
                                                      .withValues(alpha: 0.4),
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  const Icon(
                                                    Icons.error_outline_rounded,
                                                    color: AppTheme.primary,
                                                    size: 18,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      _authError!,
                                                      style: const TextStyle(
                                                        color: AppTheme.primary,
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ],
                                        const SizedBox(height: 22),
                                        GymProPrimaryButton(
                                          label: config.actionLabel,
                                          icon: config.actionIcon,
                                          isLoading: _isProcessing,
                                          onPressed: _handlePrimaryAction,
                                        ),
                                        const SizedBox(height: 14),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              Icons.shield_outlined,
                                              size: 15,
                                              color: AppTheme.mutedText
                                                  .withValues(alpha: 0.75),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                config.secondaryNote,
                                                style: AppTheme.bodyStyle(
                                                  fontSize: 12,
                                                  color: AppTheme.mutedText,
                                                  height: 1.35,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 24),
                              Center(
                                child: Text(
                                  'Secure • Fast • Reliable',
                                  style: AppTheme.bodyStyle(
                                    fontSize: 11,
                                    color: AppTheme.mutedText.withValues(
                                      alpha: 0.6,
                                    ),
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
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

class _RoleLoginConfig {
  final String heading;
  final String description;
  final String actionLabel;
  final IconData actionIcon;
  final String secondaryNote;

  const _RoleLoginConfig({
    required this.heading,
    required this.description,
    required this.actionLabel,
    required this.actionIcon,
    required this.secondaryNote,
  });
}

class _HudBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _HudBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 15,
                color: AppTheme.foreground,
              ),
              const SizedBox(width: 6),
              Text(
                'Back',
                style: AppTheme.bodyStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectedRolePill extends StatelessWidget {
  final UserRole role;

  const _SelectedRolePill({required this.role});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(role.icon, size: 14, color: AppTheme.primary),
          const SizedBox(width: 6),
          Text(
            role.shortLabel,
            style: AppTheme.bodyStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
