class RegisterResponseData {
  final int? userId;
  final String? userToken;
  final String? codeToken;

  const RegisterResponseData({this.userId, this.userToken, this.codeToken});

  factory RegisterResponseData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const RegisterResponseData();
    return RegisterResponseData(
      userId: (json['userID'] is int)
          ? json['userID'] as int
          : int.tryParse('${json['userID']}'),
      userToken: json['userToken'] as String?,
      codeToken: json['codeToken'] as String?,
    );
  }
}

class RegisterResponse {
  final bool error;
  final bool success;
  final String? successMessage;
  final RegisterResponseData data;

  const RegisterResponse({
    required this.error,
    required this.success,
    required this.data,
    this.successMessage,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      error: (json['error'] is bool)
          ? json['error'] as bool
          : json['error'] == 'true',
      success: (json['success'] is bool)
          ? json['success'] as bool
          : json['success'] == 'true',
      successMessage: json['success_message'] as String?,
      data: RegisterResponseData.fromJson(
        json['data'] as Map<String, dynamic>?,
      ),
    );
  }
}
