// app/gym_pro_app.dart
import 'package:divineesoft_gym_pro_app/core/constants/networks/connectivity_service.dart';
import 'package:divineesoft_gym_pro_app/core/services/app_session_service.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/presentation/cubit/member_portal_cubit.dart';
import 'package:divineesoft_gym_pro_app/features/onboarding/screens/splash_gate_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/webview/presentation/cubit/webview_cubit.dart';
import 'app_theme.dart';

class GymProApp extends StatelessWidget {
  final AppSessionService sessionService;

  const GymProApp({super.key, this.sessionService = const AppSessionService()});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ConnectivityService>(
          create: (_) => ConnectivityService(),
        ),
        RepositoryProvider<AppSessionService>.value(value: sessionService),
      ],
      child: Builder(
        builder: (context) {
          return MultiBlocProvider(
            providers: [
              BlocProvider<WebViewCubit>(
                create: (_) => WebViewCubit(
                  connectivityService: context.read<ConnectivityService>(),
                ),
              ),
              BlocProvider<MemberPortalCubit>(
                create: (_) => MemberPortalCubit(
                  sessionService: context.read<AppSessionService>(),
                ),
              ),
            ],
            child: MaterialApp(
              title: 'DivineeSoft GYM Pro',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.dark,
              home: const SplashGateScreen(),
            ),
          );
        },
      ),
    );
  }
}
