import 'package:divineesoft_gym_pro_app/core/services/app_session_service.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/data/member_portal_api_client.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/data/member_portal_models.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/presentation/cubit/member_portal_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MemberPortalCubit extends Cubit<MemberPortalState> {
  final MemberPortalApiClient _apiClient;
  final AppSessionService _sessionService;

  MemberPortalCubit({
    MemberPortalApiClient? apiClient,
    AppSessionService? sessionService,
  }) : _apiClient = apiClient ?? const MemberPortalApiClient(),
       _sessionService = sessionService ?? const AppSessionService(),
       super(const MemberPortalState());

  void restoreSession({required String token}) {
    emit(
      state.copyWith(
        status: MemberPortalStatus.loadingDashboard,
        token: token,
        clearError: true,
      ),
    );
  }

  Future<bool> login({
    required String branchCode,
    required String memberId,
  }) async {
    emit(
      state.copyWith(
        status: MemberPortalStatus.authenticating,
        clearError: true,
      ),
    );

    try {
      final response = await _apiClient.login(
        branchCode: branchCode,
        memberId: memberId,
      );

      await _sessionService.saveMemberSession(
        token: response.token,
        memberId: response.member.memberId.isNotEmpty
            ? response.member.memberId
            : memberId.trim(),
        branchCode: branchCode.trim(),
      );

      emit(
        state.copyWith(
          status: MemberPortalStatus.loadingDashboard,
          token: response.token,
          gym: response.gym,
          member: response.member,
          clearError: true,
        ),
      );
      return true;
    } on MemberPortalApiException catch (e) {
      emit(
        state.copyWith(
          status: MemberPortalStatus.error,
          errorMessage: e.message,
        ),
      );
      return false;
    } catch (_) {
      emit(
        state.copyWith(
          status: MemberPortalStatus.error,
          errorMessage: 'Unexpected error while signing in. Please try again.',
        ),
      );
      return false;
    }
  }

  Future<void> loadDashboard() async {
    final token = state.token;
    if (token == null || token.isEmpty) {
      await _sessionService.clearSession();
      emit(
        state.copyWith(
          status: MemberPortalStatus.sessionExpired,
          clearToken: true,
          errorMessage: 'Please sign in with Branch Code and Member ID.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: MemberPortalStatus.loadingDashboard,
        clearError: true,
      ),
    );

    try {
      final results = await Future.wait<dynamic>([
        _apiClient.getMe(token: token),
        _apiClient.getAttendance(token: token),
        _apiClient.getPayments(token: token),
      ]);

      final me = results[0] as (MemberGymInfo, MemberProfile);
      final attendance = results[1] as MemberAttendanceResponse;
      final payments = results[2] as MemberPaymentsResponse;

      emit(
        state.copyWith(
          status: MemberPortalStatus.ready,
          gym: me.$1,
          member: me.$2,
          attendanceStats: attendance.stats,
          attendanceLogs: attendance.logs,
          payments: payments.payments,
          clearError: true,
        ),
      );
    } on MemberPortalApiException catch (e) {
      if (e.isUnauthorized) {
        await _sessionService.clearSession();
        emit(
          state.copyWith(
            status: MemberPortalStatus.sessionExpired,
            clearToken: true,
            errorMessage: e.message,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: MemberPortalStatus.error,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: MemberPortalStatus.error,
          errorMessage: 'Unable to load member dashboard. Please try again.',
        ),
      );
    }
  }

  Future<void> logout() async {
    await _sessionService.clearSession();
    emit(const MemberPortalState());
  }
}
