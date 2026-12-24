import 'package:divineesoft_gym_pro_app/app/app_colors.dart';
import 'package:divineesoft_gym_pro_app/app/app_theme.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/data/member_portal_models.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/presentation/cubit/member_portal_cubit.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/presentation/cubit/member_portal_state.dart';
import 'package:divineesoft_gym_pro_app/features/onboarding/screens/onboarding_screen.dart';
import 'package:divineesoft_gym_pro_app/features/widgets/attendance_logs.dart';
import 'package:divineesoft_gym_pro_app/features/widgets/cashflow_&_invoices.dart';
import 'package:divineesoft_gym_pro_app/features/widgets/membership_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Aliases pointing at the centralized theme tokens.
const _ink = AppColors.lightInk;
const _red = AppColors.primary;
const _bg = AppColors.lightBackground;
const _muted = AppColors.lightMuted;
const _surface = AppColors.lightSurface;

class MemberPreviewPage extends StatefulWidget {
  final String memberId;

  const MemberPreviewPage({super.key, required this.memberId});

  @override
  State<MemberPreviewPage> createState() => _MemberPreviewPageState();
}

class _MemberPreviewPageState extends State<MemberPreviewPage> {
  int _index = 0;

  static const _titles = ['My gym', 'My plan', 'My payments', 'My visits'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  dynamic _load() => context.read<MemberPortalCubit>().loadDashboard();

  void _open(int i) => setState(() => _index = i);

  // void _back() {
  //   if (_index != 0) return _open(0);
  //   _logout();
  // }

  Future<void> _logout() async {
    await context.read<MemberPortalCubit>().logout();
    if (!mounted) return;
    await Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
      (_) => false,
    );
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MemberPortalCubit, MemberPortalState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) {
        if (state.status == MemberPortalStatus.sessionExpired) {
          _snack(
            state.errorMessage ?? 'Session expired. Please sign in again.',
          );
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
            (_) => false,
          );
        } else if (state.status == MemberPortalStatus.error &&
            state.attendanceStats != null) {
          _snack(state.errorMessage ?? "Couldn't refresh. Please try again.");
        }
      },
      builder: (context, state) {
        final loading =
            state.status == MemberPortalStatus.loadingDashboard &&
            state.attendanceStats == null &&
            state.payments.isEmpty;
        final failed =
            state.status == MemberPortalStatus.error &&
            state.attendanceStats == null;
        final still = MediaQuery.disableAnimationsOf(context);

        final Widget page = loading
            ? const Center(child: CircularProgressIndicator(color: _red))
            : failed
            ? _ErrorView(
                message: state.errorMessage ?? "Couldn't load your details.",
                onRetry: _load,
              )
            : switch (_index) {
                1 => MembershipDetailsTab(member: state.member, gym: state.gym),
                2 => CashflowInvoicesTab(
                  payments: state.payments,
                  member: state.member,
                  gym: state.gym,
                ),
                3 => AttendanceLogsTab(
                  stats: state.attendanceStats,
                  logs: state.attendanceLogs,
                ),
                _ => _home(state),
              };

        return PopScope(
          canPop: _index == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _open(0);
          },
          // Scope the light theme to the Member Portal so dark-theme tokens
          // cannot bleed into its light surfaces.
          child: Theme(
            data: AppTheme.light,
            child: Scaffold(
              backgroundColor: _bg,
              appBar: AppBar(
                backgroundColor: _ink,
                foregroundColor: AppColors.foreground,
                title: Text(_titles[_index]),
                centerTitle: true,
                actions: [
                  IconButton(
                    tooltip: 'Refresh',
                    icon: const Icon(Icons.refresh_rounded),
                    onPressed:
                        state.status == MemberPortalStatus.loadingDashboard
                        ? null
                        : () => _load(),
                  ),
                  IconButton(
                    tooltip: 'Logout',
                    icon: const Icon(Icons.logout_rounded),
                    onPressed: _logout,
                  ),
                ],
              ),
              body: AnimatedSwitcher(
                duration: Duration(milliseconds: still ? 0 : 280),
                child: KeyedSubtree(
                  key: ValueKey('$_index $loading $failed'),
                  child: page,
                ),
              ),
              // Explicit NavigationBarTheme is still required: even inside
              // the light scheme, the selected-indicator pill would otherwise
              // pair with an onSecondaryContainer colour that we can't
              // guarantee to stay legible across Material versions.
              bottomNavigationBar: NavigationBarTheme(
                data: NavigationBarThemeData(
                  backgroundColor: _surface,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  indicatorColor: _red.withValues(alpha: 0.14),
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((
                    states,
                  ) {
                    final selected = states.contains(WidgetState.selected);
                    return IconThemeData(
                      size: 26,
                      color: selected ? _red : _muted,
                    );
                  }),
                  labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((
                    states,
                  ) {
                    final selected = states.contains(WidgetState.selected);
                    return TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? _red : _muted,
                    );
                  }),
                ),
                child: NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: _open,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_rounded),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.card_membership_rounded),
                      label: 'Plan',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.receipt_long_rounded),
                      label: 'Payments',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.event_available_rounded),
                      label: 'Visits',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _home(MemberPortalState state) {
    final member = state.member;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    final firstName = member?.name.trim().split(' ').first ?? '';

    return RefreshIndicator(
      color: _red,
      onRefresh: () async => _load(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            firstName.isEmpty ? greeting : '$greeting, $firstName',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 16),
          _PassCard(
            member: member,
            gym: state.gym,
            fallbackId: widget.memberId,
            onTap: () => _open(1),
          ),
          const SizedBox(height: 28),
          const Text(
            'What would you like to check?',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
          const SizedBox(height: 12),
          _MenuRow(
            icon: Icons.card_membership_rounded,
            title: 'My plan',
            subtitle: 'Your package and membership details',
            onTap: () => _open(1),
          ),
          _MenuRow(
            icon: Icons.receipt_long_rounded,
            title: 'My payments',
            subtitle: 'What you paid, and your invoices',
            count: state.payments.length,
            onTap: () => _open(2),
          ),
          _MenuRow(
            icon: Icons.event_available_rounded,
            title: 'My visits',
            subtitle: 'The days you came to the gym',
            onTap: () => _open(3),
          ),
        ],
      ),
    );
  }
}

