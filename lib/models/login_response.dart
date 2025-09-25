class LoginResponseData {
  final int? userId;
  final String? token;

  const LoginResponseData({this.userId, this.token});

  factory LoginResponseData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const LoginResponseData();
    return LoginResponseData(
      userId: (json['userID'] is int)
          ? json['userID'] as int
          : int.tryParse('${json['userID']}'),
      token: json['token'] as String?,
    );
  }
}

class LoginResponse {
  final bool error;
  final bool success;
  final LoginResponseData data;

  const LoginResponse({
    required this.error,
    required this.success,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      error: (json['error'] is bool)
          ? json['error'] as bool
          : json['error'] == 'true',
      success: (json['success'] is bool)
          ? json['success'] as bool
          : json['success'] == 'true',
      data: LoginResponseData.fromJson(json['data'] as Map<String, dynamic>?),
    );
  }
}
