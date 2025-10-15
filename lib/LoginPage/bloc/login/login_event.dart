import 'package:equatable/equatable.dart';

abstract class LoginEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class UrlChanged extends LoginEvent {
  final String url;

  UrlChanged(this.url);

  @override
  List<Object?> get props => [url];
}

class DatabaseSelected extends LoginEvent {
  final String database;

  DatabaseSelected(this.database);

  @override
  List<Object?> get props => [database];
}

class LoginSubmitted extends LoginEvent {
  final String url;
  final String database;
  final String username;
  final String password;

  LoginSubmitted({
    required this.url,
    required this.database,
    required this.username,
    required this.password,
  });

  @override
  List<Object?> get props => [url, database, username, password];
}
