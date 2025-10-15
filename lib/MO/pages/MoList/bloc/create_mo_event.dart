import 'package:equatable/equatable.dart';

abstract class CreateMOEvent extends Equatable {
  const CreateMOEvent();

  @override
  List<Object> get props => [];
}

class LoadCreateMOData extends CreateMOEvent {}

class CreateManufacturingOrder extends CreateMOEvent {
  final Map<String, dynamic> moData;

  const CreateManufacturingOrder(this.moData);

  @override
  List<Object> get props => [moData];
}