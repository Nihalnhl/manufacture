import 'package:equatable/equatable.dart';

abstract class MOListState extends Equatable {
  const MOListState();

  @override
  List<Object?> get props => [];
}

class MOListInitial extends MOListState {}

class MOListLoading extends MOListState {}

class MOListLoaded extends MOListState {
  final List<Map<String, dynamic>> moItems;
  final String userTz;

  const MOListLoaded(this.moItems, {required this.userTz});

  @override
  List<Object?> get props => [moItems, userTz];
}

class MOListError extends MOListState {
  final String message;

  const MOListError(this.message);

  @override
  List<Object?> get props => [message];
}
