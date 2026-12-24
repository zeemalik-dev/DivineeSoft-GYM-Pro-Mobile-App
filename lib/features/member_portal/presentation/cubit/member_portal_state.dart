import 'package:divineesoft_gym_pro_app/features/member_portal/data/member_portal_models.dart';
import 'package:equatable/equatable.dart';

enum MemberPortalStatus {
  initial,
  authenticating,
  loadingDashboard,
  ready,
  error,
  sessionExpired,
}

class MemberPortalState extends Equatable {
  final MemberPortalStatus status;
  final String? token;
  final MemberGymInfo? gym;
  final MemberProfile? member;
  final MemberAttendanceStats? attendanceStats;
  final List<MemberAttendanceLog> attendanceLogs;
  final List<MemberPaymentRecord> payments;
  final String? errorMessage;

  const MemberPortalState({
    this.status = MemberPortalStatus.initial,
    this.token,
    this.gym,
    this.member,
    this.attendanceStats,
    this.attendanceLogs = const [],
    this.payments = const [],
    this.errorMessage,
  });

  bool get isAuthenticated => token != null && token!.isNotEmpty;

  MemberPortalState copyWith({
    MemberPortalStatus? status,
    String? token,
    bool clearToken = false,
    MemberGymInfo? gym,
    MemberProfile? member,
    MemberAttendanceStats? attendanceStats,
    List<MemberAttendanceLog>? attendanceLogs,
    List<MemberPaymentRecord>? payments,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MemberPortalState(
      status: status ?? this.status,
      token: clearToken ? null : (token ?? this.token),
      gym: clearToken ? null : (gym ?? this.gym),
      member: clearToken ? null : (member ?? this.member),
      attendanceStats: clearToken
          ? null
          : (attendanceStats ?? this.attendanceStats),
      attendanceLogs: clearToken
          ? const []
          : (attendanceLogs ?? this.attendanceLogs),
      payments: clearToken ? const [] : (payments ?? this.payments),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    token,
    gym,
    member,
    attendanceStats,
    attendanceLogs,
    payments,
    errorMessage,
  ];
}
