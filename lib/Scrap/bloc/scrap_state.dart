import 'package:equatable/equatable.dart';
import '../model/scrap.dart';

abstract class ScrapState extends Equatable {
  const ScrapState();

  @override
  List<Object?> get props => [];
}

class ScrapInitial extends ScrapState {}

class ScrapLoading extends ScrapState {}

class ScrapLoaded extends ScrapState {
  final List<ScrapItem> scrapItems;

  const ScrapLoaded(this.scrapItems);

  @override
  List<Object?> get props => [scrapItems];
}

class ScrapError extends ScrapState {
  final String message;

  const ScrapError(this.message);

  @override
  List<Object?> get props => [message];
}
