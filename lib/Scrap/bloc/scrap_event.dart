import 'package:equatable/equatable.dart';

abstract class ScrapEvent extends Equatable {
  const ScrapEvent();

  @override
  List<Object?> get props => [];
}

class LoadScrapItems extends ScrapEvent {}
