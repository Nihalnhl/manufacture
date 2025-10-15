enum AuthenticationResult { success, failure, error, unavailable }

class AuthModel {
  final bool isLoggedIn;
  final bool useLocalAuth;
  final AuthenticationResult? authResult;

  AuthModel({
    this.isLoggedIn = false,
    this.useLocalAuth = false,
    this.authResult,
  });

  AuthModel copyWith({
    bool? isLoggedIn,
    bool? useLocalAuth,
    AuthenticationResult? authResult,
  }) {
    return AuthModel(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      useLocalAuth: useLocalAuth ?? this.useLocalAuth,
      authResult: authResult ?? this.authResult,
    );
  }
}