/// Digital gym pass. Its colour and sentence tell the member where they stand.
class _PassCard extends StatelessWidget {
  final MemberProfile? member;
  final MemberGymInfo? gym;
  final String fallbackId;
  final VoidCallback onTap;

  const _PassCard({
    required this.member,
    required this.gym,
    required this.fallbackId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (color, icon, title, help) = switch (member?.status.toLowerCase()) {
      'active' => (
        AppColors.success,
        Icons.check_circle_rounded,
        "You're all set",
        'Your membership is active. Enjoy your workout.',
      ),
      'due' => (
        AppColors.warning,
        Icons.schedule_rounded,
        'Payment due',
        'Please pay at the front desk to stay active.',
      ),
      'expired' => (
        AppColors.primaryDeep,
        Icons.error_rounded,
        'Membership expired',
        'Visit the front desk to renew.',
      ),
      'frozen' => (
        AppColors.info,
        Icons.ac_unit_rounded,
        'Membership paused',
        'Ask the front desk when you want to restart.',
      ),
      _ => (
        AppColors.lightMuted,
        Icons.help_rounded,
        'Status not available',
        'Ask the front desk about your membership.',
      ),
    };
    final name = (member?.name.isNotEmpty ?? false) ? member!.name : 'Member';
    final id = (member?.memberId.isNotEmpty ?? false)
        ? member!.memberId
        : fallbackId;
    final initials = Text(
      member?.initials ?? 'M',
      style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 18),
    );
    final gymLine = [
      gym?.name ?? '',
      gym?.city ?? '',
    ].where((s) => s.isNotEmpty).join(', ');
    const white = TextStyle(color: AppColors.foreground, fontSize: 14);

    // The one entrance animation: the pass flips up into place.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(
        milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 700,
      ),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Transform(
        alignment: Alignment.bottomCenter,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX((1 - t) * 0.5),
        child: child,
      ),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: _surface,
                      child: (member?.photoUrl.isNotEmpty ?? false)
                          ? ClipOval(
                              child: Image.network(
                                member!.photoUrl,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => initials,
                              ),
                            )
                          : initials,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: white.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text('Member ID: $id', style: white),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Icon(icon, color: AppColors.foreground, size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: white.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(help, style: white),
                if (gymLine.isNotEmpty) ...[
                  const Divider(height: 28, color: Colors.white30),
                  Text(gymLine, style: white),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final int? count;
  final VoidCallback onTap;

  const _MenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: Icon(icon, color: _red, size: 30),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, color: _ink),
          ),
          subtitle: Text(subtitle, style: const TextStyle(color: _muted)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (count != null && count! > 0)
                Text('$count', style: const TextStyle(color: _muted)),
              const Icon(Icons.chevron_right_rounded, color: _muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 44, color: _red),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _ink),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: _red,
                foregroundColor: AppColors.foreground,
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
