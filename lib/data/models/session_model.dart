class SessionModel {
  final String routerIp;
  final String baseUrl;
  final String username;
  final String? token;
  final String? sessionCookie;
  final String authMethod;
  final DateTime createdAt;
  final bool isLimitedMode;

  const SessionModel({
    required this.routerIp,
    required this.baseUrl,
    required this.username,
    this.token,
    this.sessionCookie,
    required this.authMethod,
    required this.createdAt,
    this.isLimitedMode = false,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      routerIp: json['routerIp'] as String,
      baseUrl: json['baseUrl'] as String,
      username: json['username'] as String,
      token: json['token'] as String?,
      sessionCookie: json['sessionCookie'] as String?,
      authMethod: json['authMethod'] as String? ?? 'unknown',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      isLimitedMode: json['isLimitedMode'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'routerIp': routerIp,
      'baseUrl': baseUrl,
      'username': username,
      'token': token,
      'sessionCookie': sessionCookie,
      'authMethod': authMethod,
      'createdAt': createdAt.toIso8601String(),
      'isLimitedMode': isLimitedMode,
    };
  }

  SessionModel copyWith({
    String? routerIp,
    String? baseUrl,
    String? username,
    String? token,
    String? sessionCookie,
    String? authMethod,
    DateTime? createdAt,
    bool? isLimitedMode,
  }) {
    return SessionModel(
      routerIp: routerIp ?? this.routerIp,
      baseUrl: baseUrl ?? this.baseUrl,
      username: username ?? this.username,
      token: token ?? this.token,
      sessionCookie: sessionCookie ?? this.sessionCookie,
      authMethod: authMethod ?? this.authMethod,
      createdAt: createdAt ?? this.createdAt,
      isLimitedMode: isLimitedMode ?? this.isLimitedMode,
    );
  }

  @override
  String toString() =>
      'SessionModel(routerIp: $routerIp, baseUrl: $baseUrl, username: $username, authMethod: $authMethod, isLimitedMode: $isLimitedMode)';
}
