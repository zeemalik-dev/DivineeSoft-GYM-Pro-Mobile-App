import 'package:divineesoft_gym_pro_app/app/app_theme.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/presentation/cubit/member_portal_cubit.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/presentation/cubit/member_portal_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CheckPersonDialog extends StatefulWidget {
  const CheckPersonDialog({super.key});

  @override
  State<CheckPersonDialog> createState() => _CheckPersonDialogState();
}

class _CheckPersonDialogState extends State<CheckPersonDialog> {
  final _branchCodeController = TextEditingController();
  final _memberIdController = TextEditingController();

  String? _branchCodeError;
  String? _memberIdError;
  String? _generalError;

  @override
  void dispose() {
    _branchCodeController.dispose();
    _memberIdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final branchCode = _branchCodeController.text.trim();
    final memberId = _memberIdController.text.trim();

    setState(() {
      _branchCodeError = branchCode.isEmpty ? 'Branch code is required' : null;
      _memberIdError = memberId.isEmpty ? 'Member ID is required' : null;
      _generalError = null;
    });

    if (branchCode.isEmpty || memberId.isEmpty) {
      return;
    }

    final cubit = context.read<MemberPortalCubit>();
    final success = await cubit.login(
      branchCode: branchCode,
      memberId: memberId,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(memberId);
    } else {
      setState(() {
        _generalError =
            cubit.state.errorMessage ?? 'Unable to verify membership.';
      });
    }
  }

  InputDecoration _decoration({
    required String label,
    required String hint,
    required IconData icon,
    String? errorText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.25)),
      labelStyle: const TextStyle(color: AppTheme.mutedText),
      errorText: errorText,
      prefixIcon: Icon(icon, color: AppTheme.mutedText),
      filled: true,
      fillColor: AppTheme.background.withValues(alpha: 0.55),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
        borderSide: const BorderSide(color: AppTheme.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEF5350)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return BlocBuilder<MemberPortalCubit, MemberPortalState>(
      builder: (context, state) {
        final isLoading = state.status == MemberPortalStatus.authenticating;

        return Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: SingleChildScrollView(
            child: Container(
              decoration: const BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(top: BorderSide(color: AppTheme.border)),
              ),
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 22),

                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryDeep],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.35),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.person_search_rounded,
                      color: AppTheme.foreground,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Member Verification',
                    style: AppTheme.displayStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Enter your Branch Code and Member ID\nto access your membership portal.',
                    textAlign: TextAlign.center,
                    style: AppTheme.bodyStyle(
                      fontSize: 13,
                      color: AppTheme.mutedText,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 22),

                  TextField(
                    controller: _branchCodeController,
                    autofocus: true,
                    enabled: !isLoading,
                    textCapitalization: TextCapitalization.characters,
                    style: const TextStyle(
                      color: AppTheme.foreground,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.1,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[A-Za-z0-9\-]'),
                      ),
                    ],
                    decoration: _decoration(
                      label: 'Branch Code',
                      hint: 'e.g. GYM-0754',
                      icon: Icons.storefront_rounded,
                      errorText: _branchCodeError,
                    ),
                    onChanged: (_) {
                      if (_branchCodeError != null || _generalError != null) {
                        setState(() {
                          _branchCodeError = null;
                          _generalError = null;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  TextField(
                    controller: _memberIdController,
                    enabled: !isLoading,
                    textCapitalization: TextCapitalization.characters,
                    style: const TextStyle(
                      color: AppTheme.foreground,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.1,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[A-Za-z0-9\-]'),
                      ),
                    ],
                    decoration: _decoration(
                      label: 'Member ID',
                      hint: 'e.g. AGL-002379',
                      icon: Icons.badge_outlined,
                      errorText: _memberIdError,
                    ),
                    onChanged: (_) {
                      if (_memberIdError != null || _generalError != null) {
                        setState(() {
                          _memberIdError = null;
                          _generalError = null;
                        });
                      }
                    },
                    onSubmitted: (_) => isLoading ? null : _submit(),
                  ),

                  if (_generalError != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppTheme.primary.withValues(alpha: 0.4),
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
                              _generalError!,
                              style: const TextStyle(
                                color: AppTheme.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 22),

                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: OutlinedButton(
                            onPressed: isLoading
                                ? null
                                : () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.mutedText,
                              side: const BorderSide(color: AppTheme.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(
                              colors: [AppTheme.primary, AppTheme.primaryDeep],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primary.withValues(alpha: 0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: isLoading ? null : _submit,
                              child: Center(
                                child: isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: AppTheme.foreground,
                                        ),
                                      )
                                    : const Text(
                                        'Access Portal',
                                        style: TextStyle(
                                          color: AppTheme.foreground,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
