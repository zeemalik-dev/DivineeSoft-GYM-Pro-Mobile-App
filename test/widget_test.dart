import 'package:divineesoft_gym_pro_app/app/app.dart';
import 'package:divineesoft_gym_pro_app/core/models/user_role.dart';
import 'package:divineesoft_gym_pro_app/core/services/app_session_service.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/data/member_portal_api_client.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/data/member_portal_models.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/presentation/cubit/member_portal_cubit.dart';
import 'package:divineesoft_gym_pro_app/features/onboarding/screens/onboarding_screen.dart';
import 'package:divineesoft_gym_pro_app/features/webview/screens/login_screen.dart';
import 'package:divineesoft_gym_pro_app/features/webview/screens/member_preview_page.dart';
import 'package:divineesoft_gym_pro_app/features/widgets/check_person_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeMemberPortalApiClient extends MemberPortalApiClient {
  const _FakeMemberPortalApiClient();

  @override
  Future<MemberLoginResponse> login({
    required String branchCode,
    required String memberId,
  }) async {
    return MemberLoginResponse(
      token: 'fake-jwt-token',
      expiresIn: 3600,
      gym: MemberGymInfo(
        name: 'Fitness First Gym',
        branchCode: branchCode,
        city: 'Lahore',
        logoUrl: '',
        currency: 'PKR',
        timezone: 'Asia/Karachi',
        phone: '',
        openingTime: '06:00',
        closingTime: '23:00',
      ),
      member: MemberProfile(
        memberId: memberId,
        name: 'MOOSA KAZIM',
        photoUrl: '',
        plan: 'monthly',
        status: 'active',
        daysRemaining: 8,
        dueAmount: 0,
        withTrainer: false,
        trainerName: '',
      ),
    );
  }

  @override
  Future<(MemberGymInfo, MemberProfile)> getMe({required String token}) async {
    final res = await login(branchCode: 'GYM-0754', memberId: 'AGL-002379');
    return (res.gym, res.member);
  }

  @override
  Future<MemberAttendanceResponse> getAttendance({
    required String token,
    String? month,
    int page = 1,
    int limit = 30,
  }) async {
    return const MemberAttendanceResponse(
      stats: MemberAttendanceStats(
        totalCheckIns: 42,
        thisMonthCheckIns: 14,
        lastCheckInDate: '2026-12-24',
      ),
      logs: [
        MemberAttendanceLog(dateStr: '2026-12-24', statusSnapshot: 'active'),
      ],
    );
  }

  @override
  Future<MemberPaymentsResponse> getPayments({
    required String token,
    int page = 1,
    int limit = 20,
  }) async {
    return const MemberPaymentsResponse(
      payments: [
        MemberPaymentRecord(
          invoiceNo: 'INV-202612-0012',
          amount: 3000,
          method: 'cash',
          paymentType: 'membership',
          plan: 'monthly',
          dueRemaining: 0,
          trainerName: '',
          trainerFee: 0,
        ),
      ],
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'SplashGate routes first-time user to Onboarding and validates Owner login form',
    (WidgetTester tester) async {
      await tester.pumpWidget(const GymProApp());
      await tester.pumpAndSettle();

      expect(
        find.text('Your Gym. Your Management. Your Control.'),
        findsOneWidget,
      );
      expect(find.text('Gym Owner / Administrator'), findsOneWidget);
      expect(find.text('Gym Member'), findsOneWidget);

      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Please select a role to continue.'), findsOneWidget);

      await tester.ensureVisible(find.text('Gym Owner / Administrator'));
      await tester.tap(find.text('Gym Owner / Administrator'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Owner Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign In & Open Portal'), findsOneWidget);

      await tester.ensureVisible(find.text('Sign In & Open Portal'));
      await tester.tap(find.text('Sign In & Open Portal'));
      await tester.pumpAndSettle();
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    },
  );

  testWidgets(
    'Member login persists session and Logout clears preferences back to Onboarding',
    (WidgetTester tester) async {
      const sessionService = AppSessionService();
      final cubit = MemberPortalCubit(
        apiClient: const _FakeMemberPortalApiClient(),
        sessionService: sessionService,
      );

      await tester.pumpWidget(
        RepositoryProvider<AppSessionService>.value(
          value: sessionService,
          child: BlocProvider<MemberPortalCubit>.value(
            value: cubit,
            child: const MaterialApp(
              home: LoginScreen(selectedRole: UserRole.member),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Check as Member'));
      await tester.tap(find.text('Check as Member'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(CheckPersonDialog), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Branch Code'),
        'GYM-0754',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Member ID'),
        'AGL-002379',
      );

      await tester.ensureVisible(find.text('Access Portal'));
      await tester.tap(find.text('Access Portal'));
      await tester.pumpAndSettle();

      expect(find.byType(MemberPreviewPage), findsOneWidget);
      expect(find.text('MOOSA KAZIM'), findsOneWidget);

      final savedSession = await sessionService.loadSession();
      expect(savedSession.isLoggedIn, isTrue);
      expect(savedSession.role, UserRole.member);
      expect(savedSession.token, 'fake-jwt-token');

      await tester.tap(find.byTooltip('Logout'));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingScreen), findsOneWidget);
      final clearedSession = await sessionService.loadSession();
      expect(clearedSession.isLoggedIn, isFalse);
      expect(clearedSession.role, isNull);
      expect(clearedSession.token, isNull);
    },
  );
}
