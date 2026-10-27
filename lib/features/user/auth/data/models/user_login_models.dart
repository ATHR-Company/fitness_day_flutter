class UserSigninRequest {
  final String phone;
  final String password;
  /// Null when the device cannot register for push — see [FcmHelper.getToken].
  final String? fcmToken;
  final String deviceType;

  const UserSigninRequest({
    required this.phone,
    required this.password,
    this.fcmToken,
    required this.deviceType,
  });

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'password': password,
      'deviceType': deviceType,
      if (fcmToken != null) 'fcmToken': fcmToken,
    };
  }
}

class UserSigninResponseModel {
  final bool success;
  final int statusCode;
  final String message;
  final String accessToken;
  final String refreshToken;
  final bool isPersonalDataComplete;
  final bool isSurveyComplete;

  /// Role of the account behind the phone number: `user` or `specialist`.
  /// `POST /auth/signin` serves both, so this decides where the app goes next.
  final String type;

  const UserSigninResponseModel({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.accessToken,
    required this.refreshToken,
    required this.isPersonalDataComplete,
    required this.isSurveyComplete,
    required this.type,
  });

  bool get isSpecialist => type == 'specialist';

  factory UserSigninResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final type =
        data['type'] as String? ?? data['userType'] as String? ?? 'user';
    // Specialists have no onboarding, so a missing block means "complete" for
    // them; for a client it falls back to the onboarding screens.
    final completionStatus =
        data['completionStatus'] as Map<String, dynamic>? ?? const {};
    final completeByDefault = type == 'specialist';
    return UserSigninResponseModel(
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
      isPersonalDataComplete:
          completionStatus['isPersonalDataComplete'] as bool? ??
          completeByDefault,
      isSurveyComplete:
          completionStatus['isSurveyComplete'] as bool? ?? completeByDefault,
      type: type,
    );
  }
}
