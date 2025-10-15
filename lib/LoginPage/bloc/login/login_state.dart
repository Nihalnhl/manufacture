import 'package:equatable/equatable.dart';

import '../../models/session_model.dart';

class LoginState extends Equatable {
  final bool loading;
  final List<String> databases;
  final String? selectedDatabase;
  final String? error;

  const LoginState({
    this.loading = false,
    this.databases = const [],
    this.selectedDatabase,
    this.error,
  });

  LoginState copyWith({
    bool? loading,
    List<String>? databases,
    String? selectedDatabase,
    String? error,
  }) {
    return LoginState(
      loading: loading ?? this.loading,
      databases: databases ?? this.databases,
      selectedDatabase: selectedDatabase ?? this.selectedDatabase,
      error: error,
    );
  }

  @override
  List<Object?> get props => [loading, databases, selectedDatabase, error];
}

class LoginSuccess extends LoginState {
  final SessionModel session;

  LoginSuccess(this.session);
}
