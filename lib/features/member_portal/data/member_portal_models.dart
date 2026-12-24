import 'package:equatable/equatable.dart';

class MemberGymInfo extends Equatable {
  final String name;
  final String branchCode;
  final String city;
  final String logoUrl;
  final String currency;
  final String timezone;
  final String phone;
  final String openingTime;
  final String closingTime;

  const MemberGymInfo({
    required this.name,
    required this.branchCode,
    required this.city,
    required this.logoUrl,
    required this.currency,
    required this.timezone,
    required this.phone,
    required this.openingTime,
    required this.closingTime,
  });

  factory MemberGymInfo.fromJson(Map<String, dynamic> json) {
    return MemberGymInfo(
      name: (json['name'] ?? '') as String,
      branchCode: (json['branchCode'] ?? '') as String,
      city: (json['city'] ?? '') as String,
      logoUrl: (json['logoUrl'] ?? '') as String,
      currency: (json['currency'] ?? 'PKR') as String,
      timezone: (json['timezone'] ?? '') as String,
      phone: (json['phone'] ?? '') as String,
      openingTime: (json['openingTime'] ?? '') as String,
      closingTime: (json['closingTime'] ?? '') as String,
    );
  }

  @override
  List<Object?> get props => [
    name,
    branchCode,
    city,
    logoUrl,
    currency,
    timezone,
    phone,
    openingTime,
    closingTime,
  ];
}

class MemberProfile extends Equatable {
  final String memberId;
  final String name;
  final String photoUrl;
  final String plan;
  final String status;
  final DateTime? startDate;
  final DateTime? expiryDate;
  final int? daysRemaining;
  final num dueAmount;
  final bool withTrainer;
  final String trainerName;
  final String? trainerMode;
  final DateTime? trainerExpiryDate;
  final DateTime? admittedAt;

  const MemberProfile({
    required this.memberId,
    required this.name,
    required this.photoUrl,
    required this.plan,
    required this.status,
    this.startDate,
    this.expiryDate,
    this.daysRemaining,
    required this.dueAmount,
    required this.withTrainer,
    required this.trainerName,
    this.trainerMode,
    this.trainerExpiryDate,
    this.admittedAt,
  });

  factory MemberProfile.fromJson(Map<String, dynamic> json) {
    return MemberProfile(
      memberId: (json['memberId'] ?? '') as String,
      name: (json['name'] ?? '') as String,
      photoUrl: (json['photoUrl'] ?? '') as String,
      plan: (json['plan'] ?? '') as String,
      status: (json['status'] ?? 'active') as String,
      startDate: _parseDate(json['startDate']),
      expiryDate: _parseDate(json['expiryDate']),
      daysRemaining: json['daysRemaining'] is num
          ? (json['daysRemaining'] as num).toInt()
          : null,
      dueAmount: (json['dueAmount'] as num?) ?? 0,
      withTrainer: (json['withTrainer'] as bool?) ?? false,
      trainerName: (json['trainerName'] ?? '') as String,
      trainerMode: json['trainerMode'] as String?,
      trainerExpiryDate: _parseDate(json['trainerExpiryDate']),
      admittedAt: _parseDate(json['admittedAt']),
    );
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'M';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  List<Object?> get props => [
    memberId,
    name,
    photoUrl,
    plan,
    status,
    startDate,
    expiryDate,
    daysRemaining,
    dueAmount,
    withTrainer,
    trainerName,
    trainerMode,
    trainerExpiryDate,
    admittedAt,
  ];
}

class MemberAttendanceStats extends Equatable {
  final int totalCheckIns;
  final int thisMonthCheckIns;
  final DateTime? lastCheckInTime;
  final String? lastCheckInDate;

  const MemberAttendanceStats({
    required this.totalCheckIns,
    required this.thisMonthCheckIns,
    this.lastCheckInTime,
    this.lastCheckInDate,
  });

  factory MemberAttendanceStats.fromJson(Map<String, dynamic> json) {
    return MemberAttendanceStats(
      totalCheckIns: (json['totalCheckIns'] as num?)?.toInt() ?? 0,
      thisMonthCheckIns: (json['thisMonthCheckIns'] as num?)?.toInt() ?? 0,
      lastCheckInTime: _parseDate(json['lastCheckInTime']),
      lastCheckInDate: json['lastCheckInDate'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    totalCheckIns,
    thisMonthCheckIns,
    lastCheckInTime,
    lastCheckInDate,
  ];
}

class MemberAttendanceLog extends Equatable {
  final DateTime? checkInTime;
  final String dateStr;
  final String statusSnapshot;

  const MemberAttendanceLog({
    this.checkInTime,
    required this.dateStr,
    required this.statusSnapshot,
  });

  factory MemberAttendanceLog.fromJson(Map<String, dynamic> json) {
    return MemberAttendanceLog(
      checkInTime: _parseDate(json['checkInTime']),
      dateStr: (json['dateStr'] ?? '') as String,
      statusSnapshot: (json['statusSnapshot'] ?? 'active') as String,
    );
  }

  @override
  List<Object?> get props => [checkInTime, dateStr, statusSnapshot];
}

class MemberPaymentRecord extends Equatable {
  final String invoiceNo;
  final DateTime? paidOn;
  final num amount;
  final String method;
  final String paymentType;
  final String plan;
  final DateTime? startDate;
  final DateTime? expiryDate;
  final num dueRemaining;
  final String trainerName;
  final num trainerFee;

  const MemberPaymentRecord({
    required this.invoiceNo,
    this.paidOn,
    required this.amount,
    required this.method,
    required this.paymentType,
    required this.plan,
    this.startDate,
    this.expiryDate,
    required this.dueRemaining,
    required this.trainerName,
    required this.trainerFee,
  });

  factory MemberPaymentRecord.fromJson(Map<String, dynamic> json) {
    return MemberPaymentRecord(
      invoiceNo: (json['invoiceNo'] ?? '') as String,
      paidOn: _parseDate(json['paidOn']),
      amount: (json['amount'] as num?) ?? 0,
      method: (json['method'] ?? 'cash') as String,
      paymentType: (json['paymentType'] ?? 'membership') as String,
      plan: (json['plan'] ?? '') as String,
      startDate: _parseDate(json['startDate']),
      expiryDate: _parseDate(json['expiryDate']),
      dueRemaining: (json['dueRemaining'] as num?) ?? 0,
      trainerName: (json['trainerName'] ?? '') as String,
      trainerFee: (json['trainerFee'] as num?) ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    invoiceNo,
    paidOn,
    amount,
    method,
    paymentType,
    plan,
    startDate,
    expiryDate,
    dueRemaining,
    trainerName,
    trainerFee,
  ];
}

class MemberLoginResponse extends Equatable {
  final String token;
  final int expiresIn;
  final MemberGymInfo gym;
  final MemberProfile member;

  const MemberLoginResponse({
    required this.token,
    required this.expiresIn,
    required this.gym,
    required this.member,
  });

  factory MemberLoginResponse.fromJson(Map<String, dynamic> json) {
    return MemberLoginResponse(
      token: (json['token'] ?? '') as String,
      expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 3600,
      gym: MemberGymInfo.fromJson(
        (json['gym'] as Map<String, dynamic>?) ?? const {},
      ),
      member: MemberProfile.fromJson(
        (json['member'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }

  @override
  List<Object?> get props => [token, expiresIn, gym, member];
}

class MemberAttendanceResponse extends Equatable {
  final MemberAttendanceStats stats;
  final List<MemberAttendanceLog> logs;

  const MemberAttendanceResponse({required this.stats, required this.logs});

  factory MemberAttendanceResponse.fromJson(Map<String, dynamic> json) {
    final rawLogs = (json['logs'] as List<dynamic>?) ?? const [];
    return MemberAttendanceResponse(
      stats: MemberAttendanceStats.fromJson(
        (json['stats'] as Map<String, dynamic>?) ?? const {},
      ),
      logs: rawLogs
          .whereType<Map<String, dynamic>>()
          .map(MemberAttendanceLog.fromJson)
          .toList(growable: false),
    );
  }

  @override
  List<Object?> get props => [stats, logs];
}

class MemberPaymentsResponse extends Equatable {
  final List<MemberPaymentRecord> payments;

  const MemberPaymentsResponse({required this.payments});

  factory MemberPaymentsResponse.fromJson(Map<String, dynamic> json) {
    final rawPayments = (json['payments'] as List<dynamic>?) ?? const [];
    return MemberPaymentsResponse(
      payments: rawPayments
          .whereType<Map<String, dynamic>>()
          .map(MemberPaymentRecord.fromJson)
          .toList(growable: false),
    );
  }

  @override
  List<Object?> get props => [payments];
}

DateTime? _parseDate(dynamic value) {
  if (value is! String || value.trim().isEmpty) return null;
  return DateTime.tryParse(value);
}
